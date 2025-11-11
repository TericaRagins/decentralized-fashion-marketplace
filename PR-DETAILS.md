## Overview

This PR introduces the product-registry smart contract for a decentralized fashion marketplace. The implementation provides designer verification, authenticity certification, complete provenance tracking, and counterfeit prevention for fashion items on the blockchain.

## Key Features

### Designer Management
- Register designer profiles with name and brand
- Verification system for authentic designers
- Track total products per designer
- Join timestamps for designer history
- Verified status badge for credibility

### Product Registration
- Register fashion items with comprehensive metadata
- Product details: name, description, category, size, color
- Pricing management for each item
- Authenticity certificates as 32-byte hashes
- Only verified designers can list products
- Automatic product counting per designer

### Provenance Tracking
- Complete ownership history for each product
- Sequential transfer records with timestamps
- Transfer details including price and parties
- Immutable ownership chain on blockchain
- Multiple ownership records per product

### Authenticity Verification
- Certificate hash validation
- Verify product authenticity by matching certificates
- Counterfeit detection through certificate comparison
- Immutable authenticity markers
- Designer-verified product guarantee

## Contract Functions

### Public Functions
- `register-designer` - Register as a fashion designer
- `verify-designer` - Verify designer credentials
- `register-product` - List authenticated fashion item
- `transfer-product` - Transfer ownership with provenance
- `update-price` - Modify product pricing

### Read-Only Functions
- `get-designer` - Retrieve designer profile
- `get-product` - View product details
- `get-transfer` - Access transfer records
- `get-ownership-record` - Check ownership history
- `verify-authenticity` - Validate product certificate
- `is-verified-designer` - Check designer verification status
- `get-product-count` - Total products registered

## Technical Implementation

- **232 lines** of well-structured Clarity code
- Designer verification requirement before product listing
- Certificate hashing for authenticity validation
- Composite map keys for ownership sequences
- Efficient provenance tracking with sequential records
- Product metadata includes fashion-specific fields (size, color, category)

## Security Features

- Only verified designers can register products
- Owner-only product transfers and price updates
- Immutable authenticity certificates
- Transparent ownership history
- Duplicate designer registration prevention
- Certificate hash validation for counterfeit detection

## Data Models

### Designers
Maps designer principal to profile with verification status and product count

### Products
Comprehensive fashion item registry with designer, owner, metadata, pricing, and certificates

### Transfers
Complete transfer history with from/to parties and prices

### Ownership History
Sequential ownership records for complete provenance chains

## Use Cases

- Luxury fashion authentication
- Designer brand protection
- Second-hand market transparency
- Counterfeit prevention
- Supply chain verification
- Sustainable fashion tracking

## Testing

Contract passes `clarinet check` with standard warnings for unchecked user input (expected for strings and certificates).
