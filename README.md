
## Overview

PropPass transforms traditional property documentation into secure digital certificates that can be transferred, verified, and tracked on-chain. Property owners, real estate agents, and verification authorities interact with a transparent system that eliminates paperwork while maintaining full ownership history.

## Core Features

### Property Registration
- Mint unique NFT passports for real estate assets
- Store comprehensive property metadata (address, size, type, valuation)
- Assign initial ownership with timestamp tracking
- Generate unique property identifiers

### Ownership Management
- Transfer property ownership between verified parties
- Maintain complete transfer history with timestamps
- Track previous owners and transaction sequences
- Enforce ownership verification before transfers

### Verification System
- Designate trusted verification authorities
- Add verified property inspections and certifications
- Record verification timestamps and inspector details
- Maintain verification history per property

### Property Updates
- Update property valuations over time
- Modify property status (active, pending, sold, disputed)
- Record renovation and improvement details
- Track property condition changes

### Query System
- Retrieve complete property details by ID
- Check current ownership status
- View verification history
- Access transfer records
- Query properties by owner

## Technical Architecture

### Data Structures
- **Property Passports**: Core NFT containing property metadata
- **Ownership Records**: Current and historical ownership data
- **Verification Logs**: Inspector certifications and timestamps
- **Transfer History**: Complete chain of custody records

### Access Control
- Contract owner privileges for authority management
- Verification authority permissions for inspections
- Property owner rights for transfers and updates
- Public read access for transparency

## Use Cases

1. **Real Estate Transactions**: Streamlined property transfers with instant verification
2. **Title Insurance**: Immutable ownership history reduces fraud risk
3. **Property Inspections**: Verified condition reports attached to property passport
4. **Market Valuation**: Transparent historical pricing data
5. **Legal Compliance**: Auditable property records for regulatory requirements

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for contract deployment
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd proppass
clarinet check
```

### Testing

```bash
clarinet test
```

## Contract Functions

### Administrative
- `set-verification-authority`: Authorize property inspectors
- `revoke-verification-authority`: Remove inspector permissions

### Property Operations
- `mint-property-passport`: Create new property NFT
- `transfer-property`: Transfer ownership between parties
- `update-property-status`: Modify property state
- `update-property-valuation`: Record new appraisal value
- `add-property-verification`: Inspector adds certification

### Read-Only Queries
- `get-property-details`: Retrieve full property information
- `get-property-owner`: Check current ownership
- `get-verification-count`: Count inspector certifications
- `is-verification-authority`: Check inspector status

## Security Considerations

- Only verified authorities can add property certifications
- Ownership validation required before transfers
- Contract owner manages verification authority list
- Immutable property history prevents record tampering

## License

MIT License

## Contributing

Contributions welcome. Please submit pull requests with clear descriptions and test coverage.

## Support

For issues and questions, open a GitHub issue or contact the development team.
