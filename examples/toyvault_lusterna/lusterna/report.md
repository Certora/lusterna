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
| 2026-12-08 | toyvault | `8e15acf` | `d7b4b62` | `7d2dc39` |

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
| 3 | [No assets without shares](#property-3) | invariant on `state::Vault` | Refuted | 5/6 |
| 4 | [Exact share and asset accounting](#property-4) | rule | Proven | 2/2 |
| 5 | [Holders can always redeem](#property-5) | rule | Proven | 1/1 |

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
| Invariant on `state::Vault` | `Spec/VaultIsSolvent.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/VaultIsSolvent.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.VaultIsSolvent.new_establishes` | Proven |
| `Spec.VaultIsSolvent.block_preserves` | Proven |
| `Spec.VaultIsSolvent.deposit_preserves` | Proven |
| `Spec.VaultIsSolvent.redeem_preserves` | Proven |
| `Spec.VaultIsSolvent.add_rewards_preserves` | Proven |
| `Spec.VaultIsSolvent.slash_preserves` | Proven |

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

#### P3: No assets without shares

> A vault without shares has no assets.

| Kind | Formalization | Status |
|------|---------------|--------|
| Invariant on `state::Vault` | `Spec/NoAssetsWithoutShares.lean` | **Refuted** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/NoAssetsWithoutShares.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.NoAssetsWithoutShares.new_establishes` | Proven |
| `Spec.NoAssetsWithoutShares.block_preserves` | Proven |
| `Spec.NoAssetsWithoutShares.deposit_preserves` | Proven |
| `Spec.NoAssetsWithoutShares.redeem_preserves` | Proven |
| `Spec.NoAssetsWithoutShares.add_rewards_preserves` | Refuted |
| `Spec.NoAssetsWithoutShares.slash_preserves` | Proven |

</details>

##### Counterexamples

###### `Spec.NoAssetsWithoutShares.add_rewards_preserves`

> Start from an empty vault (`shares = 0`, `assets = 0`, as `Vault::new` creates it) and have the admin call `add_rewards(1)`. The only check is `assets > 0`, so the call succeeds: it sets `vault.assets = 1` and leaves `vault.shares = 0`. The vault now has assets but no shares, which violates "A vault without shares has no assets".

##### Unprovable

None.
<a id="property-4"></a>

#### P4: Exact share and asset accounting

> If `Vault::deposit(address, assets)` succeeds and returns `minted`, then `vault.shares` increases by exactly `minted` and `vault.assets` increases by exactly `assets`. If `Vault::redeem(shares)` succeeds and returns `paid`, then `vault.shares` decreases by exactly `shares` and `vault.assets` decreases by exactly `paid`. In both cases `admin`, `blocked` and `num_blocked` are unchanged.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::deposit`, `state::Vault::redeem` | `Spec/ExactAccounting.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/ExactAccounting.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.ExactAccounting.deposit_exact_accounting` | Proven |
| `Spec.ExactAccounting.redeem_exact_accounting` | Proven |

</details>

##### Unprovable

None.
<a id="property-5"></a>

#### P5: Holders can always redeem

> Let `vault` satisfy `vault.shares <= vault.assets`. For every `shares` with `0 < shares <= vault.shares`, `Vault::redeem(shares)` does not fail. This holds whether or not any address is blocked and after any `add_rewards` or `slash` that left the vault in such a state.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::redeem` | `Spec/HoldersCanRedeem.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/HoldersCanRedeem.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.HoldersCanRedeem.redeem_succeeds` | Proven |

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

- `src/operations.rs`
  - `toyvault::state::Vault::is_blocked`, `toyvault::state::Vault::count_blocked`
    - Replaced: Moved the iterator chain `self.blocked.iter().take(self.num_blocked as usize).filter(|blocked| **blocked == address).count()` unchanged out of `is_blocked` into the new private method `Vault::count_blocked`. `is_blocked` now returns `self.count_blocked(address) > 0`. Under `#[cfg(feature = "lusterna")]`, `count_blocked` calls `Vault::count_blocked_lusterna` in `src/lusterna/operations.rs`. That method uses a `while` loop over index `i` with `i < num_blocked as usize && i < blocked.len()`, and counts the entries that equal `address`. The module is declared with `#[path = "lusterna/operations.rs"]`. `proptest` was added to `[dev-dependencies]`.
    - Failure: Aeneas has no model for `Iterator::filter` or for `count` on `Take`, `Filter` and `slice::Iter`. With `--include`, Charon translated them, but Aeneas failed on their bodies with "Unexpected access to a global" (`Iter::count`) and "Unexpected error" (`Take::count` and `Filter::count` via `Map::fold`).
    - Equivalence test: `operations::lusterna::tests::count_blocked_equivalent, operations::lusterna::tests::count_blocked_edge_cases`

#### Changes to the extraction

The changes to the options that `lusterna/extract-args.sh` passes to Charon and Aeneas.

- Added `--target-dir target/lusterna` to `EXTRA_CARGO_ARGS`. Reason: Without it, the build output of `cargo build` conflicts with the Charon build (known Solana problem).
- Added `--include 'anchor_lang::error::ERROR_CODE_OFFSET'`, `--include 'anchor_lang::error::_::from'` and `--include 'solana_program::pubkey::_::clone'` to `EXTRA_CHARON_ARGS`. Reason: Without these, the constant, the `From<AnchorError> for Error` impl and `Pubkey::clone` were axioms that no opaque pattern matches. With them, Charon and Aeneas translate the items into `Funs.lean`.

<a id="lean-definitions"></a>

#### Lean definitions

Aeneas translates some Rust items to axioms, Lean declarations without a definition. The agent gave these a Lean definition of what the Rust item computes, so the proofs can use it.

| Lean name | Rust item |
|-----------|-----------|
| `solana_program.pubkey.Pubkey` | `solana_program::pubkey::Pubkey (from LusternaLib, imported in TypesExternal.lean; the axiom was removed)` |
| `solana_program.pubkey.Pubkey.Insts.CoreDefaultDefault.default` | `<solana_program::pubkey::Pubkey as core::default::Default>::default (from LusternaLib, imported in FunsExternal.lean; the axiom was removed)` |
| `solana_program.pubkey.Pubkey.Insts.CoreCmpPartialEqPubkey.eq` | `<solana_program::pubkey::Pubkey as core::cmp::PartialEq>::eq (from LusternaLib, imported in FunsExternal.lean; the axiom was removed)` |
| `U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from` | `<u64 as core::convert::TryFrom<u128>>::try_from (from LusternaLib, imported in FunsExternal.lean; the axiom was removed)` |

#### Axioms

These items stay axioms because they match an opaque pattern. Lean has no definition for them, so the proofs hold for any implementation of them.

| Lean name | Opaque pattern |
|-----------|----------------|
| `Str.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |
| `error.VaultError.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |
| `alloc.string.ToString.Blanket.to_string` | `{impl alloc::string::ToString for _}` |

#### Unused opaque patterns

These opaque patterns match no item, so they have no effect: `solana_pubkey::_::create_program_address`, `solana_pubkey::_::find_program_address`, `solana_pubkey::_::try_find_program_address`, `solana_address::syscalls::_::create_program_address`, `solana_address::syscalls::_::find_program_address`, `solana_address::syscalls::_::try_find_program_address`, `spl_associated_token_account::get_associated_token_address`, `spl_associated_token_account::get_associated_token_address_with_program_id`, `spl_associated_token_account_interface::address::get_associated_token_address`, `spl_associated_token_account_interface::address::get_associated_token_address_with_program_id`, `fixed`, `uint`

#### Notes

- The only entrypoint is `crate::operations`, which holds the `impl Vault` methods. No entrypoint reaches `AccountLoader::load_mut`, `load`, or a crate method that wraps them. No translated function writes through one loader and reads through another.
- Both `TypesExternal.lean` and `FunsExternal.lean` add `public import LusternaLib`. `Extraction.Lusterna` is not imported, because the crate does not use `fixed` or `uint`.
- The unmatched opaque patterns name crates that are not in `Cargo.lock`: solana-pubkey, solana-address, spl-associated-token-account, spl-associated-token-account-interface, fixed and uint. Charon gives no report of unmatched patterns, so this list rests on the dependency graph alone.
- In the extracted `count_blocked_lusterna` loop, the `+= 1` steps are `Usize.wrapping_add`. This matches the crate's release profile, where overflow checks are off. The counter is at most 8 and the index stays below the bound, so neither can overflow.


<a id="details-formalize"></a>

### Formalize

Formalize states each property as Lean theorems without proofs. A separate agent checks that the theorems state what the property says.

The theorems that this run of the stage added, changed and removed:

- New theorems: `Spec.VaultIsSolvent.new_establishes`, `Spec.VaultIsSolvent.block_preserves`, `Spec.VaultIsSolvent.deposit_preserves`, `Spec.VaultIsSolvent.redeem_preserves`, `Spec.VaultIsSolvent.add_rewards_preserves`, `Spec.VaultIsSolvent.slash_preserves`, `Spec.NoDilution.deposit_no_dilution`, `Spec.NoDilution.redeem_no_dilution`, `Spec.NoAssetsWithoutShares.new_establishes`, `Spec.NoAssetsWithoutShares.block_preserves`, `Spec.NoAssetsWithoutShares.deposit_preserves`, `Spec.NoAssetsWithoutShares.redeem_preserves`, `Spec.NoAssetsWithoutShares.add_rewards_preserves`, `Spec.NoAssetsWithoutShares.slash_preserves`, `Spec.ExactAccounting.deposit_exact_accounting`, `Spec.ExactAccounting.redeem_exact_accounting`, `Spec.HoldersCanRedeem.redeem_succeeds`
- Updated theorems: none
- Removed theorems: none
