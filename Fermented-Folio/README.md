# Premium Vintage Wine Collection Contract

## Overview

The Premium Vintage Wine Collection Contract is a blockchain-based smart contract system for managing digital representations of fine wines stored in professional cellars with verifiable provenance. This contract enables collectors to track, transfer, and manage their wine collections through tokenized bottles, providing secure transfer mechanisms, sharing agreements, and comprehensive vintage cataloging on the Stacks blockchain.

## Features

- Digital representation of premium wine bottles with provenance tracking
- Secure bottle transfer and beneficiary sharing mechanisms
- Certified sommelier system for vintage authentication
- Comprehensive vintage catalog with ratings and provenance seals
- Administrative controls for cellar management
- Emergency recovery procedures

## Contract Information

- **Collection Name**: Vintage Wine Collection
- **Collection Symbol**: VWINE
- **Bottle Fraction**: 8 decimal places
- **Language**: Clarity (Stacks blockchain)

## Core Functionality

### Bottle Management

#### Acquire Bottles
Mints new bottle tokens and assigns them to a collector. Only certified sommeliers can acquire bottles, and bottles must be tied to a cataloged vintage.

```clarity
(acquire-bottles (receiver principal) (bottle-count uint) (vintage-id uint))
```

#### Consume Bottles
Burns bottle tokens from the caller's inventory, representing consumption or removal from circulation.

```clarity
(consume-bottles (bottle-count uint))
```

### Transfer Operations

#### Gift Bottles
Direct transfer of bottles from one collector to another with optional message.

```clarity
(gift-bottles (bottle-count uint) (receiver principal) (message (optional (buff 34))))
```

#### Beneficiary Claim
Allows an authorized beneficiary to transfer bottles on behalf of the collector.

```clarity
(beneficiary-claim (collector principal) (receiver principal) (bottle-count uint))
```

#### Establish Sharing
Grant another principal permission to transfer bottles on your behalf.

```clarity
(establish-sharing (beneficiary principal) (bottle-count uint))
```

### Vintage Catalog Management

#### Catalog Vintage
Records wine vintage details in the blockchain catalog system. Only certified sommeliers can catalog vintages.

```clarity
(catalog-vintage 
  (vintage-year uint) 
  (rating-score uint) 
  (vineyard (string-ascii 100))
  (sommelier principal)
  (provenance-seal (buff 32))
)
```

## Read-Only Functions

### Collection Information
- `get-collection-name`: Returns the collection name
- `get-collection-symbol`: Returns the collection symbol
- `get-bottle-fraction`: Returns decimal fraction
- `get-total-bottles`: Returns total bottles in circulation

### Inventory and Sharing
- `get-collector-inventory (collector principal)`: Returns bottle count for an address
- `get-sharing-agreement (collector principal) (beneficiary principal)`: Returns beneficiary allowance

### Vintage Information
- `get-vintage-details (vintage-id uint)`: Returns vintage specifications for a given ID
- `get-catalog-size`: Returns total number of cataloged vintages

### Cellar Status
- `is-cellar-closed`: Returns whether the cellar is closed

## Administrative Functions

### Access Control
- `certify-sommelier (sommelier principal)`: Grants sommelier certification privileges
- `revoke-sommelier (sommelier principal)`: Removes sommelier certification

### Cellar Control
- `set-cellar-status (closed bool)`: Closes or opens the cellar
- `toggle-acquisition (open bool)`: Enables or disables bottle acquisition
- `toggle-consumption (allowed bool)`: Enables or disables bottle consumption

### Emergency Operations
- `emergency-bottle-recovery (source principal) (destination principal) (bottle-count uint)`: Allows master to move bottles during emergency (requires cellar to be closed)

## Error Codes

- `u400`: Master-only function
- `u401`: Not a collector
- `u402`: Insufficient bottles
- `u403`: Vintage not found
- `u404`: Invalid bottle count
- `u405`: Cellar closed
- `u406`: Unauthorized sommelier
- `u407`: Invalid collector address
- `u408`: Invalid entry data

## Security Features

### Protected Addresses
The contract prevents transfers to:
- Contract address itself
- Burn address (SP000000000000000000002Q6VF78)

### Bottle Count Validation
All bottle counts must be:
- Greater than zero
- Less than or equal to maximum value (u340282366920938463463374607431768211455)

### Role-Based Access
- **Cellar Master**: Full control over cellar settings and emergency functions
- **Certified Sommeliers**: Can acquire bottles and catalog vintages
- **Collectors**: Can transfer and share their bottles

## Data Structures

### Vintage Catalog Record
```clarity
{
  vintage-year: uint,
  rating-score: uint,
  vineyard: (string-ascii 100),
  sommelier: principal,
  provenance-seal: (buff 32)
}
```

## Usage Guidelines

### For Collectors
1. Check your inventory using `get-collector-inventory`
2. Transfer bottles using `gift-bottles`
3. Grant beneficiary permissions using `establish-sharing`
4. Consume bottles when consumption is allowed

### For Sommeliers
1. Must be certified by cellar master
2. Catalog vintages using `catalog-vintage`
3. Acquire bottles tied to vintage IDs
4. Maintain 32-byte provenance seal for authenticity

### For Cellar Master
1. Manage sommelier certification
2. Control cellar closure status
3. Toggle acquisition and consumption
4. Execute emergency recovery when necessary

## Deployment Notes

- The contract deployer becomes the cellar master
- Cellar starts open with acquisition and consumption enabled
- No bottles exist at deployment
- Sommelier list starts empty (master has implicit sommelier rights)

## Vintage Cataloging Requirements

### Vintage Year
- Must be greater than zero
- Should represent actual year (e.g., 1982, 2015)

### Rating Score
- Must be less than or equal to 1000
- Typically represents wine quality rating (e.g., 0-100 scale multiplied by 10)

### Vineyard
- Must be a non-empty ASCII string up to 100 characters
- Should contain complete vineyard and region information

### Provenance Seal
- Must be exactly 32 bytes
- Represents cryptographic hash of provenance documentation
- Should be verifiable against off-chain records

## Best Practices

1. Always verify cellar status before operations
2. Maintain off-chain records of provenance seals and vintage documentation
3. Use detailed vineyard descriptions with complete origin information
4. Implement multi-signature controls for cellar master operations
5. Regular audits of collector inventories and vintage records
6. Emergency procedures should be documented and tested
7. Coordinate bottle acquisition with physical wine storage
8. Maintain clear records of vintage characteristics and ratings
9. Document temperature and storage conditions off-chain
10. Link provenance seals to verified authentication certificates

## Workflow Examples

### Vintage Cataloging and Acquisition Workflow
1. Sommelier catalogs vintage with complete details
2. Vintage receives unique vintage-id
3. Sommelier acquires bottles tied to vintage-id
4. Bottles distributed to collectors
5. Collectors can trade bottles freely

### Bottle Transfer Workflow
1. Collector checks inventory
2. Collector initiates transfer using `gift-bottles`
3. Recipient receives bottles in their inventory
4. Transaction recorded on blockchain

### Beneficiary Sharing Workflow
1. Collector establishes sharing agreement with beneficiary
2. Beneficiary can claim up to authorized amount
3. Each claim reduces remaining allowance
4. Collector can update sharing agreement at any time

## Wine Collection Use Cases

### Personal Collection Management
- Track individual bottles in professional storage
- Monitor collection value over time
- Facilitate insurance documentation
- Enable estate planning and inheritance

### Wine Investment
- Fractional ownership of rare vintages
- Transparent provenance and authenticity
- Simplified trading and liquidity
- Clear ownership records

### Cellar Services
- Professional storage facilities can issue tokens
- Collectors maintain digital inventory
- Simplifies bottle tracking and retrieval
- Reduces physical handling and verification

## Provenance and Authentication

The provenance seal is critical for authenticity verification:
- Should link to off-chain documentation (certificates, photos, storage records)
- May include cryptographic signatures from authentication services
- Should reference chain of custody from vineyard to cellar
- Can incorporate professional grading reports
- Should be immutable once cataloged

## Compliance Considerations

This smart contract handles representation of physical wine assets. Users should ensure compliance with:
- Local alcohol regulations and licensing
- Import/export restrictions for wine
- Age verification requirements
- Tax implications of wine trading
- Professional storage and insurance requirements
- Anti-counterfeiting measures

## Integration with Physical Storage

For effective use, this contract should integrate with:
- Professional wine cellar facilities
- Temperature and humidity monitoring systems
- Physical bottle identification (RFID, serial numbers)
- Authentication and grading services
- Insurance providers
- Shipping and logistics for physical transfers.