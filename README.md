# FusionSynth

Synthetic asset protocol minting fusion energy derivatives backed by oracle-fed breakthrough milestones and next-generation power development indicators.

## Overview

FusionSynth is a decentralized protocol built on the Stacks blockchain that enables users to mint synthetic assets (fSYNTH tokens) representing fusion energy derivatives. The protocol tracks real-world fusion energy development milestones through authorized oracles and uses these indicators to influence the minting and valuation of synthetic assets.

The protocol creates a bridge between fusion energy breakthroughs and decentralized finance, allowing participants to gain exposure to the fusion energy sector through collateralized synthetic positions.

## Features

- **Synthetic Asset Minting**: Mint fSYNTH tokens by depositing STX collateral with a minimum 150% collateralization ratio
- **Oracle-Fed Milestones**: Track fusion energy development progress through authorized oracle updates
- **Fusion Development Index**: Dynamic index that aggregates milestone progress to influence synthetic token pricing
- **Power Development Indicators**: Additional metrics tracking next-generation power development
- **Position Management**: Create, modify, and close collateralized positions
- **Liquidation Mechanism**: Automatic liquidation of undercollateralized positions below 120% ratio with 10% liquidator bonus
- **Multi-Oracle Support**: Decentralized oracle system with multiple authorized price feeds
- **Protocol Governance**: Admin controls for oracle management and emergency pause functionality

## Technical Specifications

| Parameter | Value |
|-----------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Token Standard | SIP-010 Fungible Token |
| Minimum Collateral Ratio | 150% |
| Liquidation Threshold | 120% |
| Liquidation Bonus | 10% |
| Maximum Positions per User | 20 |
| Price Precision | 6 decimals (micro-units) |

### Error Codes

| Code | Name | Description |
|------|------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-NOT-ORACLE | Caller is not an authorized oracle |
| u102 | ERR-INVALID-MILESTONE | Milestone does not exist |
| u103 | ERR-INSUFFICIENT-COLLATERAL | Collateral below minimum ratio |
| u104 | ERR-POSITION-NOT-FOUND | Position ID does not exist |
| u105 | ERR-MILESTONE-NOT-ACHIEVED | Referenced milestone not yet achieved |
| u106 | ERR-INVALID-AMOUNT | Invalid amount specified |
| u107 | ERR-ALREADY-LIQUIDATED | Position has already been liquidated |
| u108 | ERR-HEALTHY-POSITION | Position is healthy and cannot be liquidated |
| u109 | ERR-ORACLE-NOT-FOUND | Oracle not found in registry |
| u110 | ERR-MILESTONE-EXISTS | Milestone ID already registered |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:

```bash
git clone https://github.com/your-org/FusionSynth.git
cd FusionSynth
```

2. Install dependencies:

```bash
cd FusionSynth_contract
npm install
```

3. Run Clarinet console for local development:

```bash
clarinet console
```

4. Run tests:

```bash
clarinet test
```

Or using Vitest:

```bash
npm test
```

## Usage Examples

### Initialize the Contract

The contract owner must initialize the protocol before use:

```clarity
(contract-call? .FusionSynth initialize)
```

### Add an Oracle

```clarity
(contract-call? .FusionSynth add-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Register a Fusion Milestone

```clarity
(contract-call? .FusionSynth register-milestone
    u1
    "Net Energy Gain"
    "Achievement of Q>1 in experimental fusion reactor"
    u1000000
    u25)
```

### Update Milestone Progress

```clarity
(contract-call? .FusionSynth update-milestone-progress u1 u750000)
```

### Update Oracle Price

```clarity
(contract-call? .FusionSynth update-oracle-price u2500000)
```

### Mint Synthetic Tokens

Deposit STX collateral to mint fSYNTH tokens:

```clarity
(contract-call? .FusionSynth mint-synth u1000000000)
;; Returns: { position-id: u0, synth-minted: <calculated-amount> }
```

### Add Collateral to Position

```clarity
(contract-call? .FusionSynth add-collateral u0 u500000000)
```

### Burn Synthetic Tokens

Burn fSYNTH to withdraw collateral:

```clarity
(contract-call? .FusionSynth burn-synth u0 u100000000)
;; Returns: { collateral-returned: <calculated-amount> }
```

### Check Position Health

```clarity
(contract-call? .FusionSynth get-position-health u0)
;; Returns: { ratio: u150, healthy: true, liquidatable: false }
```

### Liquidate Undercollateralized Position

```clarity
(contract-call? .FusionSynth liquidate-position u5)
;; Returns: { liquidated-collateral: <amount-with-bonus> }
```

## Contract Functions Documentation

### Administrative Functions

| Function | Access | Description |
|----------|--------|-------------|
| `initialize` | Owner | Initialize contract and set owner as first oracle |
| `add-oracle` | Owner | Add a new authorized oracle address |
| `remove-oracle` | Owner | Remove an oracle from authorized list |
| `set-protocol-paused` | Owner | Pause or unpause the protocol |

### Oracle Functions

| Function | Access | Description |
|----------|--------|-------------|
| `register-milestone` | Oracle | Register a new fusion development milestone |
| `update-milestone-progress` | Oracle | Update progress value for a milestone |
| `update-oracle-price` | Oracle | Update STX/USD price feed |
| `update-power-indicator` | Oracle | Update power development indicator value |

### User Functions

| Function | Access | Description |
|----------|--------|-------------|
| `mint-synth` | Public | Deposit collateral and mint synthetic tokens |
| `add-collateral` | Position Owner | Add more collateral to existing position |
| `burn-synth` | Position Owner | Burn synthetic tokens and withdraw collateral |
| `liquidate-position` | Public | Liquidate undercollateralized position |

### Read-Only Functions

| Function | Returns | Description |
|----------|---------|-------------|
| `is-oracle` | bool | Check if address is authorized oracle |
| `get-milestone` | tuple/none | Get milestone details by ID |
| `get-position` | tuple/none | Get position details by ID |
| `get-user-positions` | list | Get all position IDs for a user |
| `get-oracle-price` | uint | Get current oracle price |
| `get-fusion-index` | uint | Get current fusion development index |
| `get-power-indicator` | tuple/none | Get power indicator by name |
| `get-total-milestones` | uint | Get total registered milestones count |
| `get-total-positions` | uint | Get total positions count |
| `is-protocol-paused` | bool | Check if protocol is paused |
| `calculate-collateral-ratio` | uint | Calculate ratio for given values |
| `get-position-health` | tuple | Get health status of a position |
| `get-contract-balance` | uint | Get contract STX balance |
| `get-synth-balance` | uint | Get user fSYNTH balance |
| `get-total-synth-supply` | uint | Get total fSYNTH supply |

## Deployment Guide

### Local Deployment (Devnet)

1. Start a local Clarinet development environment:

```bash
cd FusionSynth_contract
clarinet integrate
```

2. Deploy contracts to devnet:

```bash
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Testnet Deployment

1. Configure your testnet deployment in `settings/Testnet.toml`

2. Ensure you have testnet STX for deployment fees

3. Deploy to testnet:

```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet deployment in `settings/Mainnet.toml`

2. Review all contract parameters and security considerations

3. Deploy to mainnet:

```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. Initialize the contract:

```clarity
(contract-call? '<deployer>.FusionSynth initialize)
```

2. Add authorized oracles:

```clarity
(contract-call? '<deployer>.FusionSynth add-oracle '<oracle-address>)
```

3. Register initial milestones:

```clarity
(contract-call? '<deployer>.FusionSynth register-milestone u1 "..." "..." u1000000 u25)
```

4. Set initial oracle price:

```clarity
(contract-call? '<deployer>.FusionSynth update-oracle-price u1000000)
```

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove oracles and pause the protocol
- **Authorized Oracles**: Can register milestones, update progress, and set prices
- **Position Owners**: Can only modify their own positions
- **Public**: Anyone can liquidate undercollateralized positions

### Risk Considerations

1. **Oracle Risk**: The protocol relies on authorized oracles for price feeds and milestone data. Compromised oracles could manipulate synthetic token valuations.

2. **Collateralization Risk**: Users must maintain positions above the 150% collateral ratio. Market volatility may cause rapid liquidations.

3. **Smart Contract Risk**: While written in Clarity (a decidable language), users should understand that all smart contracts carry inherent risks.

4. **Liquidation Risk**: Positions below 120% collateralization can be liquidated by anyone. The 10% bonus incentivizes timely liquidations.

### Best Practices

- Always maintain collateral ratios well above the minimum 150% threshold
- Monitor position health regularly during volatile market conditions
- Diversify oracle sources when operating as a protocol administrator
- Test all interactions on testnet before mainnet deployment
- Keep private keys secure and consider multi-sig for admin operations

### Emergency Procedures

The protocol includes an emergency pause mechanism:

```clarity
;; Pause protocol (stops all minting)
(contract-call? .FusionSynth set-protocol-paused true)

;; Resume protocol
(contract-call? .FusionSynth set-protocol-paused false)
```

Note: Pause only affects new minting operations. Users can still add collateral, burn tokens, and close positions while paused.

## Project Structure

```
FusionSynth/
├── FusionSynth_contract/
│   ├── contracts/
│   │   └── FusionSynth.clar    # Main smart contract
│   ├── tests/                   # Test files
│   ├── settings/                # Network configurations
│   ├── Clarinet.toml            # Clarinet configuration
│   ├── package.json             # Node.js dependencies
│   ├── tsconfig.json            # TypeScript configuration
│   └── vitest.config.js         # Test runner configuration
├── .gitignore
└── README.md
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass before submission.

## Disclaimer

This software is provided "as is" without warranty of any kind. Users interact with the protocol at their own risk. Always conduct thorough due diligence before depositing funds into any smart contract.
