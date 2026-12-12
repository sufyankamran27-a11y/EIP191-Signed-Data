# FundMe Foundry Project

A minimal ETH fundraising contract built with Solidity 0.8.24 and Foundry. The deployer owns the contract, each contributor's cumulative ETH amount is recorded, and only the owner can withdraw the full contract balance.

## Requirements

- Foundry (`forge`, `cast`, and `anvil`)
- Git

## Setup

```sh
git clone <repository-url>
cd FundMe-Foundry
forge install
```

This project uses `forge-std` for tests and scripts. The dependency is pinned in `foundry.lock` and tracked as a submodule. If you obtained a source archive without submodules, initialize them with `git submodule update --init --recursive`.

## Build and test

```sh
forge build
forge test -vv
```

## Run locally

Start a local chain in one terminal:

```sh
anvil
```

In another terminal, deploy using one of Anvil's development keys:

```sh
forge script script/DeployFundMe.s.sol:DeployFundMe \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

Set `PRIVATE_KEY` in your shell before running the script; for example, `$env:PRIVATE_KEY="<ANVIL_PRIVATE_KEY>"` in PowerShell or `export PRIVATE_KEY=<ANVIL_PRIVATE_KEY>` in a POSIX shell. The contract owner is the account associated with that key. The `.env.example` shows the expected variable names; copy it to `.env` and set values before use. Keep real keys private.

## Contract behavior

- Call `fund()` with a positive ETH value, or send ETH directly to the contract. Both paths credit `contributions[msg.sender]` and emit `Funded`.
- `withdraw()` sends the entire current balance to the deployer. Calls from any other address revert with `NotOwner`.
- Contributions remain recorded after withdrawal as cumulative historical totals.
- Empty contributions and withdrawals from an empty balance revert.
- Withdrawal uses a checked low-level call and a reentrancy guard.

## Sepolia deployment (optional; not performed)

Set `SEPOLIA_RPC_URL` and `PRIVATE_KEY` in your local environment, then run:

```sh
forge script script/DeployFundMe.s.sol:DeployFundMe \
  --rpc-url sepolia \
  --broadcast
```

Review the target network and key before running. No deployment is performed by the build or test commands.


