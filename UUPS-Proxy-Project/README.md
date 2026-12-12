# UUPS Upgradeable Counter

A Foundry project demonstrating an OpenZeppelin UUPS proxy with a storage-safe V1-to-V2 upgrade. Dependencies are pinned to OpenZeppelin Contracts and Contracts Upgradeable **v5.7.0**. Solidity compiler is pinned to 0.8.24.

## Architecture

The deployment consists of an implementation contract and an ERC-1967 proxy. The implementation contains the code; the proxy holds the durable state and exposes the application address users call. The proxy stores the implementation address in the standardized ERC-1967 slot.

Calls to the proxy execute implementation code with EVM `delegatecall`. The code runs using the proxy's storage and address, while `msg.sender` and `msg.value` remain those of the original call. This is why initialization must be called through the proxy and why state variables must keep compatible slot ordering across upgrades.

UUPS places the upgrade entry point in the implementation. `UUPSUpgradeable` checks that upgrade calls originate through a compatible proxy, and this project restricts `_authorizeUpgrade` to the proxy's owner. The implementation constructor disables initialization on the implementation itself; the proxy is initialized atomically in its constructor to avoid an uninitialized-proxy takeover.

`CounterV2` inherits `CounterV1` without adding or reordering state variables. It adds `resetCounter()`, retaining the V1 storage layout. Keep future upgrades append-only and review storage compatibility before upgrading a live deployment.

## Contracts

- `src/CounterV1.sol`: initializer, owner, counter, increment/decrement, owner-authorized UUPS upgrade.
- `src/CounterV2.sol`: V1 plus owner-only `resetCounter()`.
- `script/Deploy.s.sol`: deploys V1 implementation and initialized `ERC1967Proxy`.
- `script/Upgrade.s.sol`: deploys V2 and upgrades the configured proxy.
- `test/Counter.t.sol`: initialization, access control, counter behavior, upgrade, storage preservation, and V2 behavior.

## Requirements and local checks

Install [Foundry](https://book.getfoundry.sh/getting-started/installation). Dependencies are vendored under `lib/` and pinned in `foundry.lock`.

```bash
forge build
forge test -vvv
```

## Sepolia configuration

Copy `.env.example` to `.env`, then fill in a Sepolia RPC endpoint, a dedicated testnet deployer private key, and an Etherscan API key. Keep `.env` private; `.gitignore` excludes it. The deployer must have Sepolia ETH for deployment and verification transactions. Do not use a mainnet key.

Foundry loads a project `.env` file automatically. You can also export variables in your shell. The commands below read secrets from environment variables; do not put key values directly in command history.

### Deploy V1 and proxy

Review the script and target chain, then simulate before broadcasting. The script reads `PRIVATE_KEY` from the environment, so the matching deployer address should be funded with Sepolia ETH.

```bash
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast --verify
```

The first command simulates; the second broadcasts and submits verification. Record both the proxy and implementation addresses from the broadcast output. Users interact with the proxy address.

### Upgrade to V2

Set `PROXY_ADDRESS` in `.env` to the deployed **proxy** address. Simulate first, then broadcast:

```bash
forge script script/Upgrade.s.sol:Upgrade --rpc-url sepolia
forge script script/Upgrade.s.sol:Upgrade --rpc-url sepolia --broadcast --verify
```

The `PRIVATE_KEY` address must match the proxy owner. Inspect the dry-run, network, proxy address, and implementation before adding `--broadcast`.

### Etherscan verification

`foundry.toml` configures the Sepolia Etherscan API endpoint and reads `ETHERSCAN_API_KEY` from the environment. With `--verify`, Foundry submits verified source metadata as part of the broadcast flow. If verifying separately, pass the deployed **implementation** address, exact compiler settings, and constructor arguments; the proxy has ERC-1967 constructor arguments and is a separate contract. Check both addresses on [Sepolia Etherscan](https://sepolia.etherscan.io/).

For separate verification, after deployment use the source contract identifiers and recorded constructor arguments from Foundry's broadcast artifacts, for example:

```bash
forge verify-contract IMPLEMENTATION_ADDRESS src/CounterV1.sol:CounterV1 --chain sepolia --etherscan-api-key "$ETHERSCAN_API_KEY"
```

Do not attempt to initialize the implementation directly. Initialize and call application functions through the proxy.
