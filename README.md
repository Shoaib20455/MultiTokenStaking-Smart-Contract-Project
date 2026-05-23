# MultiTokenStaking Smart Contract Project

A comprehensive Ethereum smart contract project for multi-token staking with reward distribution. Users can stake various ERC20 tokens and earn rewards in the form of STR (StakingRewards) tokens.

## Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running Tests](#running-tests)
- [Deployment](#deployment)
- [Usage](#usage)
- [Contract Functions](#contract-functions)
- [Troubleshooting](#troubleshooting)

---

## Features

- ✅ **Multi-Token Support**: Stake multiple ERC20 tokens simultaneously
- ✅ **Dynamic Reward System**: Earn STR tokens based on staking duration and amount
- ✅ **Admin Controls**: Owner can add new tokens for staking with custom reward rates
- ✅ **Pending Rewards Tracking**: View unclaimed rewards before claiming
- ✅ **TypeScript Support**: Full type safety with TypeScript
- ✅ **Hardhat Framework**: Modern Ethereum development environment

---

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Node.js** (v18 or higher)
   - Download from: https://nodejs.org/
   - Verify installation: `node --version`

2. **npm** (usually comes with Node.js)
   - Verify installation: `npm --version`

3. **Git** (optional, for cloning)
   - Download from: https://git-scm.com/

---

## Project Structure

```
.
├── contracts/                 # Smart contract source files
│   ├── MultiTokenStaking.sol # Main staking contract
│   └── ERC20Mock.sol         # Mock ERC20 for testing
├── test/                      # Test files
│   └── MultiTokenStaking.ts   # Test suite
├── scripts/                    # Deployment scripts
│   └── deploy-op.ts          # Optimism chain deployment
├── artifacts/                 # Compiled contract outputs
├── types/                      # TypeScript type definitions
├── hardhat.config.ts          # Hardhat configuration
├── package.json               # Project dependencies
└── tsconfig.json              # TypeScript configuration
```

---

## Installation

Follow these steps to set up the project:

### Step 1: Navigate to Project Directory

```bash
cd Task_01
```

### Step 2: Install Dependencies

Install all required npm packages:

```bash
npm install
```

This will install:
- Hardhat (Ethereum development framework)
- OpenZeppelin contracts (battle-tested smart contracts)
- ethers.js (Ethereum interaction library)
- TypeScript and type definitions
- Testing frameworks (Chai, Mocha)

**Note**: If you encounter permission errors on macOS/Linux, you may need to use `sudo npm install`.

### Step 3: Verify Installation

Check that everything is installed correctly:

```bash
npx hardhat --version
```

You should see the Hardhat version displayed.

---

## Configuration

### Hardhat Networks

The project is configured to work with three networks:

1. **hardhatMainnet** - Simulated Ethereum mainnet (for testing)
2. **hardhatOp** - Simulated Optimism L2 (for testing)
3. **sepolia** - Sepolia testnet (for actual testnet deployment)

### For Sepolia Testnet Deployment

If you plan to deploy to Sepolia testnet, create a `.env` file in the project root:

```env
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
SEPOLIA_PRIVATE_KEY=your_private_key_here
```

**⚠️ SECURITY WARNING**: Never commit `.env` file or private keys to version control!

---

## Running Tests

### Execute All Tests

Run the test suite to verify the smart contracts work correctly:

```bash
npx hardhat test
```

### What the Tests Do

The test suite validates:
1. ✅ Adding new tokens for staking
2. ✅ Staking tokens correctly
3. ✅ Pending rewards calculation
4. ✅ Reward claiming functionality

### Expected Output

You should see output similar to:

```
MultiTokenStaking
  ✓ should add a token for staking
  ✓ should stake tokens
  ✓ should calculate pending rewards correctly
  ...more tests...

X passing (Y seconds)
```

---

## Deployment

### Deploy to Simulated OP Network (Recommended for Testing)

```bash
npx hardhat run scripts/deploy-op.ts --network hardhatOp
```

This will:
1. Compile the smart contracts
2. Deploy the MultiTokenStaking contract to the simulated OP network
3. Output the contract address

### Deploy to Sepolia Testnet (for Real Testing)

```bash
npx hardhat run scripts/deploy-op.ts --network sepolia
```

**Prerequisites**:
- `.env` file configured with SEPOLIA_RPC_URL and SEPOLIA_PRIVATE_KEY
- Some Sepolia ETH in your deployer wallet (get from faucet)

### Expected Deployment Output

```
Deploying MultiTokenStaking contract using the OP chain type
Deploying with account: 0x...
Deploying L2 contract...
MultiTokenStaking deployed successfully to: 0x...
Transaction hash: 0x...
```

---

## Usage

### Interact with the Contract

After deployment, you can interact with the contract through:

1. **Hardhat Console** (Interactive JavaScript shell):

```bash
npx hardhat console --network hardhatOp
```

Then in the console:

```javascript
// Get signer
const [signer] = await ethers.getSigners();

// Get contract
const staking = await ethers.getContractAt("MultiTokenStaking", "CONTRACT_ADDRESS");

// Add a token for staking (admin only)
await staking.addToken(tokenAddress, rewardRate);

// Stake tokens
await staking.stake(tokenAddress, amount);

// Claim rewards
await staking.claimRewards(tokenAddress);

// Get pending rewards
const pending = await staking.getPendingRewards(userAddress, tokenAddress);
console.log("Pending rewards:", pending.toString());
```

2. **Custom Scripts**: Create `.ts` files in the `scripts/` folder and run them:

```bash
npx hardhat run scripts/your-script.ts --network hardhatOp
```

---

## Contract Functions

### Admin Functions (Owner Only)

#### `addToken(address token, uint256 rewardRate)`
Adds a new ERC20 token that users can stake.

**Parameters**:
- `token`: Address of the ERC20 token contract
- `rewardRate`: Rewards per second (in wei)

**Example**:
```javascript
await staking.addToken("0x...", ethers.parseUnits("100", 18));
```

### User Functions

#### `stake(address token, uint256 amount)`
Stake tokens to earn rewards.

**Parameters**:
- `token`: Address of the token to stake
- `amount`: Amount of tokens to stake (in wei)

**Requirements**:
- Token must be approved for transfer
- Token must be added by admin
- Amount must be > 0

#### `claimRewards(address token)`
Claim accumulated rewards for a staked token.

**Parameters**:
- `token`: Address of the token to claim rewards for

**Requirements**:
- Must have staked tokens
- Must have pending rewards

#### `getPendingRewards(address user, address token)`
View pending rewards without claiming.

**Parameters**:
- `user`: Address of the user
- `token`: Address of the staked token

**Returns**: Amount of pending rewards in STR tokens

---

## Troubleshooting

### Problem: "npm install" fails

**Solution**:
```bash
# Clear npm cache
npm cache clean --force

# Try installing again
npm install
```

### Problem: "hardhat command not found"

**Solution**:
```bash
# Install hardhat globally
npm install -g hardhat

# Or use npx (recommended)
npx hardhat <command>
```

### Problem: Tests fail with "Token not found"

**Solution**:
- Ensure you ran `npm install` completely
- Delete `node_modules` and `package-lock.json`, then run `npm install` again

### Problem: Deployment fails with "RPC error"

**Solution**:
- Check your `.env` file is configured correctly
- Verify RPC URL is accessible
- Ensure you have sufficient balance for gas fees

### Problem: "Contract address is null"

**Solution**:
- Wait for the transaction to be mined (may take time on testnet)
- Check the transaction hash in the block explorer
- Verify the RPC endpoint is responding

---

## Additional Commands

### Compile Contracts

```bash
npx hardhat compile
```

### Clean Build Artifacts

```bash
npx hardhat clean
```

### View Hardhat Help

```bash
npx hardhat help
```

### Run Specific Test File

```bash
npx hardhat test test/MultiTokenStaking.ts
```

---

## Resources

- **Hardhat Documentation**: https://hardhat.org/docs
- **OpenZeppelin Contracts**: https://docs.openzeppelin.com/contracts/5.x/
- **ethers.js Documentation**: https://docs.ethers.org/
- **Solidity Documentation**: https://docs.soliditylang.org/
- **Sepolia Testnet Faucet**: https://www.alchemy.com/faucets/ethereum-sepolia

---

## License

ISC

---

**Last Updated**: May 2026

For questions or issues, please refer to the contract source code or the Hardhat documentation.
