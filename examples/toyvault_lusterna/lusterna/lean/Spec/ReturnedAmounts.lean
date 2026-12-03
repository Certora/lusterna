import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Operations

/-!
# Returned amounts match the vault totals (property 4)

The amount that `deposit` and `redeem` return is exactly the change of the
vault's `shares` (for `deposit`) or `assets` (for `redeem`), the other total
changes by the argument, and the other fields stay unchanged.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.Lemmas

namespace Spec.ReturnedAmounts

@[lusterna 4 "Returned amounts match the vault totals"]
theorem deposit_returned_amount
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok minted =>
        v'.assets.val = v.assets.val + assets.val ∧
        v'.shares.val = v.shares.val + minted.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked
      | .Err _ => True ⦄fail := by
  apply fspec_mono (deposit.fspec v address assets)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok m =>
    obtain ⟨-, -, -, -, hs, ha, h1, h2, h3⟩ := h
    exact ⟨ha, hs, h1, h2, h3⟩
  | Err _ => trivial

@[lusterna 4 "Returned amounts match the vault totals"]
theorem redeem_returned_amount
    -- Inputs
    (v : state.Vault) (shares : U64) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok paid =>
        v'.shares.val + shares.val = v.shares.val ∧
        v'.assets.val + paid.val = v.assets.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked
      | .Err _ => True ⦄fail := by
  apply fspec_mono (redeem.fspec v shares)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok p =>
    obtain ⟨-, hs, ha, -, h1, h2, h3⟩ := h
    exact ⟨hs, ha, h1, h2, h3⟩
  | Err _ => trivial

end Spec.ReturnedAmounts
