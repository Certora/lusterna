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
| 2026-12-16 | toyvault | `dc4c695` | `981373b` | `7d2dc39` |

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
| 4 | [Holders can always exit](#property-4) | rule | Proven | 1/1 |
| 5 | [Blocked address cannot deposit](#property-5) | rule | Proven | 1/1 |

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
| Invariant on `state::Vault` | `Spec/VaultInvariants.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/VaultInvariants.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.VaultInvariants.new_solvent` | Proven |
| `Spec.VaultInvariants.block_solvent` | Proven |
| `Spec.VaultInvariants.deposit_solvent` | Proven |
| `Spec.VaultInvariants.redeem_solvent` | Proven |
| `Spec.VaultInvariants.add_rewards_solvent` | Proven |
| `Spec.VaultInvariants.slash_solvent` | Proven |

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
| Invariant on `state::Vault` | `Spec/VaultInvariants.lean` | **Refuted** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/VaultInvariants.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.VaultInvariants.new_no_assets_without_shares` | Proven |
| `Spec.VaultInvariants.block_no_assets_without_shares` | Proven |
| `Spec.VaultInvariants.deposit_no_assets_without_shares` | Proven |
| `Spec.VaultInvariants.redeem_no_assets_without_shares` | Proven |
| `Spec.VaultInvariants.add_rewards_no_assets_without_shares` | Refuted |
| `Spec.VaultInvariants.slash_no_assets_without_shares` | Proven |

</details>

##### Counterexamples

###### `Spec.VaultInvariants.add_rewards_no_assets_without_shares`

> Start from a freshly created vault (`Vault::new`): `shares = 0`, `assets = 0`. Call `add_rewards(5)`. The `assets > 0` check passes, `assets` becomes `5`, and `shares` stays `0`, and the call returns `Ok(())`. The resulting vault has no shares but holds `5` assets, which violates "A vault without shares has no assets".

##### Unprovable

None.
<a id="property-4"></a>

#### P4: Holders can always exit

> On a vault with `shares <= assets` and `shares > 0`, `redeem(s)` does not fail for any `s` with `0 < s <= shares`. Then the vault's `shares` decreases by exactly `s`, and its `assets` decreases by exactly the returned amount. Holders of shares must always be able to leave a solvent vault; if they cannot, their funds are locked.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::redeem` | `Spec/HoldersCanAlwaysExit.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/HoldersCanAlwaysExit.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.HoldersCanAlwaysExit.redeem_succeeds` | Proven |

</details>

##### Unprovable

None.
<a id="property-5"></a>

#### P5: Blocked address cannot deposit

> If `block(address)` succeeds on a vault, then `deposit(address, assets)` called directly on the resulting vault, with no other call in between, fails for every `assets`. The blocklist is how the admin stops an address from entering the vault, so a blocked address must never get shares.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::block`, `state::Vault::deposit` | `Spec/BlockedAddressCannotDeposit.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/BlockedAddressCannotDeposit.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.BlockedAddressCannotDeposit.block_then_deposit_fails` | Proven |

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
  - `toyvault::state::Vault::is_blocked`
    - Replaced: Under `feature = "lusterna"`, `Vault::is_blocked` calls `lusterna::is_blocked_lusterna` (src/lusterna/operations.rs). That function uses a `while` loop over indices `i < num_blocked as usize && i < MAX_BLOCKED` and sets a `found` flag when `blocked[i] == address`, in place of `iter().take(..).filter(..).count() > 0`. The original stays under `cfg(not(feature = "lusterna"))`. Added `proptest` to `[dev-dependencies]`.
    - Failure: Aeneas has no model for `Iterator::filter`, `Filter::count`, `Take::count`, `Iterator::count`, `slice::Iter::count` or the `Filter` type, so it left them as axioms. Including them with `--include` made Aeneas fail on the body of `Filter::count`, which goes through `map`, `fold` and `Sum`.
    - Equivalence test: `operations::lusterna::tests::is_blocked_matches, operations::lusterna::tests::is_blocked_edge_cases`

#### Changes to the extraction

The changes to the options that `lusterna/extract-args.sh` passes to Charon and Aeneas.

- Added `--target-dir target/lusterna-charon` to EXTRA_CARGO_ARGS. Reason: The Solana known problem: without a separate target dir, the build output of `cargo build` conflicts with the Charon build.

#### Unused opaque patterns

These opaque patterns match no item, so they have no effect: `solana_pubkey::_::create_program_address`, `solana_pubkey::_::find_program_address`, `solana_pubkey::_::try_find_program_address`, `solana_address::syscalls::_::create_program_address`, `solana_address::syscalls::_::find_program_address`, `solana_address::syscalls::_::try_find_program_address`, `spl_associated_token_account::get_associated_token_address`, `spl_associated_token_account::get_associated_token_address_with_program_id`, `spl_associated_token_account_interface::address::get_associated_token_address`, `spl_associated_token_account_interface::address::get_associated_token_address_with_program_id`

#### Notes

- LusternaLib defines all of the remaining template axioms: `U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from` (Core/Num), `anchor_lang.error.ERROR_CODE_OFFSET` (AnchorLang/Error), and the `solana_program.pubkey.Pubkey` type with its Clone, Default and PartialEq impls (SolanaProgram/Pubkey). FunsExternal.lean and TypesExternal.lean therefore only add the template's imports, opens and options to the imports that setup wrote, with no declarations of their own.
- No entrypoint reaches `load_mut`, `load` or a crate method that wraps them. The entrypoint `crate::operations` contains only pure `Vault` methods.


<a id="details-formalize"></a>

### Formalize

Formalize states each property as Lean theorems without proofs. A separate agent checks that the theorems state what the property says.

The theorems that this run of the stage added, changed and removed:

- New theorems: `Spec.VaultInvariants.new_solvent`, `Spec.VaultInvariants.block_solvent`, `Spec.VaultInvariants.deposit_solvent`, `Spec.VaultInvariants.redeem_solvent`, `Spec.VaultInvariants.add_rewards_solvent`, `Spec.VaultInvariants.slash_solvent`, `Spec.VaultInvariants.new_no_assets_without_shares`, `Spec.VaultInvariants.block_no_assets_without_shares`, `Spec.VaultInvariants.deposit_no_assets_without_shares`, `Spec.VaultInvariants.redeem_no_assets_without_shares`, `Spec.VaultInvariants.add_rewards_no_assets_without_shares`, `Spec.VaultInvariants.slash_no_assets_without_shares`, `Spec.NoDilution.deposit_no_dilution`, `Spec.NoDilution.redeem_no_dilution`, `Spec.HoldersCanAlwaysExit.redeem_succeeds`, `Spec.BlockedAddressCannotDeposit.block_then_deposit_fails`
- Updated theorems: none
- Removed theorems: none
