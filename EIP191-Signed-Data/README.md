# EIP-191 Signed Data Verification

A dependency-free Foundry project for verifying plain-text Ethereum `personal_sign` signatures. The contract builds the EIP-191 personal-message digest, recovers the signing address with `ecrecover`, and compares it to the expected signer.

## EIP-191 personal messages

For the standard `personal_sign` format, the signed digest is:

```text
keccak256("\x19Ethereum Signed Message:\n" + decimal UTF-8 byte length + message bytes)
```

The prefix distinguishes personal messages from transaction signatures. The length is the message's byte length (not its character count), including for non-ASCII text.

`EIP191Verifier.verify(message, signature, expectedSigner)` accepts the standard 65-byte `(r, s, v)` form. It accepts `v` as 0/1 or 27/28, rejects invalid recovery values and non-canonical high-`s` signatures, recovers the address, and returns true only if the recovered nonzero address matches `expectedSigner`. Invalid inputs return false.

## Project structure

```text
EIP191-Signed-Data/
├── src/EIP191Verifier.sol
├── test/EIP191Verifier.t.sol
├── script/Deploy.s.sol
├── foundry.toml
├── .env.example
├── .gitignore
└── README.md
```

There are no external Solidity dependencies. Tests use Foundry's built-in signing cheatcodes.

## Build and test

Install [Foundry](https://book.getfoundry.sh/getting-started/installation), open a terminal in this folder, and run:

```sh
forge build
forge test -vv
```

The tests cover the original signed message, a one-word change, an incorrect signer, an invalid signature, and a signature with the wrong length.

## Deploy to Sepolia

Copy `.env.example` to `.env` and set `SEPOLIA_RPC_URL` to an RPC endpoint and `PRIVATE_KEY` to a dedicated test wallet funded with Sepolia ETH. Never commit or share the private key. Foundry reads `.env` when commands run from this project directory.

PowerShell:

```powershell
Copy-Item .env.example .env
# Edit .env, then:
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast
```

macOS/Linux:

```sh
cp .env.example .env
# Edit .env, then:
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast
```

The script does not deploy automatically; deployment occurs only when you explicitly run the broadcast command. Foundry prints the deployed address and transaction details.

For production use, include application/domain separation and replay protection such as nonces and expirations in the signed data.
