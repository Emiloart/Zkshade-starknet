# ZKShade Starknet (Discontinued!)

ZKShade Starknet is a Cairo prototype for anonymous identity recovery on Starknet. It stores only an opaque `recovery_id -> commitment` mapping, where the commitment is derived from private recovery material and a randomizer, so a user can later prove identity continuity without putting email, phone, username, Supabase UUID, or other personally identifying data on-chain.

## Repository

```text
zkshade-starknet/
|-- README.md
|-- Scarb.toml
|-- src/
|   |-- commitment.cairo
|   `-- lib.cairo
|-- tests/
|   `-- test_zkshade.cairo
`-- deployment_artifacts/
    `-- sepolia.md
```

ShadeFast repo: https://github.com/emiloart/shadefast

Aleo prototype: https://github.com/emiloart/zkshade

## Starknet vs Aleo

This prototype keeps the Aleo architecture but swaps the execution environment. Starknet uses Cairo's native `felt252` field type, Starknet storage `Map<felt252, felt252>`, and the built-in Pedersen hash `pedersen(recovery_key, randomizer)` for commitment computation. The Aleo prototype uses Leo/Aleo field semantics and BHP256-style Aleo primitives rather than Starknet VM built-ins. Starknet also executes through account abstraction by default, so registration and recovery calls are compatible with Starknet smart accounts, session-key flows, and future ShadeFast account-recovery UX.

## Prerequisites

Install Scarb:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://docs.swmansion.com/scarb/install.sh | sh
```

Install Starknet Foundry:

```bash
curl -L https://raw.githubusercontent.com/foundry-rs/starknet-foundry/master/scripts/install.sh | sh
snfoundryup
```

Check the tools:

```bash
scarb --version
snforge --version
sncast --version
```

This repo was validated with `scarb 2.18.0` and Starknet Foundry `0.61.0`.

## Build

```bash
scarb build
```

The Starknet contract artifact is emitted under `target/dev/` for the `ZKShadeIdentityRegistry` contract.

## Test

```bash
snforge test
```

The test suite covers successful registration, duplicate registration rejection, successful recovery, wrong-key failure, wrong-randomizer failure, and unregistered-ID failure.

## Deploy To Starknet Sepolia

Create and fund a Starknet Sepolia account for `sncast`, then declare the contract:

```bash
sncast \
  --account zkshade-sepolia \
  declare \
  --contract-name ZKShadeIdentityRegistry \
  --network sepolia
```

Deploy the declared class:

```bash
sncast \
  --account zkshade-sepolia \
  deploy \
  --class-hash <CLASS_HASH> \
  --network sepolia
```

Record the class hash, contract address, declaration transaction hash, deployment transaction hash, and Voyager links in `deployment_artifacts/sepolia.md`.

## Sample Calls With Starkli

Register a commitment:

```bash
starkli invoke \
  <CONTRACT_ADDRESS> \
  register_commitment \
  1001 \
  <COMMITMENT> \
  --rpc <STARKNET_SEPOLIA_RPC_URL> \
  --account ~/.starkli-wallets/sepolia/account.json \
  --keystore ~/.starkli-wallets/sepolia/keystore.json
```

Verify recovery with a recomputed commitment:

```bash
starkli call \
  <CONTRACT_ADDRESS> \
  verify_recovery \
  1001 \
  <COMMITMENT> \
  --rpc <STARKNET_SEPOLIA_RPC_URL>
```

## Prototype Boundary

This repo proves the Cairo-side recovery primitive only:

- public mapping: opaque `recovery_id -> commitment`
- registration stores a Pedersen commitment derived from private recovery material off-chain or in tests
- recovery succeeds only when the recomputed commitment matches the stored value
- no plaintext identity data is stored or required

The future ShadeFast integration can and will add client-side recovery-material storage, proof/call submission, and a Supabase bridge for restoring an anonymous ShadeFast session after successful Starknet verification.
