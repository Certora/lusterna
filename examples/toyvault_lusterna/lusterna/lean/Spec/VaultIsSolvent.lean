import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
# Vault is solvent (property 1)

The invariant that a vault never has more shares than assets, stated as a
base case for `Vault::new` and an induction step for each mutating operation
of `Vault`: `deposit`, `redeem`, `add_rewards` and `slash`. The helper
`Vault::remove_assets` is covered by `redeem` and `slash`, which call it.

The predicate `Solvent` is also used by the files of properties 2 to 5.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.VaultIsSolvent

/-- A vault is solvent if it has no more shares than assets. -/
def Solvent (v : state.Vault) : Prop :=
  v.shares.val ≤ v.assets.val

@[lusterna 1 "Vault is solvent"]
theorem new_solvent
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    state.Vault.new admin ⦃ v => Solvent v ⦄fail := by
  simp [state.Vault.new, Solvent]

@[lusterna 1 "Vault is solvent"]
theorem deposit_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    state.Vault.deposit v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  unfold state.Vault.deposit
  step*
  all_goals simp_all [Solvent]
  cases r <;> cases o <;> cases o1 <;> simp_all
  rcases r_post with ⟨_, rfl⟩ | ⟨_, _, hy⟩
  · scalar_tac
  · have := Spec.Lemmas.Vault.mul_div_le_self assets.val v.shares.val v.assets.val h_inv
    scalar_tac

@[lusterna 1 "Vault is solvent"]
theorem redeem_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (shares : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    state.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  unfold state.Vault.redeem
  step*
  all_goals simp_all [Solvent]
  cases r2 <;> simp_all
  obtain ⟨h1, _, h3⟩ := r2_post
  rw [← h1]; exact h3

@[lusterna 1 "Vault is solvent"]
theorem add_rewards_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    state.Vault.add_rewards v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  unfold state.Vault.add_rewards
  step*
  all_goals simp_all [Solvent]
  cases o <;> simp_all
  scalar_tac

@[lusterna 1 "Vault is solvent"]
theorem slash_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    state.Vault.slash v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  unfold state.Vault.slash
  step*
  all_goals simp_all [Solvent]
  split <;> simp_all
  obtain ⟨h1, _, h3⟩ := res_post
  rw [← h1]; exact h3

end Spec.VaultIsSolvent
