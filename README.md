# AquaFlow

A comprehensive water crisis synthetic protocol built on the Stacks blockchain, tokenizing desalination technology, aquifer management, and freshwater resource scarcity as tradeable on-chain assets.

## Overview

AquaFlow addresses the global water crisis by creating a decentralized marketplace for water resource assets. The protocol enables transparent trading, management, and monitoring of critical water infrastructure including desalination facilities, aquifer rights, and scarcity credits through blockchain technology.

## Features

- **Multi-Asset Water Resource Tokenization**: Support for three distinct asset types:
  - Desalination facilities with performance metrics
  - Aquifer management rights with real-time monitoring
  - Freshwater scarcity credits for water-stressed regions

- **Water Credits (WATER) Token**: Native SIP-010 fungible token for protocol operations and asset trading

- **Comprehensive Metrics Tracking**:
  - Desalination: daily output, energy efficiency, operational costs, technology tier
  - Aquifers: water levels, recharge rates, extraction rates, quality scores
  - Scarcity: regional severity index, credit multipliers, expiration blocks

- **Decentralized Trading Platform**: On-chain marketplace for buying and selling water resource assets

- **Asset Valuation System**: Dynamic calculation of asset values based on performance metrics

- **Ownership Management**: Transparent tracking and transfer of asset ownership

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3.0
- **Token Standard**: SIP-010 (Fungible Token)
- **Contract Version**: 1.0.0

### Asset Types

| Type | ID | Description |
|------|-----|-------------|
| Desalination | 1 | Water desalination facilities and infrastructure |
| Aquifer | 2 | Underground water reserve management rights |
| Scarcity Credit | 3 | Tradeable credits representing water scarcity in specific regions |

### Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner-only operation |
| u101 | Not authorized |
| u102 | Insufficient balance |
| u103 | Asset not found |
| u104 | Asset already exists |
| u105 | Invalid amount |
| u106 | Asset inactive |
| u107 | Insufficient credits |
| u108 | Trade not found |
| u109 | Trade already executed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AquaFlow
```

2. Install dependencies:
```bash
cd AquaFlow_contract
npm install
```

3. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Initialize the Contract

```clarity
;; Mint initial supply of 1,000,000 WATER tokens to contract owner
(contract-call? .AquaFlow initialize u1000000000000)
```

### Register a Desalination Facility

```clarity
;; Register a desalination plant with 10 million liter capacity
(contract-call? .AquaFlow register-asset
    u1                              ;; asset-type: desalination
    u10000000                       ;; capacity: 10M liters
    "Dubai, UAE"                    ;; location
    u500000                         ;; valuation: 500K WATER tokens
)

;; Register metrics for the facility (asset-id: 1)
(contract-call? .AquaFlow register-desalination-metrics
    u1                              ;; asset-id
    u500000                         ;; daily-output: 500K liters
    u85                             ;; energy-efficiency: 85%
    u10                             ;; operational-cost: 10 WATER/liter
    u4                              ;; technology-tier: 4 (advanced)
)
```

### Register an Aquifer

```clarity
;; Register an aquifer management right
(contract-call? .AquaFlow register-asset
    u2                              ;; asset-type: aquifer
    u50000000                       ;; capacity: 50M liters
    "California Central Valley"     ;; location
    u1000000                        ;; valuation: 1M WATER tokens
)

;; Register aquifer metrics (asset-id: 2)
(contract-call? .AquaFlow register-aquifer-metrics
    u2                              ;; asset-id
    u75                             ;; water-level: 75%
    u5000000                        ;; recharge-rate: 5M liters/year
    u3000000                        ;; extraction-rate: 3M liters/year
    u90                             ;; quality-score: 90/100
)
```

### Create and Execute Trades

```clarity
;; Create a trade order to sell asset #1 for 600K WATER tokens
(contract-call? .AquaFlow create-trade-order
    u1                              ;; asset-id
    u600000                         ;; price in WATER tokens
)

;; Execute the trade (buyer perspective)
(contract-call? .AquaFlow execute-trade u1)  ;; trade-id
```

### Transfer Water Credits

```clarity
;; Transfer 1000 WATER tokens to another user
(contract-call? .AquaFlow transfer-credits
    u1000
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

### Query Asset Information

```clarity
;; Get asset details
(contract-call? .AquaFlow get-asset u1)

;; Get desalination metrics
(contract-call? .AquaFlow get-desalination-metrics u1)

;; Get aquifer metrics
(contract-call? .AquaFlow get-aquifer-metrics u2)

;; Calculate asset value
(contract-call? .AquaFlow calculate-asset-value u1)

;; Check WATER token balance
(contract-call? .AquaFlow get-credit-balance tx-sender)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`initialize`**
```clarity
(initialize (initial-supply uint))
```
Initializes the contract and mints initial WATER tokens to the contract owner. Owner-only function.

**`mint-credits`**
```clarity
(mint-credits (amount uint) (recipient principal))
```
Mints new WATER tokens to a specified recipient. Owner-only function.

**`update-credit-price`**
```clarity
(update-credit-price (new-price uint))
```
Updates the global WATER credit price in microSTX. Owner-only function.

#### Asset Registration

**`register-asset`**
```clarity
(register-asset (asset-type-id uint) (capacity uint) (location (string-ascii 100)) (valuation uint))
```
Registers a new water resource asset. Returns the new asset ID.

**`register-desalination-metrics`**
```clarity
(register-desalination-metrics (asset-id uint) (daily-output uint) (energy-efficiency uint) (operational-cost uint) (technology-tier uint))
```
Associates performance metrics with a desalination facility. Owner-only for the asset.

**`register-aquifer-metrics`**
```clarity
(register-aquifer-metrics (asset-id uint) (water-level uint) (recharge-rate uint) (extraction-rate uint) (quality-score uint))
```
Associates metrics with an aquifer asset. Owner-only for the asset.

**`register-scarcity-credit`**
```clarity
(register-scarcity-credit (asset-id uint) (region (string-ascii 50)) (severity-index uint) (credit-multiplier uint) (expiry-blocks uint))
```
Registers scarcity credit details for a specific region. Owner-only for the asset.

#### Trading Functions

**`create-trade-order`**
```clarity
(create-trade-order (asset-id uint) (price uint))
```
Creates a new trade order for selling an asset. Asset owner only.

**`execute-trade`**
```clarity
(execute-trade (trade-id uint))
```
Executes a trade order, transferring WATER tokens to the seller and asset ownership to the buyer.

**`transfer-credits`**
```clarity
(transfer-credits (amount uint) (recipient principal))
```
Transfers WATER tokens from sender to recipient.

#### Asset Management

**`update-asset-status`**
```clarity
(update-asset-status (asset-id uint) (active bool))
```
Activates or deactivates an asset for trading. Owner-only for the asset.

**`update-aquifer-level`**
```clarity
(update-aquifer-level (asset-id uint) (new-level uint))
```
Updates the water level percentage for an aquifer asset. Owner-only for the asset.

### Read-Only Functions

**`get-asset`**
```clarity
(get-asset (asset-id uint))
```
Returns complete asset information including owner, type, capacity, location, and valuation.

**`get-desalination-metrics`**
```clarity
(get-desalination-metrics (asset-id uint))
```
Returns performance metrics for a desalination facility.

**`get-aquifer-metrics`**
```clarity
(get-aquifer-metrics (asset-id uint))
```
Returns current metrics for an aquifer asset.

**`get-scarcity-credits`**
```clarity
(get-scarcity-credits (asset-id uint))
```
Returns scarcity credit information for an asset.

**`get-trade-order`**
```clarity
(get-trade-order (trade-id uint))
```
Returns details of a specific trade order.

**`get-total-assets`**
```clarity
(get-total-assets)
```
Returns the total number of registered assets.

**`get-total-trades`**
```clarity
(get-total-trades)
```
Returns the total number of trade orders created.

**`get-credit-balance`**
```clarity
(get-credit-balance (user principal))
```
Returns the WATER token balance for a specific user.

**`get-credit-price`**
```clarity
(get-credit-price)
```
Returns the current WATER token price in microSTX.

**`get-contract-owner`**
```clarity
(get-contract-owner)
```
Returns the contract owner's principal.

**`calculate-asset-value`**
```clarity
(calculate-asset-value (asset-id uint))
```
Calculates the current value of an asset based on its type and metrics.

## Deployment Guide

### Local Development (Devnet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

3. Initialize the contract:
```clarity
(contract-call? .AquaFlow initialize u1000000000000)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer: `https://explorer.stacks.co/`

## Testing

Run the test suite:
```bash
clarinet test
```

Run contract checks:
```bash
clarinet check
```

## Security Notes

### Access Control

- **Owner-Only Functions**: `initialize`, `mint-credits`, and `update-credit-price` are restricted to the contract owner
- **Asset Owner Functions**: Metric registration and asset status updates require asset ownership
- **Trade Authorization**: Only asset owners can create trade orders for their assets

### Important Considerations

1. **Immutable Ownership**: The contract owner is set at deployment and cannot be changed
2. **Asset Validation**: All asset registration requires positive capacity and valuation values
3. **Trade Atomicity**: Trade execution is atomic - credits and ownership transfer together
4. **Inactive Assets**: Inactive assets cannot be traded but retain ownership
5. **Credit Balance Checks**: Trade execution verifies sufficient WATER token balance before execution

### Best Practices

- Always verify asset ownership before performing owner-restricted operations
- Check asset active status before creating trade orders
- Validate sufficient WATER token balance before executing trades
- Monitor aquifer water levels and update regularly for accurate valuations
- Set appropriate expiry blocks for scarcity credits based on regional assessments

### Known Limitations

- Asset metrics cannot be deleted, only updated
- Trade orders cannot be cancelled once created (only executed or left pending)
- Asset type cannot be changed after registration
- No built-in escrow mechanism for complex multi-party trades

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## License

This project is provided as-is for educational and commercial use.

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language to address global water scarcity challenges through decentralized technology.
