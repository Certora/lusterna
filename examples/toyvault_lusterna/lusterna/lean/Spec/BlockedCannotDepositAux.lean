import Extraction.Funs
import LusternaSpec
import Spec.Model.Operations

/-!
# Lemmas for `Spec/BlockedCannotDeposit.lean`

After `block(address)` writes `address` at index `num_blocked` and increments
`num_blocked`, `isBlocked` holds for `address` and for every address that was
blocked before. Used by `Spec.BlockedCannotDeposit.block_then_deposit_fails`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.BlockedCannotDepositAux

theorem isBlocked_after_block (v : state.Vault) (address x : solana_program.pubkey.Pubkey)
    (a : Array solana_program.pubkey.Pubkey 8#usize) (i : U64)
    (hk : (UScalar.cast .Usize v.num_blocked).val < 8)
    (hi : (UScalar.cast .Usize i).val = (UScalar.cast .Usize v.num_blocked).val + 1)
    (ha : a.val = v.blocked.val.set (UScalar.cast .Usize v.num_blocked).val address)
    (hx : x = address ∨ v.isBlocked x = true) :
    ({ v with blocked := a, num_blocked := i } : state.Vault).isBlocked x = true := by
  simp only [state.Vault.isBlocked] at *
  rw [hi, ha]
  generalize (UScalar.cast .Usize v.num_blocked).val = k at *
  have hlen : v.blocked.val.length = 8 := by simp
  have hk' : k < (v.blocked.val.set k address).length := by simp [hlen, hk]
  rw [List.take_succ_eq_append_getElem hk', List.getElem_set_self, List.take_set_of_le (le_refl _)]
  simp only [List.any_append, List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true,
    decide_eq_true_eq]
  rcases hx with rfl | hx
  · right; rfl
  · left; exact hx

end Spec.BlockedCannotDepositAux
