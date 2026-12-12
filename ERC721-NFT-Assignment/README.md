# SufyanNFT ERC-721 Assignment

A beginner-friendly ERC-721 project built with Solidity 0.8.24, OpenZeppelin Contracts 5.1.0, and Foundry. It deploys the `SufyanNFT` collection (`SNFT`), mints token IDs **1** and **2** to the deployer, then transfers token **1** to a recipient.

## Project structure

```text
src/SufyanNFT.sol                 ERC-721 contract
test/SufyanNFT.t.sol              Foundry tests
script/DeploySufyanNFT.s.sol      Sepolia deployment and assignment actions
foundry.toml                      Compiler and Sepolia configuration
```

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- A Sepolia RPC URL
- A funded Sepolia deployer wallet and its private key
- A recipient wallet address
- An Etherscan API key for contract verification

## Setup

Clone the repository including submodules, then enter the project folder:

```sh
git clone --recurse-submodules <repository-url>
cd ERC721-NFT-Assignment
```

If you cloned without `--recurse-submodules`, initialize dependencies:

```sh
git submodule update --init --recursive
```

Copy `.env.example` to `.env` and fill in the values. Keep `.env` private; never commit your real private key.

```sh
cp .env.example .env
```

## Build and test

```sh
forge build
forge test -vv
```

The tests cover collection metadata, minting two distinct IDs, rejecting a duplicate ID, transferring ID 1, and verifying final ownership of both tokens with `ownerOf()`.

## Deploy to Sepolia

Ensure `.env` contains `SEPOLIA_RPC_URL`, `PRIVATE_KEY`, `RECIPIENT_ADDRESS`, and `ETHERSCAN_API_KEY`. Load it into your shell and broadcast:

```powershell
# PowerShell
Get-Content .env | ForEach-Object { if ($_ -match '^([^#][^=]*)=(.*)$') { Set-Item -Path "Env:$($matches[1])" -Value $matches[2] } }
forge script script/DeploySufyanNFT.s.sol:DeploySufyanNFT --rpc-url sepolia --broadcast --verify -vvvv
```

```sh
# macOS/Linux (use this instead of the PowerShell snippet)
set -a && source .env && set +a

forge script script/DeploySufyanNFT.s.sol:DeploySufyanNFT \
  --rpc-url sepolia \
  --broadcast \
  --verify \
  -vvvv
```

The script deploys the contract, mints IDs 1 and 2 to the broadcasting deployer, transfers ID 1 to `RECIPIENT_ADDRESS`, and requests Etherscan verification. The deployer's wallet must have enough Sepolia ETH for gas.

## Verify ownership

Use the deployed contract address in a block explorer or `cast`:

```sh
cast call <CONTRACT_ADDRESS> "ownerOf(uint256)(address)" 1 --rpc-url sepolia
cast call <CONTRACT_ADDRESS> "ownerOf(uint256)(address)" 2 --rpc-url sepolia
```

The first result should be `RECIPIENT_ADDRESS`; the second should be the deployer address. Confirm the transaction succeeded and the address/network is Sepolia before relying on these results.

For a later manual verification attempt:

```powershell
forge verify-contract <CONTRACT_ADDRESS> src/SufyanNFT.sol:SufyanNFT --chain sepolia --etherscan-api-key $env:ETHERSCAN_API_KEY --compiler-version 0.8.24
```

```sh
forge verify-contract <CONTRACT_ADDRESS> src/SufyanNFT.sol:SufyanNFT \
  --chain sepolia \
  --etherscan-api-key "$ETHERSCAN_API_KEY" \
  --compiler-version 0.8.24
```

## Security note

Minting is intentionally unrestricted for this assignment. A production collection should restrict minting to an authorized role or minter. `transferFrom` follows standard ERC-721 behavior; production integrations may prefer `safeTransferFrom` when sending tokens to contracts.
