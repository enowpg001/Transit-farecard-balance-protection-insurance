# Transit Farecard Balance Protection Insurance

A blockchain-based transportation payment platform for managing farecard registration, protecting stored balances, and processing lost card replacements with automatic fund transfers.

## Overview

This smart contract system provides comprehensive protection for transit farecard balances, ensuring that riders never lose their stored funds due to lost or stolen cards. Built on the Stacks blockchain using Clarity, it offers a transparent, secure, and automated solution for managing farecard protection insurance and replacement processes.

## Features

### Card Registration
- **Farecard Enrollment**: Register transit cards with unique identifiers
- **Owner Verification**: Link cards to blockchain wallet addresses
- **Balance Tracking**: Record and monitor current card balances
- **Protection Status**: Track which cards have active protection coverage
- **Card History**: Maintain complete registration and usage records

### Balance Protection
- **Automatic Coverage**: Protect all registered card balances
- **Real-time Balance Updates**: Sync balance changes with blockchain
- **Protection Verification**: Confirm coverage status before transactions
- **Coverage Limits**: Set maximum protection amounts per card
- **Multi-card Support**: Protect multiple cards per user

### Lost Card Replacement
- **Instant Reporting**: Report lost or stolen cards immediately
- **Automated Suspension**: Prevent unauthorized use of reported cards
- **Replacement Processing**: Issue new card credentials quickly
- **Fund Transfer**: Automatically transfer protected balances to new cards
- **Status Tracking**: Monitor replacement request progress

### Fund Transfer Management
- **Balance Migration**: Move funds from lost cards to replacement cards
- **Transfer Verification**: Ensure accurate fund transfers
- **Transaction Records**: Document all balance transfers
- **Dispute Resolution**: Handle transfer discrepancies
- **Audit Trail**: Complete history of all fund movements

### Customer Protection
- **Zero Liability**: Protected balances fully restored
- **Quick Processing**: Fast replacement and fund transfer
- **Proof of Ownership**: Blockchain-verified card ownership
- **Fraud Prevention**: Secure verification before fund transfers
- **Customer Support Integration**: Track support case status

## Contract Architecture

### farecard-protection-manager
The core contract managing all farecard protection and replacement operations:

- **Card Registration**: Enroll farecards in protection program
- **Balance Management**: Track and update card balances
- **Loss Reporting**: Process lost/stolen card reports
- **Replacement Issuance**: Generate new card credentials
- **Fund Transfers**: Move balances between cards
- **Protection Verification**: Confirm coverage status
- **Fee Management**: Handle protection service fees

## Data Structures

### Farecard Registration
- Card ID (unique identifier)
- Owner Principal (blockchain address)
- Current Balance
- Registration Date
- Protection Status
- Last Activity
- Active/Inactive Status

### Protection Policy
- Policy ID
- Card ID
- Coverage Amount
- Protection Fee
- Start Date
- Expiration Date
- Claim Count
- Active Status

### Replacement Request
- Request ID
- Original Card ID
- New Card ID
- Reported Date
- Replacement Status
- Balance to Transfer
- Processing Date
- Completion Date

### Transfer Record
- Transfer ID
- Source Card ID
- Destination Card ID
- Transfer Amount
- Transfer Date
- Status
- Authorized By

## Key Functions

### Registration Operations
- `register-card`: Enroll new farecard with protection
- `update-balance`: Record balance changes
- `deactivate-card`: Suspend card access
- `get-card-info`: Retrieve card details

### Protection Operations
- `activate-protection`: Enable balance protection
- `verify-coverage`: Check protection status
- `calculate-fee`: Determine protection cost
- `renew-protection`: Extend coverage period

### Replacement Operations
- `report-lost-card`: File lost/stolen card report
- `request-replacement`: Initiate replacement process
- `approve-replacement`: Authorize new card issuance
- `complete-replacement`: Finalize replacement

### Transfer Operations
- `initiate-transfer`: Start balance migration
- `execute-transfer`: Complete fund transfer
- `verify-transfer`: Confirm transfer accuracy
- `get-transfer-status`: Check transfer progress

### Administrative Operations
- `set-protection-fee`: Configure service fees
- `set-coverage-limit`: Set maximum protection amounts
- `process-claim`: Handle balance protection claims
- `generate-reports`: Create activity reports

## Usage Example

```clarity
;; Register a farecard
(contract-call? .farecard-protection-manager register-card
    "CARD123456789"
    u5000) ;; Initial balance in cents

;; Activate protection
(contract-call? .farecard-protection-manager activate-protection
    "CARD123456789"
    u50) ;; Protection fee

;; Report lost card
(contract-call? .farecard-protection-manager report-lost-card
    "CARD123456789")

;; Request replacement with balance transfer
(contract-call? .farecard-protection-manager request-replacement
    "CARD123456789"
    "CARD987654321") ;; New card ID

;; Complete transfer
(contract-call? .farecard-protection-manager execute-transfer
    replacement-request-id)
```

## Benefits

### For Transit Riders
- **Peace of Mind**: Never lose stored transit value
- **Quick Replacement**: Fast card reissuance process
- **No Financial Loss**: Full balance restoration
- **Easy Reporting**: Simple lost card reporting
- **Multiple Card Protection**: Cover all registered cards

### For Transit Agencies
- **Reduced Customer Service**: Automated replacement process
- **Fraud Reduction**: Blockchain-verified ownership
- **Revenue Protection**: Secure balance management
- **Customer Satisfaction**: Better rider experience
- **Operational Efficiency**: Streamlined claim processing

### For the System
- **Transparency**: All transactions on blockchain
- **Security**: Cryptographic ownership verification
- **Automation**: Smart contract-driven processes
- **Auditability**: Complete transaction history
- **Scalability**: Handle millions of cards

## Security Features

- **Ownership Verification**: Only card owners can report losses
- **Multi-signature Approvals**: Critical operations require authorization
- **Fraud Detection**: Pattern analysis for suspicious activity
- **Balance Limits**: Maximum transfer amounts to prevent fraud
- **Time-locked Transfers**: Delays for large balance transfers
- **Audit Logging**: Complete record of all operations

## Protection Coverage

### Standard Coverage
- Lost or stolen card balance protection
- Unlimited replacement requests
- Same-day fund transfers
- 24/7 reporting availability
- Multi-card family coverage options

### Premium Coverage
- Increased balance limits
- Priority processing
- Extended fraud protection
- Automatic balance backups
- Concierge customer support

## Technical Requirements

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Framework**: Clarinet for development and testing
- **Integration**: Transit agency backend systems
- **APIs**: RESTful interfaces for card systems

## Getting Started

1. Clone the repository
2. Install Clarinet
3. Run tests: `clarinet test`
4. Deploy to testnet: `clarinet deploy --testnet`
5. Integrate with transit card system
6. Configure protection fees and limits
7. Launch customer enrollment program

## Fee Structure

### Protection Fees
- **Monthly Fee**: $1.99 per card
- **Annual Fee**: $19.99 per card (2 months free)
- **Family Plan**: $4.99 for up to 5 cards
- **Senior/Student Discount**: 50% off all plans

### Replacement Fees
- **Standard Replacement**: $5.00
- **Express Replacement**: $10.00 (same day)
- **Protection Members**: Free replacements

## Future Enhancements

- Real-time balance synchronization with card readers
- Mobile app for instant card management
- Automatic balance top-up when card is replaced
- Integration with mobile wallet systems
- Family account management
- Usage analytics and spending insights
- Contactless mobile payment as backup
- International transit card support
- Rewards program integration
- Carbon footprint tracking

## Compliance

- **PCI DSS**: Payment card industry standards compliance
- **PII Protection**: Personal information security
- **AML/KYC**: Anti-money laundering compliance
- **Transit Regulations**: Local and federal transit compliance
- **Data Privacy**: GDPR and CCPA compliant

## API Integration

The contract provides endpoints for:
- Card registration and enrollment
- Balance updates from fare collection systems
- Lost card reporting interfaces
- Replacement card activation
- Balance transfer execution
- Customer account management

## Customer Support

- 24/7 phone and chat support
- Mobile app support features
- Online self-service portal
- Transit station kiosks
- Email support
- Social media support channels

## License

MIT License

## Support

For technical support or integration questions, please open an issue in the repository.

## Contributing

Contributions are welcome! Please submit pull requests with improvements or new features.

---

Built with ❤️ for secure and reliable transit payment protection
