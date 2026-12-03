# toyvault

toyvault is a simple tokenized vault for Solana, written with [Anchor](https://www.anchor-lang.com/) to be used as an example for Lusterna.

## Overview

Users deposit assets into a vault and receive shares in return. Shares can be redeemed for a pro rata part of the vault's assets. The vault keeps the accounting only: it moves no tokens, and the assets and shares are numbers in the vault and position accounts.

```mermaid
flowchart TD
    subgraph Positions["Positions"]
        Alice["Alice<br/><br/>shares: 75"]
        Bob["Bob<br/><br/>shares: 25"]
    end
    subgraph Vault["Vault"]
        VaultX["assets: 200<br/>shares: 100"]
    end

Positions --- Vault
```

## Operations

- `deposit`: deposit assets and obtain shares
- `redeem`: burn shares and obtain assets
- `add_rewards`: add assets to the vault without issuing shares, which raises the value of every share
- `slash`: deduct assets from the vault without burning shares, which lowers the value of every share
- `block`: add an address to the vault's blocklist, after which the address can no longer deposit. A vault blocks at most `MAX_BLOCKED` addresses.

While a vault has as many shares as assets, one share is worth one asset. Otherwise `deposit` issues `assets * shares / total_assets` shares and `redeem` returns `shares * total_assets / total_shares` assets. Both round down, in favour of the vault.

## Instructions

| Instruction | Signer | Effect |
| --- | --- | --- |
| `initialize` | admin | Creates an empty vault with the signer as admin. |
| `open_position` | owner | Creates the signer's position in a vault, at the address derived from the seeds `"position"`, the vault and the owner. |
| `deposit(assets)` | owner | Deposits `assets` and credits the issued shares to the signer's position. |
| `redeem(shares)` | owner | Debits `shares` from the signer's position and redeems them. |
| `add_rewards(assets)` | admin | Adds `assets` as rewards. |
| `slash(assets)` | admin | Slashes `assets`. |
| `block(address)` | admin | Blocks `address` from depositing. |

`deposit` and `redeem` fail unless the position belongs to the vault and the signer owns it. `deposit` also fails if the signer is blocked. `add_rewards`, `slash` and `block` fail unless the signer is the vault's admin.

## Code structure

- [src/state.rs](src/state.rs) defines the accounts `Vault` and `Position`.
- [src/operations.rs](src/operations.rs) holds the methods of `Vault`, which implement the operations on the vault's assets and shares, independent of the Solana runtime:
  1. `Vault::deposit(address, assets)`
  2. `Vault::redeem(shares)`
  3. `Vault::add_rewards(assets)`
  4. `Vault::slash(assets)`
  5. `Vault::block(address)`
- [src/lib.rs](src/lib.rs) holds the Anchor program: the instruction handlers and their account structs. Each handler checks the signer, updates the position and calls the `Vault` method of its operation.
- [src/math.rs](src/math.rs) holds `mul_div_floor`, the rounded down `a * b / c` of the share conversions.
- [src/error.rs](src/error.rs) holds the error codes of the program.

## Disclaimer

The code is for educational purposes only. It is not production-ready and may contain bugs or security vulnerabilities.
