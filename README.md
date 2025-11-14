
PropIndex is a decentralized index fund protocol that enables investors to gain diversified exposure to tokenized real estate properties through a single investment vehicle. The platform allows property tokens to be added to the fund, investors to purchase fund shares, and provides automated rebalancing mechanisms.

## Overview

PropIndex creates a bridge between traditional real estate investment and blockchain technology by offering:

- **Diversified Exposure**: Invest in multiple property tokens through a single fund share
- **Fractional Ownership**: Purchase fund shares representing a basket of real estate tokens
- **Transparent Pricing**: Real-time net asset value (NAV) calculation based on underlying property token values
- **Governance Controls**: Fund manager capabilities for adding properties and managing the portfolio
- **Redemption Mechanism**: Convert fund shares back to proportional property token holdings

## Core Features

### Property Token Management
- Add tokenized real estate properties to the index
- Track individual property token allocations
- Update property token valuations
- Monitor total fund holdings

### Investment Operations
- Purchase fund shares with STX
- Automatic allocation across property tokens
- Dynamic share pricing based on NAV
- Minimum investment thresholds

### Redemption System
- Redeem fund shares for underlying property tokens
- Proportional distribution based on holdings
- Cooldown periods for redemptions
- Slippage protection mechanisms

### Portfolio Analytics
- Real-time NAV calculations
- Per-share valuation metrics
- Property token weighting
- Total fund asset tracking

## Technical Architecture

The PropIndex contract implements:

- **Owner-based access control** for administrative functions
- **Mapping-based storage** for property tokens, investor balances, and valuations
- **Mathematical precision** for share calculations and NAV determination
- **Event-driven design** through print statements for transparency
- **Safety checks** for all state-changing operations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- STX for transaction fees

### Installation

```bash
clarinet check
clarinet test
```

### Usage Example

1. **Add Property Tokens** (Fund Manager)
   - Submit property token principal addresses
   - Set initial allocations and valuations

2. **Purchase Fund Shares** (Investors)
   - Send STX to receive proportional fund shares
   - Shares represent fractional ownership of the entire portfolio

3. **Redeem Holdings** (Investors)
   - Exchange fund shares for underlying property tokens
   - Receive proportional allocation of each property token

## Smart Contract Functions

### Administrative
- `initialize-fund`: Set up the index fund with parameters
- `add-property-token`: Include new property tokens in the portfolio
- `update-property-valuation`: Refresh property token prices
- `set-fund-manager`: Transfer management rights

### Investment
- `purchase-shares`: Buy fund shares with STX
- `redeem-shares`: Convert shares to property tokens
- `calculate-nav`: Compute current net asset value

### Read-Only
- `get-share-price`: Current price per share
- `get-investor-balance`: Check share holdings
- `get-property-token-info`: Property token details
- `get-total-fund-value`: Aggregate portfolio value

## Configuration

Key parameters in `Clarinet.toml`:
- Contract name: `prop-index`
- Network settings for devnet, testnet, and mainnet
- Deployment configurations

## Development

Run syntax validation:
```bash
clarinet check
```

Execute test suite:
```bash
clarinet test
```

## Security Considerations

- Only designated fund manager can modify portfolio composition
- Redemption cooldown prevents rapid manipulation
- Minimum investment amounts reduce spam
- Valuation updates require manager authorization
- All transfers include balance verification

## License

MIT License - See LICENSE file for details

## Support

For questions, issues, or contributions, please open an issue in the repository.
