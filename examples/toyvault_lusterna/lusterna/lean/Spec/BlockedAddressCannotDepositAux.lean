import Spec.Lemmas.Vault

/-!
# Lemmas for "Blocked address cannot deposit"

What a successful `block` writes to the blocklist, and that `deposit` returns an
error for an address in the blocklist. `Spec/BlockedAddressCannotDeposit.lean`
uses them.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.BlockedAddressCannotDepositAux

/-- A successful `block` writes `address` at index `num_blocked` and increments
`num_blocked`, which was below `MAX_BLOCKED`. -/
theorem block_ok_fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.block v address ⦃ p =>
      ∀ u, p.1 = .Ok u →
        ∃ k, k < (UScalar.cast .Usize p.2.num_blocked).val ∧ k < 8 ∧
          p.2.blocked.val[k]? = some address ⦄fail := by
  unfold operations.Vault.block
  step*
  · have hidx := ‹index < state.MAX_BLOCKED›
    unfold state.MAX_BLOCKED at hidx
    scalar_tac
  · have hidx := ‹index < state.MAX_BLOCKED›
    unfold state.MAX_BLOCKED at hidx
    have hidx' : index.val < 8 := by scalar_tac
    simp only [fspec_ok]
    intro _ _
    refine ⟨index.val, ?_, hidx', ?_⟩
    · rw [i_post, index_post] at *
      simp only [UScalar.cast_val_eq, U64.wrapping_add_val_eq] at *
      have hn : v.num_blocked.val < 2 ^ 64 := by scalar_tac
      have h1 : (1#u64 : U64).val = 1 := rfl
      have hs : UScalar.size UScalarTy.U64 = 2 ^ 64 := by simp [UScalarTy.numBits, U64.size, U64.numBits]
      rw [h1, hs]
      simp only [UScalarTy.numBits] at hidx' ⊢
      rcases System.Platform.numBits_eq with h | h <;> simp only [h] at hidx' ⊢ <;> omega
    · rw [a_post]
      have hl : index.val < v.blocked.val.length := by scalar_tac
      simp [List.getElem?_set_self hl]

/-- `deposit` returns an error for an address among the first `num_blocked`
entries of the blocklist. -/
theorem deposit_blocked_fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey)
    (assets : U64)
    (h : ∃ k, k < (UScalar.cast .Usize v.num_blocked).val ∧ k < 8 ∧
      v.blocked.val[k]? = some address) :
    operations.Vault.deposit v address assets ⦃ p => ∃ e, p.1 = .Err e ⦄fail := by
  unfold operations.Vault.deposit
  step as ⟨b, hb⟩
  split
  · step*
  · rename_i hb'
    exact absurd (hb.mpr h) hb'

end Spec.BlockedAddressCannotDepositAux
