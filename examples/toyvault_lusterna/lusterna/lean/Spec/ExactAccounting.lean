import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
Property 4, "Exact share and asset accounting": a successful `deposit` or
`redeem` changes `shares` and `assets` by exactly the amounts moved, and
leaves `admin`, `blocked` and `num_blocked` unchanged. Used by the prove
stage.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.ExactAccounting

@[lusterna 4 "Exact share and asset accounting"]
theorem deposit_exact_accounting
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok minted =>
        v'.shares.val = v.shares.val + minted.val ∧
        v'.assets.val = v.assets.val + assets.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧
        v'.num_blocked = v.num_blocked
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.deposit.fspec v address assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok m =>
    simp at h ⊢
    exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1⟩

@[lusterna 4 "Exact share and asset accounting"]
theorem redeem_exact_accounting
    -- Inputs
    (v : state.Vault) (shares : U64) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok paid =>
        v'.shares.val + shares.val = v.shares.val ∧
        v'.assets.val + paid.val = v.assets.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧
        v'.num_blocked = v.num_blocked
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.redeem.fspec v shares) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok p =>
    simp at h ⊢
    exact ⟨h.1, h.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1⟩

end Spec.ExactAccounting
