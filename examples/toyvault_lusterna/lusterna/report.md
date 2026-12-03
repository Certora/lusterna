# Lusterna Verification Report

## Contents

- [Summary](#summary)
  - [Scope](#scope)
  - [Trust Assumptions](#trust-assumptions)
- [Properties](#properties)
  - [Overview](#overview)
  - [Details](#details)
- [Induction](#induction)
- [Stage details](#stage-details)
  - [Pre-translate](#details-pre-translate)
  - [Translate](#details-translate)
  - [Formalize](#details-formalize)

<a id="summary"></a>

## Summary

| Date | Crate Name | Commit | Lusterna Commit | Aeneas Version |
|------|------------|--------|-----------------|----------------|
| 2026-12-03 | toyvault | `2fc5683` | `98694d4` | `f383079` |

This report summarizes the formal verification that Lusterna did for *toyvault*.

Lusterna tried to verify **5** properties, of which **5** were formalized in Lean. The formalized properties have the following verdicts:

| Proven | Open | Unprovable | Refuted |
| -------- | ------ | ------------ | --------- |
| 4 | 0 | 0 | 1 |

Each property is expressed in one or more Lean theorems. A property has the first of these statuses that one of its theorems has:

- **Refuted**: a theorem is false as stated. Its section explains the counterexample, which usually points to a bug in the code or to a property that the spec states wrongly.
- **Unprovable**: a theorem cannot be proven due to limitations of the Aeneas framework.
- **Open**: the LLM was neither able to finish the proof nor to find a counterexample.
- **Proven**: the property is formally verified, possibly relying on additional assumptions that are either verified themselves or justified with an explanation that an LLM checked individually.

<a id="scope"></a>

### Scope

Lusterna translated the Rust code that is reachable from the items that match these paths:


- `crate::operations`

#### Code Adjustments


Lusterna edited these files to work around limitations of Charon and Aeneas:


- `src/operations.rs`

- `Cargo.toml`

By default, each edit is checked by an equivalence test. [Translate Stage Details](#details-translate) describes each edit, why it was needed, and its equivalence test, if it has one.

<a id="trust-assumptions"></a>

### Trust Assumptions

Every claim of this report holds only under these assumptions:

1. **Formalization**: the LLM faithfully formalized the informal specification of each property into [Lean theorems](#details) that capture the intended property.
2. **Induction**: the LLM identified every function that creates or changes the struct of an invariant as a [base case or an induction step](#induction).
3. **Added assumptions**: each [assumption](#proven-with-assumptions) that the LLM added to a proof holds where the proof uses it. For assumptions that are not proven, the LLM's given justification is trusted.
4. **Interior mutability**: where a proof goes through a write through a `RefMut` that the translation does not model, the argument of the LLM that the conclusion of the theorem does not depend on that write is correct.
5. **Lean definitions**: the LLM faithfully modelled each item that Aeneas could not translate as a [Lean definition](#lean-definitions) that computes the same as the item.
6. **Rewrites**: the code that the LLM [rewrote](#changes-to-the-rust-code) to work around Charon and Aeneas computes the same as the original. Equivalence tests check most rewrites on random inputs.
7. **Exceptions**: the functions that the informal specification names as exceptions to an invariant are meant to break it.
8. **Host build**: the [changes](#details-pre-translate) that the LLM made so that the crate builds on the host do not change what the crate computes on its target.
9. **Toolchain**: Charon and Aeneas translate the Rust code correctly, Lean checks the proofs correctly, and the Lean libraries that the translation uses model the Rust standard library and the dependencies of the crate correctly.

> [!WARNING]
> Assumptions 1 to 8 rest on work that an LLM did and only an LLM reviewed. No proof checks them. Inspect them before you rely on the claims of this report.

<a id="properties"></a>

## Properties

<a id="overview"></a>

### Overview

| # | Property | Kind | Status | Proven theorems |
|---|----------|------|--------|-----------------|
| 1 | [Vault is solvent](#property-1) | invariant on `state::Vault` | Proven | 6/6 |
| 2 | [No dilution](#property-2) | rule | Proven | 2/2 |
| 3 | [Shares can always be redeemed](#property-3) | rule | Refuted | 0/1 |
| 4 | [Returned amounts match the vault totals](#property-4) | rule | Proven | 2/2 |
| 5 | [Blocked addresses cannot deposit](#property-5) | rule | Proven | 2/2 |

<a id="proven-with-assumptions"></a>

#### Proven with Assumptions

Properties that have status **Proven\*** have at least one theorem whose proof relies on additional assumptions. A proof with an added assumption only holds where the assumption holds. Each assumption is of one of the kinds below. The table lists them from the least to the most review that they need:

| Kind | Assumes | Backed by | Review |
|------|---------|-----------|--------|
| State invariant | An invariant holds for the state before the call. It is an invariant property or one of the [additional invariants](#additional-invs). An induction step can assume its own invariant for another value of its struct. | The Lean proofs of the invariant. Its status shows whether it is verified. | Check the status of the invariant. |
| Natspec | A condition that the natspec of the property states and the theorem lacks. | The specification. | Check the quote against the natspec. |
| Caller precondition | A condition on the arguments that every caller of the function establishes. | An LLM that read each caller that the assumption lists. | Check that each caller establishes the condition. |
| External | A condition on code outside the translation, which Lean cannot check. | The justification of an LLM. | Check the justification against that code. |
| System | A fact that the runtime of the platform guarantees for a value that it produces. | The claim of an LLM about the runtime. | Check the claim against the documentation of the runtime. |
| Reasonable | A condition that no code establishes. It excludes only values that, by its justification, no execution of the program reaches. | Nothing. The condition does not hold for every input. | Decide for each assumption whether to accept it. |

<a id="details"></a>

### Details

Each section gives the property as the spec states it, the Lean theorems that formalize it, and the result of each theorem.

Invariants are proven by induction over the base cases and induction steps that Lusterna infers. An invariant can be **incomplete** if an induction step is missing, or if a function changes its struct through interior mutability.
Refer to [Induction](#induction) for more details on the established inductions principles and their limitations.

An invariant can name exceptions that break it by design. In that case, the respective induction step theorems have the status **Exception** and do not count toward the status of the property.

A property that was not formalized has the status **Skipped**. If the prove stage did not finish, every formalized property has the status **Not run**.

<a id="property-1"></a>

#### P1: Vault is solvent

> A vault never has more shares than assets.

| Kind | Formalization | Status |
|------|---------------|--------|
| Invariant on `state::Vault` | `Spec/VaultSolvent.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/VaultSolvent.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.VaultSolvent.new_solvent` | Proven |
| `Spec.VaultSolvent.block_keeps_solvent` | Proven |
| `Spec.VaultSolvent.deposit_keeps_solvent` | Proven |
| `Spec.VaultSolvent.redeem_keeps_solvent` | Proven |
| `Spec.VaultSolvent.add_rewards_keeps_solvent` | Proven |
| `Spec.VaultSolvent.slash_keeps_solvent` | Proven |

</details>

##### Unprovable

None.
<a id="property-2"></a>

#### P2: No dilution

> If deposit or redeem succeeds on a solvent vault, the assets per share do not decrease: assets_before * shares_after <= assets_after * shares_before.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::deposit`, `state::Vault::redeem` | `Spec/NoDilution.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/NoDilution.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.NoDilution.deposit_no_dilution` | Proven |
| `Spec.NoDilution.redeem_no_dilution` | Proven |

</details>

##### Unprovable

None.
<a id="property-3"></a>

#### P3: Shares can always be redeemed

> On a solvent vault, redeem(shares) succeeds for every amount of shares up to the shares of the vault.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::redeem` | `Spec/RedeemSucceeds.lean` | **Refuted** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/RedeemSucceeds.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.RedeemSucceeds.redeem_succeeds` | Refuted |

</details>

##### Counterexamples

###### `Spec.RedeemSucceeds.redeem_succeeds`

> On a vault with `shares = 0` and `assets > 0` (reachable with `Vault::new` then `add_rewards(5)`), which is solvent, `redeem(0)` satisfies `shares <= vault.shares` but fails: `convert_shares_to_assets(0)` sees `shares != assets` and calls `mul_div_floor(0, assets, 0)`, whose `checked_div` by zero returns `None`, so `redeem` returns `Err(MathOverflow)`. The property's claim that `redeem` succeeds for every amount up to the vault's shares fails for amount `0`.

##### Unprovable

None.
<a id="property-4"></a>

#### P4: Returned amounts match the vault totals

> If `Vault::deposit(address, assets)` succeeds and returns `minted`, then the vault's `assets` field increased by exactly `assets`, its `shares` field increased by exactly `minted`, and its `admin`, `blocked` and `num_blocked` fields are unchanged. If `Vault::redeem(shares)` succeeds and returns `paid`, then the vault's `shares` field decreased by exactly `shares`, its `assets` field decreased by exactly `paid`, and its `admin`, `blocked` and `num_blocked` fields are unchanged. (The caller credits the returned `minted` shares to a position and debits redeemed shares from it, so any difference makes the positions disagree with the vault's totals.)

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::deposit`, `state::Vault::redeem` | `Spec/ReturnedAmounts.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/ReturnedAmounts.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.ReturnedAmounts.deposit_returned_amount` | Proven |
| `Spec.ReturnedAmounts.redeem_returned_amount` | Proven |

</details>

##### Unprovable

None.
<a id="property-5"></a>

#### P5: Blocked addresses cannot deposit

> If `Vault::block(address)` succeeds on a vault, then afterwards `Vault::deposit(a, assets)` on that vault fails, for every `assets`, when `a` is `address` or `a` is any address for which `Vault::is_blocked(a)` was true before the call to `block`. `block` also leaves the vault's `admin`, `shares` and `assets` fields unchanged.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::block`, `state::Vault::deposit` | `Spec/BlockedCannotDeposit.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/BlockedCannotDeposit.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.BlockedCannotDeposit.block_then_deposit_fails` | Proven |
| `Spec.BlockedCannotDeposit.block_keeps_totals` | Proven |

</details>

##### Unprovable

None.

<a id="induction"></a>

## Induction

An invariant is proven by induction over the functions that create or change its struct. A base case is a function that creates a value of the struct: its theorem shows that the value satisfies the invariant. An induction step is an operation that changes a value that it takes as `&mut`: its theorem shows that the operation preserves the invariant for that value. Lusterna tries to find these functions in the Rust source. A function that changes the struct and is not listed under Base cases or Induction steps is not covered by the invariant.


### `state::Vault`

#### Base cases


- `toyvault.operations.Vault.new`

#### Induction steps


- `toyvault.operations.Vault.block`

- `toyvault.operations.Vault.deposit`

- `toyvault.operations.Vault.redeem`

- `toyvault.operations.Vault.add_rewards`

- `toyvault.operations.Vault.slash`


#### Helpers

A helper changes the struct and is only called inside other functions that change the struct. The invariants only have to hold between operations, so a helper has no induction step itself: the induction steps of its callers cover its change.


| Name | Callers |
|------|---------|
| `toyvault.operations.Vault.remove_assets` | `toyvault.operations.Vault.redeem`,`toyvault.operations.Vault.slash` |


<a id="stage-details"></a>

## Stage details

<a id="details-pre-translate"></a>

### Pre-translate

Pre-translate runs only if the crate does not build on the host. An agent then changes the crate so that it builds, without changing what it computes on its target, and a separate agent checks the changes.

The crate builds on the host, so the stage made no changes.

<a id="details-translate"></a>

### Translate

Charon and Aeneas translate the code that the entrypoints reach to Lean. Where they fail on the Rust code, an agent replaces the code with an equivalent version, and a separate agent checks the replacement.

<a id="changes-to-the-rust-code"></a>

#### Changes to the Rust code

The Rust code that Charon or Aeneas failed on, what the agent replaced it with, and the test that checks that the replacement computes the same as the original.

- `Cargo.toml`
  - ``
    - Replaced: Added `[dev-dependencies] proptest = "1"` for the equivalence tests. Cargo.lock was updated to match.
    - Failure: Not a tool failure: the equivalence tests need proptest, which the crate did not list.
    - Equivalence test: None
- `src/operations.rs`
  - `toyvault::state::Vault::is_blocked`
    - Replaced: Under `feature = "lusterna"`, `Vault::is_blocked` calls `operations::lusterna::is_blocked_lusterna` (in src/lusterna/operations.rs). That function replaces the chain `iter().take(n).filter(|b| **b == address).count() > 0` with a `while i < n && i < MAX_BLOCKED` loop that counts the matching entries and returns `count > 0`. Without the feature, the original stays.
    - Failure: The iterator adaptor chain with a closure (`Take`, `Filter`, `count`) left Aeneas with axioms for the `Filter` type and for the `count` and `filter` methods of `Iterator`. The Lean model of the `Iterator` trait has no `count` or `filter` fields, and the skill rules out `--include` for `Iterator` methods.
    - Equivalence test: `operations::lusterna::tests::is_blocked_edge_cases, operations::lusterna::tests::is_blocked_matches, operations::lusterna::tests::is_blocked_matches_random_keys`

#### Changes to the extraction

The changes to the options that `lusterna/extract-args.sh` passes to Charon and Aeneas.

- Added `--target-dir target/lusterna-charon` to EXTRA_CARGO_ARGS. Reason: Known Solana problem: without a separate target directory the Charon build output conflicts with `cargo build`.
- Added `--include 'anchor_lang::error::ERROR_CODE_OFFSET'` to EXTRA_CHARON_ARGS. Reason: Aeneas declared the constant as an axiom; with the include Charon translates it (`6000#u32`) into Funs.lean.
- Added `--include 'anchor_lang::error::{core::convert::From<anchor_lang::error::Error, anchor_lang::error::AnchorError>}::from'` to EXTRA_CHARON_ARGS. Reason: Aeneas declared `From<AnchorError> for Error` as an axiom; with the include Charon translates its body (`Error::AnchorError(ae)`) into Funs.lean.

<a id="lean-definitions"></a>

#### Lean definitions

Aeneas translates some Rust items to axioms, Lean declarations without a definition. The agent gave these a Lean definition of what the Rust item computes, so the proofs can use it.

| Lean name | Rust item |
|-----------|-----------|
| `solana_program.pubkey.Pubkey.Insts.CoreCloneClone.clone` | `solana_program::pubkey::Pubkey::clone (derived Clone of a Copy type: returns *self)` |

#### Axioms

These items stay axioms because they match an opaque pattern. Lean has no definition for them, so the proofs hold for any implementation of them.

| Lean name | Opaque pattern |
|-----------|----------------|
| `Str.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |
| `alloc.string.ToString.Blanket.to_string` | `{impl alloc::string::ToString for _}` |
| `error.VaultError.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |

#### Unused opaque patterns

These opaque patterns match no item, so they have no effect: `{impl core::fmt::Debug for _}`, `{impl core::fmt::LowerHex for _}`, `{impl core::fmt::UpperHex for _}`, `{impl core::fmt::Binary for _}`, `{impl core::fmt::Octal for _}`, `{impl core::fmt::LowerExp for _}`, `{impl core::fmt::UpperExp for _}`, `{impl core::fmt::Pointer for _}`, `{impl core::error::Error for _}`, `core::mem::size_of`, `core::any::type_name`, `alloc::fmt::format`, `solana_program::pubkey::_::create_program_address`, `solana_program::pubkey::_::find_program_address`, `solana_program::pubkey::_::try_find_program_address`, `solana_pubkey::_::create_program_address`, `solana_pubkey::_::find_program_address`, `solana_pubkey::_::try_find_program_address`, `solana_address::syscalls::_::create_program_address`, `solana_address::syscalls::_::find_program_address`, `solana_address::syscalls::_::try_find_program_address`, `spl_associated_token_account::get_associated_token_address`, `spl_associated_token_account::get_associated_token_address_with_program_id`, `spl_associated_token_account_interface::address::get_associated_token_address`, `spl_associated_token_account_interface::address::get_associated_token_address_with_program_id`, `anchor_lang::accounts::account_loader::AccountLoader`, `anchor_lang::accounts::account_loader::_::load`, `anchor_lang::accounts::account_loader::_::load_mut`, `anchor_lang::accounts::account_loader::_::try_from`, `{impl anchor_lang::Key for anchor_lang::accounts::account_loader::AccountLoader<_, _>}`, `fixed`, `uint`

#### Notes

- TypesExternal.lean and FunsExternal.lean import LusternaLib. The axioms of the items that LusternaLib defines were deleted: the type `solana_program.pubkey.Pubkey`, `Pubkey` `eq` and `default`, and `U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from`.
- No entrypoint reaches `AccountLoader::load`, `load_mut` or a crate method that wraps them. The entrypoints (`crate::operations`) are only the inherent methods of `Vault`, so no entrypoint writes through a loader.
- In the Lean code, `mul_div_floor`'s `a as u128 * b as u128` and the counter in `is_blocked_lusterna` become wrapping operations. The release profile has no overflow checks. The u128 product of two u64 values cannot overflow, and the counter is at most 8.


<a id="details-formalize"></a>

### Formalize

Formalize states each property as Lean theorems without proofs. A separate agent checks that the theorems state what the property says.

The theorems that this run of the stage added, changed and removed:

- New theorems: `Spec.VaultSolvent.new_solvent`, `Spec.VaultSolvent.block_keeps_solvent`, `Spec.VaultSolvent.deposit_keeps_solvent`, `Spec.VaultSolvent.redeem_keeps_solvent`, `Spec.VaultSolvent.add_rewards_keeps_solvent`, `Spec.VaultSolvent.slash_keeps_solvent`, `Spec.NoDilution.deposit_no_dilution`, `Spec.NoDilution.redeem_no_dilution`, `Spec.RedeemSucceeds.redeem_succeeds`, `Spec.ReturnedAmounts.deposit_returned_amount`, `Spec.ReturnedAmounts.redeem_returned_amount`, `Spec.BlockedCannotDeposit.block_then_deposit_fails`, `Spec.BlockedCannotDeposit.block_keeps_totals`, `toyvault.operations.Vault.is_blocked.spec`
- Updated theorems: none
- Removed theorems: none
