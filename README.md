A blockchain-based platform enabling students to purchase, own, and resell digital textbook licenses through tokenized ownership on the Stacks blockchain.

## Overview

This smart contract creates a decentralized marketplace where educational textbooks are represented as blockchain-backed digital licenses. Students can buy textbooks at full or discounted prices, use them throughout their academic period, and resell their licenses to other students when no longer needed. Publishers list their textbooks with pricing and metadata, while maintaining control over royalty structures that ensure they benefit from secondary market transactions.

## Core Features

### Publisher Management
- Register as verified publishers
- List textbooks with detailed metadata (title, author, ISBN, edition, subject)
- Set initial pricing and resale royalty percentages
- Update textbook information and availability
- Withdraw accumulated earnings from sales

### Student Licensing
- Purchase textbook licenses with transparent pricing
- Own verifiable digital licenses recorded on-chain
- Transfer licenses to other students through marketplace sales
- List owned licenses for resale at custom prices
- Cancel listings and retain ownership
- View complete license history and ownership records

### Marketplace Operations
- Browse available textbooks and active listings
- Purchase licenses from publishers or other students
- Automated royalty distribution on resale transactions
- Fair pricing mechanisms for primary and secondary markets
- Transparent transaction history

## Technical Architecture

### Data Structures
- **Publishers**: Identity verification and registration system
- **Textbooks**: Comprehensive metadata storage with pricing models
- **Licenses**: Unique ownership records with transferability
- **Listings**: Active marketplace offers with pricing and seller information
- **Transaction Ledger**: Complete audit trail of all marketplace activity

### Security Features
- Owner-only administrative controls
- Publisher verification requirements
- License ownership validation before transfers
- Active listing verification
- Duplicate listing prevention
- Royalty calculation safeguards

## Use Cases

**For Students:**
- Purchase required course materials as digital licenses
- Recover costs by reselling textbooks after course completion
- Verify authentic textbook ownership
- Access competitive pricing on secondary market

**For Publishers:**
- Reach students directly through blockchain marketplace
- Earn royalties on every resale transaction
- Maintain pricing control and intellectual property rights
- Reduce piracy through verifiable licensing

**For Institutions:**
- Enable affordable textbook access for students
- Support sustainable educational material circulation
- Provide transparent pricing and ownership verification

## Smart Contract Capabilities

- License minting and ownership tracking
- Automated royalty calculations and distributions
- Marketplace listing management
- Purchase and transfer execution
- Publisher earnings accumulation
- Comprehensive data queries for all entities

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions
- Basic understanding of Clarity smart contracts

### Installation
```bash
clarinet new tokenized-textbook-marketplace
cd tokenized-textbook-marketplace
clarinet check
```

### Testing
```bash
clarinet test
```

## Contract Functions

### Administrative
- `set-contract-owner`: Transfer contract ownership

### Publisher Functions
- `register-publisher`: Register as textbook publisher
- `list-textbook`: Add new textbook to marketplace
- `update-textbook`: Modify textbook information
- `withdraw-earnings`: Claim accumulated sales revenue

### Student Functions
- `purchase-license`: Buy textbook license from publisher
- `list-license-for-resale`: Offer owned license for sale
- `cancel-listing`: Remove active listing
- `purchase-resale-license`: Buy license from another student

### Read-Only Functions
- `get-textbook`: Retrieve textbook details
- `get-license`: View license information
- `get-listing`: Check active listing details
- `get-publisher-earnings`: View publisher balance
- `is-publisher`: Verify publisher status
- `get-license-owner`: Check license ownership

## Economic Model

- Publishers set initial textbook prices
- Publishers define resale royalty percentages (0-50%)
- Students control resale pricing for their licenses
- Automatic royalty distribution to publishers on resales
- Transparent fee structure with no hidden costs

## License Verification

Each license is a unique, non-fungible token representing textbook access rights. Ownership is cryptographically verified on-chain, preventing unauthorized duplication or use.

## Future Enhancements

- Rental licensing models with time-based access
- Bundle purchasing for multiple textbooks
- Reputation systems for buyers and sellers
- Integration with educational platforms
- Multi-edition upgrade paths

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Framework

## Contributing

This project follows standard Clarity development practices. All contributions should maintain code quality, pass syntax checks, and include appropriate test coverage.

## Support

For questions about smart contract implementation or marketplace operations, refer to the Clarity language documentation and Stacks blockchain resources.
