# EIP3009 Transfer Authorization

A beginner-friendly Foundry project for an ERC-20 token with gasless, signed transfers based on [EIP-3009](https://eips.ethereum.org/EIPS/eip-3009). The token uses Solidity 0.8.24 and OpenZeppelin Contracts 5.0.2.

## What it does

- `transferWithAuthorization` lets any relayer submit a token holder's signed transfer and pay the gas.
- `receiveWithAuthorization` lets only the named recipient submit the signed transfer.
- EIP-712 binds each signature to the token contract and chain.
- ECDSA recovers the signer, and each `(signer, nonce)` can be used only once.
- Time bounds reject authorizations before `validAfter` and after `validBefore`.

The token constructor mints the chosen initial supply to the chosen holder. Amounts use the standard ERC-20 18 decimals.

## Requirements

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git, for fetching Solidity dependencies

## Install and run

From this project directory:

```bash
forge install
forge build
forge test
```

To run one test with details:

```bash
forge test --match-contract AuthorizationTokenTest -vv
```

## How a transfer authorization works

1. The holder chooses `to`, `value`, `validAfter`, `validBefore`, and a fresh 32-byte `nonce`.
2. The holder signs the EIP-712 `TransferWithAuthorization` typed data for this token and chain.
3. The holder gives the signature and fields to a relayer (or the recipient).
4. The submitter calls one of the authorization functions. A successful call transfers tokens and consumes the nonce.

Use a unique, unpredictable nonce for every authorization. Keep signatures private until ready to submit if public submission would be undesirable.

## Deploy to Sepolia

Copy `.env.example` to `.env`, then fill in `SEPOLIA_RPC_URL` and `PRIVATE_KEY`. The private key must belong to a funded Sepolia account. Never commit `.env` or share its contents.

```bash
source .env
forge script script/DeployAuthorizationToken.s.sol:DeployAuthorizationToken \
  --rpc-url sepolia \
  --broadcast
```

The script mints 1,000,000 AUTH to the deployer. To verify the contract later, add your `ETHERSCAN_API_KEY` to `.env` and use Foundry's `--verify` option.

## Project layout

```text
src/AuthorizationToken.sol              ERC-20 and EIP-3009 authorization logic
test/AuthorizationToken.t.sol           Signature, time, nonce, and relayer tests
script/DeployAuthorizationToken.s.sol    Sepolia deployment script
```

## Notes

This is an educational starter project. The signature domain is `Authorization Token`, version `1`; wallets creating signatures must use those exact values and the deployed contract address and chain ID. The `validAfter` timestamp is exclusive and `validBefore` is inclusive, matching EIP-3009.
