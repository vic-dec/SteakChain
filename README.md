# SteakChain

A blockchain-based meat product provenance and quality tracking system built on the Stacks blockchain using Clarity smart contracts. SteakChain creates verifiable digital twins for meat products, ensuring transparency, safety assurance, and full traceability throughout the supply chain.

## Overview

SteakChain enables producers, distributors, inspectors, and retailers to record and verify critical information about meat products on an immutable blockchain ledger. Each product receives a unique identifier and maintains a complete history of quality inspections, ownership transfers, and supply chain events.

## Features

- **Product Registration**: Register meat products with comprehensive metadata including origin, production date, weight, and quality grade
- **Quality Tracking**: Record temperature, pH levels, and inspection results at each stage
- **Supply Chain Management**: Track product transfers between handlers with location and timestamp data
- **Authorization System**: Role-based access control for handlers and inspectors
- **Event Logging**: Immutable audit trail of all supply chain events
- **Status Management**: Update and track product status throughout its lifecycle
- **Data Verification**: Read-only functions for transparent data access and verification

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (Version 3)
- **Epoch**: Latest

### Smart Contract Details
- **Contract Name**: SteakChain
- **Version**: 1.0.0
- **Contract File**: `contracts/SteakChain.clar`

### Data Structures

#### Product Record
```clarity
{
    producer: principal,
    product-type: (string-ascii 50),
    origin: (string-ascii 100),
    production-date: uint,
    weight-kg: uint,
    quality-grade: (string-ascii 20),
    status: (string-ascii 20),
    current-handler: principal,
    created-at: uint
}
```

#### Quality Record
```clarity
{
    inspector: principal,
    temperature-celsius: int,
    ph-level: uint,
    inspection-date: uint,
    notes: (string-ascii 200),
    passed: bool
}
```

#### Supply Chain Event
```clarity
{
    event-type: (string-ascii 50),
    handler: principal,
    location: (string-ascii 100),
    timestamp: uint,
    notes: (string-ascii 200)
}
```

### Error Codes
- `u100`: Owner-only operation
- `u101`: Product or record not found
- `u102`: Unauthorized access
- `u103`: Product already exists
- `u104`: Invalid status

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SteakChain
```

2. Install dependencies:
```bash
cd SteakChain_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

### Project Structure
```
SteakChain/
├── README.md
└── SteakChain_contract/
    ├── contracts/
    │   └── SteakChain.clar
    ├── tests/
    ├── settings/
    ├── Clarinet.toml
    ├── package.json
    └── vitest.config.js
```

## Usage Examples

### Registering a New Product

```clarity
(contract-call? .SteakChain register-product
    "Beef Ribeye"           ;; product-type
    "Ranch XYZ, Texas"      ;; origin
    u1700000000             ;; production-date (Unix timestamp)
    u50                     ;; weight-kg
    "Prime"                 ;; quality-grade
)
;; Returns: (ok u0) - product ID
```

### Adding a Quality Inspection Record

```clarity
(contract-call? .SteakChain add-quality-record
    u0                      ;; product-id
    4                       ;; temperature-celsius
    u55                     ;; ph-level (5.5)
    u1700086400             ;; inspection-date
    "Quality check passed"  ;; notes
    true                    ;; passed
)
;; Returns: (ok u0) - record ID
```

### Transferring Product Ownership

```clarity
(contract-call? .SteakChain transfer-product
    u0                              ;; product-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; new-handler
    "Distribution Center A"          ;; location
    "Transferred to distributor"     ;; notes
)
;; Returns: (ok true)
```

### Updating Product Status

```clarity
(contract-call? .SteakChain update-product-status
    u0              ;; product-id
    "in-transit"    ;; new-status
)
;; Returns: (ok true)
```

### Adding Supply Chain Events

```clarity
(contract-call? .SteakChain add-supply-chain-event
    u0                          ;; product-id
    "processing"                ;; event-type
    "Processing Plant B"        ;; location
    "Cut and packaged"          ;; notes
)
;; Returns: (ok u0) - event ID
```

### Querying Product Information

```clarity
;; Get product details
(contract-call? .SteakChain get-product u0)

;; Get quality record
(contract-call? .SteakChain get-quality-record u0 u0)

;; Get supply chain event
(contract-call? .SteakChain get-supply-chain-event u0 u0)

;; Get total product count
(contract-call? .SteakChain get-product-count)

;; Get quality record count for a product
(contract-call? .SteakChain get-quality-record-count u0)

;; Get event count for a product
(contract-call? .SteakChain get-event-count u0)
```

## Contract Functions Documentation

### Public Functions

#### Authorization Management

**authorize-handler**
```clarity
(authorize-handler (handler principal))
```
Authorizes a handler to interact with the contract. Only callable by contract owner.

**revoke-handler**
```clarity
(revoke-handler (handler principal))
```
Revokes handler authorization. Only callable by contract owner.

#### Product Management

**register-product**
```clarity
(register-product
    (product-type (string-ascii 50))
    (origin (string-ascii 100))
    (production-date uint)
    (weight-kg uint)
    (quality-grade (string-ascii 20)))
```
Registers a new meat product in the system. Returns the product ID. Requires authorization.

**update-product-status**
```clarity
(update-product-status
    (product-id uint)
    (new-status (string-ascii 20)))
```
Updates the status of a product. Only callable by current handler.

**transfer-product**
```clarity
(transfer-product
    (product-id uint)
    (new-handler principal)
    (location (string-ascii 100))
    (notes (string-ascii 200)))
```
Transfers product to a new handler and records the event. Only callable by current handler.

#### Quality Management

**add-quality-record**
```clarity
(add-quality-record
    (product-id uint)
    (temperature-celsius int)
    (ph-level uint)
    (inspection-date uint)
    (notes (string-ascii 200))
    (passed bool))
```
Adds a quality inspection record for a product. Requires authorization.

#### Supply Chain Tracking

**add-supply-chain-event**
```clarity
(add-supply-chain-event
    (product-id uint)
    (event-type (string-ascii 50))
    (location (string-ascii 100))
    (notes (string-ascii 200)))
```
Records a supply chain event for a product. Callable by current handler, owner, or authorized handlers.

### Read-Only Functions

**get-product**
```clarity
(get-product (product-id uint))
```
Retrieves complete product information.

**get-quality-record**
```clarity
(get-quality-record (product-id uint) (record-id uint))
```
Retrieves a specific quality inspection record.

**get-quality-record-count**
```clarity
(get-quality-record-count (product-id uint))
```
Returns the total number of quality records for a product.

**get-supply-chain-event**
```clarity
(get-supply-chain-event (product-id uint) (event-id uint))
```
Retrieves a specific supply chain event.

**get-event-count**
```clarity
(get-event-count (product-id uint))
```
Returns the total number of events for a product.

**get-product-count**
```clarity
(get-product-count)
```
Returns the total number of registered products.

**get-contract-owner**
```clarity
(get-contract-owner)
```
Returns the contract owner's principal.

**is-authorized**
```clarity
(is-authorized (handler principal))
```
Checks if a principal is an authorized handler.

## Testing

Run the test suite using Vitest:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## Deployment Guide

### Local Development with Clarinet

1. Start the Clarinet console:
```bash
cd SteakChain_contract
clarinet console
```

2. Test contract functions in the REPL:
```clarity
(contract-call? .SteakChain get-product-count)
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Check the deployment plan:
```bash
clarinet deployment generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Generate mainnet deployment plan:
```bash
clarinet deployment generate --mainnet
```

3. Review and apply deployment:
```bash
clarinet deployment apply --mainnet
```

4. Verify deployment:
```bash
clarinet deployment check --mainnet
```

## Security Notes

### Access Control
- **Contract Owner**: Has exclusive rights to authorize/revoke handlers
- **Authorized Handlers**: Can register products and add quality records
- **Current Handler**: Can transfer products and update status
- All modifications are logged with timestamp and actor information

### Best Practices
1. **Authorization Management**: Carefully manage handler authorizations to prevent unauthorized access
2. **Data Validation**: Validate all input data before submitting transactions
3. **Handler Transfers**: Only current handlers can transfer products, ensuring chain of custody
4. **Immutable Records**: Once recorded, quality inspections and events cannot be modified
5. **Owner Responsibility**: Protect the owner's private key as it controls authorization

### Known Limitations
- Product data cannot be deleted or modified once registered (only status updates and handler transfers)
- String length limits apply to text fields (see data structures above)
- Temperature values use integers (multiply by 10 for decimal precision)
- pH levels should be multiplied by 10 (e.g., pH 5.5 = u55)

### Audit Recommendations
- Review all authorized handlers regularly
- Monitor supply chain events for anomalies
- Verify quality inspection frequency meets industry standards
- Implement off-chain data validation before blockchain commits
- Consider multi-signature requirements for critical operations

## Use Cases

### Food Safety Compliance
Track temperature controls and inspection records to demonstrate compliance with food safety regulations.

### Supply Chain Transparency
Provide consumers with complete traceability from farm to table through QR codes or web interfaces.

### Quality Assurance
Maintain detailed quality records for premium meat products to justify grading and pricing.

### Recall Management
Quickly identify and trace affected products in the event of contamination or quality issues.

## Contributing

Contributions are welcome. Please ensure all tests pass and add appropriate test coverage for new features.

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the project repository.

---

Built with Clarity on the Stacks blockchain for transparent and secure meat product provenance tracking.
