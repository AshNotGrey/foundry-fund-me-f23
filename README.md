# FundMe

## Overview

FundMe is a Solidity smart contract project that allows users to fund ETH to the contract, with a minimum USD threshold enforced via Chainlink price feeds. Only the contract owner can withdraw the funds. The project is optimized for gas efficiency and includes a comprehensive test suite using Foundry.

## Features

- Accepts ETH funding from any address
- Enforces a minimum funding amount in USD (using Chainlink price feeds)
- Tracks each funder's address and amount funded
- Only the contract owner can withdraw all funds
- Gas optimizations for funder tracking and withdrawals
- Includes fallback and receive functions for direct ETH transfers
- Comprehensive getter functions for transparency

## Contract Details

### FundMe.sol

- `fund()`: Accept ETH if the minimum USD requirement is met. Adds funder only if it's their first time.
- `withdraw()`: Only owner can withdraw all funds. Resets funders and their balances.
- `getFunder(uint256 index)`: Returns the funder address at a given index.
- `getAddressToAmountFunded(address funder)`: Returns the amount funded by a specific address.
- `getOwner()`: Returns the contract owner's address.
- `getFundersCount()`: Returns the number of unique funders.
- `getVersion()`: Returns the Chainlink price feed version.
- `fallback()` and `receive()`: Accept direct ETH transfers and route to `fund()`.

### Gas Optimizations

- Only adds a funder to the array if it's their first time funding
- Uses memory for funders array in `withdraw()` for cheaper reads
- Uses `delete` to reset the funders array

## Setup

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Node.js and npm (for Chainlink contracts)

### Installation

1. Clone the repository:
   ```bash
   git clone <repo-url>
   cd foundry-fund-me-f23
   ```
2. Install dependencies:
   ```bash
   forge install
   npm install
   ```

## Usage

### Compile Contracts

```bash
forge build
```

### Run Tests

```bash
forge test
```

### Coverage

```bash
forge coverage
```

### Deploy

Deployment scripts are provided in the `script/` directory. Example:

```bash
forge script script/DeployFundMe.s.sol --rpc-url <YOUR_RPC_URL> --private-key <YOUR_PRIVATE_KEY> --broadcast
```

## Testing

Tests are located in the `test/` directory and cover:
- Funding logic
- Owner-only withdrawal
- Data structure updates
- Revert conditions

## Project Structure

- `src/`: Solidity contracts
- `script/`: Deployment scripts
- `test/`: Test contracts
- `lib/`: External libraries (Chainlink, forge-std)

## Security Considerations

- Only the owner can withdraw funds
- Minimum funding enforced via Chainlink price feeds
- Custom error for unauthorized withdrawals

## License

This project is licensed under the MIT License.

## Acknowledgements

- Chainlink for price feeds
- Foundry for testing and development
