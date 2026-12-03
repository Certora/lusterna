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
| 2026-12-03 | toyvault | `107ad07` | N/A | `f383079` |

This report summarizes the formal verification that Lusterna did for *toyvault*.

Lusterna tried to verify **5** properties, of which **5** were formalized in Lean. The formalized properties have the following verdicts:

| Proven | Open | Unprovable | Refuted |
| -------- | ------ | ------------ | --------- |
| 3 | 0 | 0 | 2 |

Each property is expressed in one or more Lean theorems. A property has the first of these statuses that one of its theorems has:

- **Refuted**: a theorem is false as stated. Its section explains the counterexample, which usually points to a bug in the code or to a property that the spec states wrongly.
- **Unprovable**: a theorem cannot be proven due to limitations of the Aeneas framework.
- **Open**: the LLM was neither able to finish the proof nor to find a counterexample.
- **Proven**: the property is formally verified, possibly relying on additional assumptions that are either verified themselves or justified with an explanation that an LLM checked individually.

<a id="scope"></a>

### Scope

Lusterna translated the Rust code that is reachable from the items that match these paths:


- `crate::state::Vault::new`

- `crate::state::Vault::deposit`

- `crate::state::Vault::redeem`

- `crate::state::Vault::add_rewards`

- `crate::state::Vault::slash`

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
| 1 | [Vault is solvent](#property-1) | invariant on `state::Vault` | Proven | 5/5 |
| 2 | [No dilution](#property-2) | rule | Proven | 2/2 |
| 3 | [Shares can always be redeemed](#property-3) | rule | Refuted | 0/1 |
| 4 | [Deposit into a vault without shares](#property-4) | rule | Refuted | 0/1 |
| 5 | [Redeem pays the pro rata assets](#property-5) | rule | Proven | 1/1 |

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
| `Spec.VaultIsSolvent.new_solvent` | Proven |
| `Spec.VaultIsSolvent.deposit_keeps_solvent` | Proven |
| `Spec.VaultIsSolvent.redeem_keeps_solvent` | Proven |
| `Spec.VaultIsSolvent.add_rewards_keeps_solvent` | Proven |
| `Spec.VaultIsSolvent.slash_keeps_solvent` | Proven |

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
| Rule over `state::Vault::redeem` | `Spec/SharesCanAlwaysBeRedeemed.lean` | **Refuted** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/SharesCanAlwaysBeRedeemed.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.SharesCanAlwaysBeRedeemed.redeem_succeeds` | Refuted |

</details>

##### Counterexamples

###### `Spec.SharesCanAlwaysBeRedeemed.redeem_succeeds`

> Counterexample: v = { admin := any, shares := 0, assets := 1 }, shares = 0. Hypotheses hold: Solvent v (0 <= 1) and shares = 0 <= v.shares = 0. Rust `Vault::redeem` (src/state.rs): `convert_shares_to_assets(0)`: `self.shares == self.assets` is 0 == 1, false, so it calls `mul_div_floor(0, 1, 0)` (src/math.rs): product = 0, `product.checked_div(0)` returns None, `.ok_or(VaultError::MathOverflow)?` returns Err(MathOverflow); redeem propagates it with `?`, returning Err. The conclusion requires redeem to return Ok (the `.Err _ => False` branch), so it fails. The state is reachable: Vault::new gives (0, 0), and add_rewards(1) by the admin gives (0, 1), solvent; `shares` is a user argument of the `redeem` instruction (position.shares.checked_sub(0) succeeds), so no invariant, caller precondition, System or Reasonable assumption excludes it. In a scratch file (deleted) I checked with the proven step lemmas (mul_div_floor.fspec, convert_shares_to_assets.fspec) that `redeem {shares := 0, assets := 1} 0` never returns Ok: after `unfold state.Vault.redeem; step*`, the convert result is Err (mul_div_floor yields Ok only when the divisor is nonzero), so the goal of the theorem at that result is `False`.

##### Unprovable

None.
<a id="property-4"></a>

#### P4: Deposit into a vault without shares

> On a solvent vault whose shares are 0, deposit(assets) with assets > 0 and vault.assets + assets <= u64::MAX does not fail and issues at least one share. (Intent from the README: users deposit assets and receive shares; a vault whose shares were all redeemed while assets remain, for example rewards, must still accept deposits.)

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::deposit` | `Spec/DepositIntoVaultWithoutShares.lean` | **Refuted** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/DepositIntoVaultWithoutShares.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.DepositIntoVaultWithoutShares.deposit_without_shares_issues_shares` | Refuted |

</details>

##### Counterexamples

###### `Spec.DepositIntoVaultWithoutShares.deposit_without_shares_issues_shares`

> Counterexample: v = { admin := any, shares := 0, assets := 1 }, assets = 1. All hypotheses hold: Solvent v (0 <= 1), v.shares = 0, 0 < assets, v.assets + assets = 2 <= u64::MAX. Rust `Vault::deposit` (src/state.rs): `require!(assets > 0)` passes; `convert_assets_to_shares(1)`: `self.shares == self.assets` is 0 == 1, false, so it calls `mul_div_floor(1, 0, 1)` = (1*0)/1 = 0 and returns Ok(0); then `require!(shares > 0, VaultError::ZeroAmount)` fails, so deposit returns Err(ZeroAmount). The conclusion requires the `.Err _ => False` branch never to be taken (and that deposit returns Ok with issued >= 1), so it fails. In general every vault with shares = 0 and assets > 0 issues 0 shares (assets * 0 / vault.assets = 0) and rejects the deposit. The state is reachable: Vault::new gives (shares 0, assets 0) and add_rewards(1) gives (0, 1), which is solvent; so no invariant of the state excludes it, and `assets` is a user argument of the `deposit` instruction, so no caller precondition, System or Reasonable assumption excludes it. I proved the step lemmas for convert_assets_to_shares and mul_div_floor and, in a scratch file (deleted), checked with them that `deposit {shares := 0, assets := 1} 1` never returns Ok: after `unfold state.Vault.deposit; step*`, the branch `val > 0` is false since val = 1*0/1 = 0, leaving the goal of the theorem at the Err result as `False`, which does not hold.

##### Unprovable

None.
<a id="property-5"></a>

#### P5: Redeem pays the pro rata assets

> If redeem(shares) succeeds on a solvent vault with shares_before > 0, it returns floor(shares * assets_before / shares_before) assets (the pro rata part rounded down, as the README specifies), the vault's assets decrease by exactly the returned amount, and the vault's shares decrease by exactly shares.

| Kind | Formalization | Status |
|------|---------------|--------|
| Rule over `state::Vault::redeem` | `Spec/RedeemPaysProRata.lean` | **Proven** |


##### Theorems

<details>
<summary>List of Theorems</summary>

The theorems in `Spec/RedeemPaysProRata.lean` state this property.

| Theorem | Status |
|---------|--------|
| `Spec.RedeemPaysProRata.redeem_pays_pro_rata` | Proven |

</details>

##### Unprovable

None.

<a id="induction"></a>

## Induction

An invariant is proven by induction over the functions that create or change its struct. A base case is a function that creates a value of the struct: its theorem shows that the value satisfies the invariant. An induction step is an operation that changes a value that it takes as `&mut`: its theorem shows that the operation preserves the invariant for that value. Lusterna tries to find these functions in the Rust source. A function that changes the struct and is not listed under Base cases or Induction steps is not covered by the invariant.


### `state::Vault`

#### Base cases


- `toyvault.state.Vault.new`

#### Induction steps


- `toyvault.state.Vault.deposit`

- `toyvault.state.Vault.redeem`

- `toyvault.state.Vault.add_rewards`

- `toyvault.state.Vault.slash`


#### Helpers

A helper changes the struct and is only called inside other functions that change the struct. The invariants only have to hold between operations, so a helper has no induction step itself: the induction steps of its callers cover its change.


| Name | Callers |
|------|---------|
| `toyvault.state.Vault.remove_assets` | `toyvault.state.Vault.redeem`,`toyvault.state.Vault.slash` |


<a id="stage-details"></a>

## Stage details

<a id="details-pre-translate"></a>

### Pre-translate

Pre-translate runs only if the crate does not build on the host. An agent then changes the crate so that it builds, without changing what it computes on its target, and a separate agent checks the changes.

The crate builds on the host, so the stage made no changes.

<a id="details-translate"></a>

### Translate

Charon and Aeneas translate the code that the entrypoints reach to Lean. Where they fail on the Rust code, an agent replaces the code with an equivalent version, and a separate agent checks the replacement.

#### Changes to the extraction

The changes to the options that `lusterna/extract-args.sh` passes to Charon and Aeneas.

- Added `--target-dir target/lusterna-charon` to EXTRA_CARGO_ARGS. Reason: Known Solana problem: the Charon build output conflicts with `cargo build` without a separate target dir.
- Added `--include anchor_lang::error::ERROR_CODE_OFFSET` to EXTRA_CHARON_ARGS. Reason: Axiom in FunsExternal_Template.lean that matches no opaque pattern; Charon/Aeneas translate it into Funs.lean.
- Added `--include anchor_lang::error::{core::convert::From<anchor_lang::error::Error, anchor_lang::error::AnchorError>}::from` to EXTRA_CHARON_ARGS. Reason: Axiom in FunsExternal_Template.lean that matches no opaque pattern; Charon/Aeneas translate it into Funs.lean.

#### Axioms

These items stay axioms because they match an opaque pattern. Lean has no definition for them, so the proofs hold for any implementation of them.

| Lean name | Opaque pattern |
|-----------|----------------|
| `Str.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |
| `alloc.string.ToString.Blanket.to_string` | `{impl alloc::string::ToString for _}` |
| `error.VaultError.Insts.CoreFmtDisplay.fmt` | `{impl core::fmt::Display for _}` |

#### Unused opaque patterns

These opaque patterns match no item, so they have no effect: `solana_pubkey::_::create_program_address`, `solana_pubkey::_::find_program_address`, `solana_pubkey::_::try_find_program_address`, `solana_address::syscalls::_::create_program_address`, `solana_address::syscalls::_::find_program_address`, `solana_address::syscalls::_::try_find_program_address`, `spl_associated_token_account::get_associated_token_address`, `spl_associated_token_account::get_associated_token_address_with_program_id`, `spl_associated_token_account_interface::address::get_associated_token_address`, `spl_associated_token_account_interface::address::get_associated_token_address_with_program_id`, `fixed`, `uint`

#### Notes

- No entrypoint reaches `AccountLoader::load_mut` or `load` (or a crate method wrapping them): all five entrypoints are inherent methods of `state::Vault` operating on `&mut self` / values. So no entrypoint writes through a loader, and no function writes through one loader and reads through another.
- Axioms deleted because LusternaLib defines them: `solana_program.pubkey.Pubkey` (LusternaLib.SolanaProgram.Pubkey) and `U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from` (LusternaLib.Core.Num, `try_from_impl U64 U128`). TypesExternal.lean and FunsExternal.lean import `LusternaLib` and `Extraction.Lusterna`.
- An `--include` for `core::convert::num::{core::convert::TryFrom<u64, u128>}::try_from` made Aeneas crash (constructing the opaque `TryFromIntError`), so it was removed; the LusternaLib definition is used instead.
- No Rust code changed, so there are no equivalence tests; `cargo test lusterna::` runs 0 tests and passes (the crate does not use `feature = "lusterna"`).


<a id="details-formalize"></a>

### Formalize

Formalize states each property as Lean theorems without proofs. A separate agent checks that the theorems state what the property says.

The theorems that this run of the stage added, changed and removed:

- New theorems: `Spec.VaultIsSolvent.new_solvent`, `Spec.VaultIsSolvent.deposit_keeps_solvent`, `Spec.VaultIsSolvent.redeem_keeps_solvent`, `Spec.VaultIsSolvent.add_rewards_keeps_solvent`, `Spec.VaultIsSolvent.slash_keeps_solvent`, `Spec.NoDilution.deposit_no_dilution`, `Spec.NoDilution.redeem_no_dilution`, `Spec.SharesCanAlwaysBeRedeemed.redeem_succeeds`, `Spec.DepositIntoVaultWithoutShares.deposit_without_shares_issues_shares`, `Spec.RedeemPaysProRata.redeem_pays_pro_rata`
- Updated theorems: none
- Removed theorems: none
