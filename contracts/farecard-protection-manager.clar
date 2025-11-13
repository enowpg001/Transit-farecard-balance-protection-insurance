;; Transit Farecard Balance Protection Insurance
;; A smart contract for managing farecard registration, balance protection, and lost card replacements

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-inactive-card (err u106))
(define-constant err-already-reported (err u107))
(define-constant err-no-protection (err u108))
(define-constant err-transfer-failed (err u109))

;; Replacement status codes
(define-constant status-reported u1)
(define-constant status-pending u2)
(define-constant status-approved u3)
(define-constant status-completed u4)
(define-constant status-cancelled u5)

;; Transfer status codes
(define-constant transfer-initiated u1)
(define-constant transfer-processing u2)
(define-constant transfer-completed u3)
(define-constant transfer-failed u4)

;; Data Variables
(define-data-var card-id-nonce uint u0)
(define-data-var replacement-id-nonce uint u0)
(define-data-var transfer-id-nonce uint u0)
(define-data-var protection-fee uint u199) ;; $1.99 in cents
(define-data-var replacement-fee uint u500) ;; $5.00 in cents
(define-data-var max-coverage uint u50000) ;; $500 max coverage

;; Data Maps

;; Farecard registrations
(define-map farecards
    { card-id: (string-ascii 50) }
    {
        owner: principal,
        balance: uint,
        protected: bool,
        registration-date: uint,
        last-activity: uint,
        active: bool,
        reported-lost: bool
    }
)

;; Card ID lookup by owner
(define-map owner-cards
    { owner: principal, index: uint }
    { card-id: (string-ascii 50) }
)

;; Owner card count
(define-map owner-card-count
    { owner: principal }
    { count: uint }
)

;; Protection policies
(define-map protection-policies
    { card-id: (string-ascii 50) }
    {
        coverage-amount: uint,
        fee-paid: uint,
        start-date: uint,
        expiration-date: uint,
        claim-count: uint,
        active: bool
    }
)

;; Replacement requests
(define-map replacement-requests
    { request-id: uint }
    {
        original-card-id: (string-ascii 50),
        new-card-id: (string-ascii 50),
        owner: principal,
        reported-date: uint,
        status: uint,
        balance-to-transfer: uint,
        processing-date: uint,
        completion-date: uint
    }
)

;; Transfer records
(define-map transfer-records
    { transfer-id: uint }
    {
        request-id: uint,
        source-card: (string-ascii 50),
        destination-card: (string-ascii 50),
        amount: uint,
        transfer-date: uint,
        status: uint,
        authorized-by: principal
    }
)

;; Transit operator authorization
(define-map authorized-operators
    { operator: principal }
    { authorized: bool, role: (string-ascii 20) }
)

;; Private Functions

(define-private (is-authorized (caller principal))
    (or 
        (is-eq caller contract-owner)
        (default-to false (get authorized (map-get? authorized-operators { operator: caller })))
    )
)

(define-private (calculate-coverage (balance uint))
    (if (<= balance (var-get max-coverage))
        balance
        (var-get max-coverage)
    )
)

;; Public Functions

;; Card Registration

(define-public (register-card
    (card-id (string-ascii 50))
    (initial-balance uint)
)
    (let
        (
            (owner-count (default-to { count: u0 } (map-get? owner-card-count { owner: tx-sender })))
            (new-count (+ (get count owner-count) u1))
        )
        ;; Check if card already exists
        (asserts! (is-none (map-get? farecards { card-id: card-id })) err-already-exists)
        
        ;; Register card
        (map-set farecards
            { card-id: card-id }
            {
                owner: tx-sender,
                balance: initial-balance,
                protected: false,
                registration-date: block-height,
                last-activity: block-height,
                active: true,
                reported-lost: false
            }
        )
        
        ;; Add to owner's card list
        (map-set owner-cards
            { owner: tx-sender, index: (get count owner-count) }
            { card-id: card-id }
        )
        
        ;; Update owner card count
        (map-set owner-card-count
            { owner: tx-sender }
            { count: new-count }
        )
        
        (ok card-id)
    )
)

(define-public (update-balance
    (card-id (string-ascii 50))
    (new-balance uint)
)
    (let
        (
            (card (unwrap! (map-get? farecards { card-id: card-id }) err-not-found))
        )
        ;; Verify authorization (operator or owner)
        (asserts! 
            (or 
                (is-authorized tx-sender)
                (is-eq tx-sender (get owner card))
            )
            err-unauthorized
        )
        
        ;; Verify card is active
        (asserts! (get active card) err-inactive-card)
        
        ;; Update balance
        (map-set farecards
            { card-id: card-id }
            (merge card {
                balance: new-balance,
                last-activity: block-height
            })
        )
        
        (ok true)
    )
)

;; Protection Operations

(define-public (activate-protection
    (card-id (string-ascii 50))
)
    (let
        (
            (card (unwrap! (map-get? farecards { card-id: card-id }) err-not-found))
            (coverage (calculate-coverage (get balance card)))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner card)) err-unauthorized)
        
        ;; Verify card is active
        (asserts! (get active card) err-inactive-card)
        
        ;; Create protection policy
        (map-set protection-policies
            { card-id: card-id }
            {
                coverage-amount: coverage,
                fee-paid: (var-get protection-fee),
                start-date: block-height,
                expiration-date: (+ block-height u525600), ;; ~1 year in blocks
                claim-count: u0,
                active: true
            }
        )
        
        ;; Update card protection status
        (map-set farecards
            { card-id: card-id }
            (merge card { protected: true })
        )
        
        (ok true)
    )
)

(define-public (renew-protection
    (card-id (string-ascii 50))
)
    (let
        (
            (card (unwrap! (map-get? farecards { card-id: card-id }) err-not-found))
            (policy (unwrap! (map-get? protection-policies { card-id: card-id }) err-no-protection))
            (new-coverage (calculate-coverage (get balance card)))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner card)) err-unauthorized)
        
        ;; Update policy
        (map-set protection-policies
            { card-id: card-id }
            (merge policy {
                coverage-amount: new-coverage,
                fee-paid: (+ (get fee-paid policy) (var-get protection-fee)),
                expiration-date: (+ block-height u525600),
                active: true
            })
        )
        
        (ok true)
    )
)

;; Lost Card Reporting and Replacement

(define-public (report-lost-card
    (card-id (string-ascii 50))
)
    (let
        (
            (card (unwrap! (map-get? farecards { card-id: card-id }) err-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner card)) err-unauthorized)
        
        ;; Check not already reported
        (asserts! (not (get reported-lost card)) err-already-reported)
        
        ;; Mark card as lost and deactivate
        (map-set farecards
            { card-id: card-id }
            (merge card {
                reported-lost: true,
                active: false,
                last-activity: block-height
            })
        )
        
        (ok true)
    )
)

(define-public (request-replacement
    (original-card-id (string-ascii 50))
    (new-card-id (string-ascii 50))
)
    (let
        (
            (original-card (unwrap! (map-get? farecards { card-id: original-card-id }) err-not-found))
            (new-request-id (+ (var-get replacement-id-nonce) u1))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner original-card)) err-unauthorized)
        
        ;; Verify card is reported lost
        (asserts! (get reported-lost original-card) err-invalid-input)
        
        ;; Verify new card ID doesn't exist
        (asserts! (is-none (map-get? farecards { card-id: new-card-id })) err-already-exists)
        
        ;; Create replacement request
        (map-set replacement-requests
            { request-id: new-request-id }
            {
                original-card-id: original-card-id,
                new-card-id: new-card-id,
                owner: tx-sender,
                reported-date: block-height,
                status: status-pending,
                balance-to-transfer: (get balance original-card),
                processing-date: u0,
                completion-date: u0
            }
        )
        
        ;; Update nonce
        (var-set replacement-id-nonce new-request-id)
        
        (ok new-request-id)
    )
)

(define-public (approve-replacement
    (request-id uint)
)
    (let
        (
            (request (unwrap! (map-get? replacement-requests { request-id: request-id }) err-not-found))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Verify status is pending
        (asserts! (is-eq (get status request) status-pending) err-invalid-input)
        
        ;; Update request status
        (map-set replacement-requests
            { request-id: request-id }
            (merge request {
                status: status-approved,
                processing-date: block-height
            })
        )
        
        ;; Register new card
        (try! (register-card (get new-card-id request) u0))
        
        ;; Activate protection if original had it
        (match (map-get? protection-policies { card-id: (get original-card-id request) })
            policy
            (begin
                (map-set protection-policies
                    { card-id: (get new-card-id request) }
                    (merge policy { claim-count: (+ (get claim-count policy) u1) })
                )
                (ok true)
            )
            (ok true)
        )
    )
)

(define-public (execute-transfer
    (request-id uint)
)
    (let
        (
            (request (unwrap! (map-get? replacement-requests { request-id: request-id }) err-not-found))
            (original-card (unwrap! (map-get? farecards { card-id: (get original-card-id request) }) err-not-found))
            (new-card (unwrap! (map-get? farecards { card-id: (get new-card-id request) }) err-not-found))
            (new-transfer-id (+ (var-get transfer-id-nonce) u1))
            (transfer-amount (get balance-to-transfer request))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Verify request is approved
        (asserts! (is-eq (get status request) status-approved) err-invalid-input)
        
        ;; Create transfer record
        (map-set transfer-records
            { transfer-id: new-transfer-id }
            {
                request-id: request-id,
                source-card: (get original-card-id request),
                destination-card: (get new-card-id request),
                amount: transfer-amount,
                transfer-date: block-height,
                status: transfer-completed,
                authorized-by: tx-sender
            }
        )
        
        ;; Update new card balance
        (map-set farecards
            { card-id: (get new-card-id request) }
            (merge new-card {
                balance: transfer-amount,
                protected: (get protected original-card),
                last-activity: block-height
            })
        )
        
        ;; Clear original card balance
        (map-set farecards
            { card-id: (get original-card-id request) }
            (merge original-card { balance: u0 })
        )
        
        ;; Update request status
        (map-set replacement-requests
            { request-id: request-id }
            (merge request {
                status: status-completed,
                completion-date: block-height
            })
        )
        
        ;; Update nonce
        (var-set transfer-id-nonce new-transfer-id)
        
        (ok new-transfer-id)
    )
)

;; Administrative Functions

(define-public (authorize-operator
    (operator principal)
    (role (string-ascii 20))
)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set authorized-operators
            { operator: operator }
            { authorized: true, role: role }
        )
        
        (ok true)
    )
)

(define-public (revoke-operator
    (operator principal)
)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set authorized-operators
            { operator: operator }
            { authorized: false, role: "" }
        )
        
        (ok true)
    )
)

(define-public (set-protection-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protection-fee new-fee)
        (ok true)
    )
)

(define-public (set-replacement-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set replacement-fee new-fee)
        (ok true)
    )
)

(define-public (set-max-coverage (new-max uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set max-coverage new-max)
        (ok true)
    )
)

(define-public (deactivate-card
    (card-id (string-ascii 50))
)
    (let
        (
            (card (unwrap! (map-get? farecards { card-id: card-id }) err-not-found))
        )
        ;; Verify authorization
        (asserts! 
            (or
                (is-authorized tx-sender)
                (is-eq tx-sender (get owner card))
            )
            err-unauthorized
        )
        
        ;; Deactivate card
        (map-set farecards
            { card-id: card-id }
            (merge card { active: false })
        )
        
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-card (card-id (string-ascii 50)))
    (map-get? farecards { card-id: card-id })
)

(define-read-only (get-protection-policy (card-id (string-ascii 50)))
    (map-get? protection-policies { card-id: card-id })
)

(define-read-only (get-replacement-request (request-id uint))
    (map-get? replacement-requests { request-id: request-id })
)

(define-read-only (get-transfer-record (transfer-id uint))
    (map-get? transfer-records { transfer-id: transfer-id })
)

(define-read-only (get-owner-card-count (owner principal))
    (default-to { count: u0 } (map-get? owner-card-count { owner: owner }))
)

(define-read-only (get-owner-card (owner principal) (index uint))
    (map-get? owner-cards { owner: owner, index: index })
)

(define-read-only (is-card-protected (card-id (string-ascii 50)))
    (match (map-get? farecards { card-id: card-id })
        card (ok (get protected card))
        err-not-found
    )
)

(define-read-only (get-card-balance (card-id (string-ascii 50)))
    (match (map-get? farecards { card-id: card-id })
        card (ok (get balance card))
        err-not-found
    )
)

(define-read-only (is-operator-authorized (operator principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

(define-read-only (get-protection-fee)
    (ok (var-get protection-fee))
)

(define-read-only (get-replacement-fee)
    (ok (var-get replacement-fee))
)

(define-read-only (get-max-coverage)
    (ok (var-get max-coverage))
)

(define-read-only (get-replacement-id-nonce)
    (ok (var-get replacement-id-nonce))
)

(define-read-only (get-transfer-id-nonce)
    (ok (var-get transfer-id-nonce))
)


;; title: farecard-protection-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

