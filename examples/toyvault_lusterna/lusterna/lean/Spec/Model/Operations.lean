import Extraction.Funs
import LusternaSpec

/-!
# Models of `src/operations.rs`

Pure models of the methods of `Vault` in `src/operations.rs` whose values the
statements in `Spec/` need, with their bridges, and the loop lemmas that the
bridge of `is_blocked` uses. Used by
`Spec/BlockedCannotDeposit.lean`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec

namespace toyvault.state.Vault

/-- `Vault::is_blocked`: whether `address` is among the first
`num_blocked as usize` entries of the blocklist. -/
def isBlocked (v : state.Vault) (address : solana_program.pubkey.Pubkey) : Bool :=
  (v.blocked.val.take (UScalar.cast .Usize v.num_blocked).val).any (fun p => decide (p.key = address.key))

end toyvault.state.Vault

namespace toyvault.Model

/-! ### The loop of `is_blocked_lusterna` -/

def LoopInv (a : Array solana_program.pubkey.Pubkey 8#usize)
    (address : solana_program.pubkey.Pubkey) (n : Usize) (x : Usize × Usize) : Prop :=
  x.2.val ≤ min n.val 8 ∧ x.1.val ≤ x.2.val ∧
  (0 < x.1.val ↔ (a.val.take x.2.val).any (fun p => decide (p.key = address.key)) = true)

theorem small_add_lt (x : Usize) (h : x.val < 9) : x.val + (1#usize).val < UScalar.size .Usize := by
  rw [UScalar.size_def]
  have h1 : (1#usize).val = 1 := by simp
  simp only [UScalarTy.numBits, h1]
  rcases System.Platform.numBits_eq with h' | h' <;> rw [h'] <;> omega

theorem loop_spec (a : Array solana_program.pubkey.Pubkey 8#usize)
    (address : solana_program.pubkey.Pubkey) (n count i : Usize)
    (h : LoopInv a address n (count, i)) :
    operations.lusterna.is_blocked_lusterna_loop a address n count i ⦃ c =>
      (0 < c.val ↔ (a.val.take n.val).any (fun p => decide (p.key = address.key)) = true) ⦄ := by
  unfold operations.lusterna.is_blocked_lusterna_loop
  apply loop.spec_decr_nat (fun x => 8 - x.2.val) (LoopInv a address n)
  · rintro ⟨count, i⟩ ⟨h1, h2, h3⟩
    simp only
    unfold operations.lusterna.is_blocked_lusterna_loop.body
    simp only [global_simps]
    split
    · split
      · step as ⟨p, hp⟩
        step as ⟨b, hb⟩
        simp only at h1 h2 h3
        have hlen : a.val.length = 8 := by simp
        have hi8 : i.val < 8 := by scalar_tac
        have hin : i.val < n.val := by scalar_tac
        have htake : a.val.take (i.val + 1) = a.val.take i.val ++ [a.val[i.val]] :=
          List.take_succ_eq_append_getElem (by omega)
        split
        · step as ⟨i1, hi1⟩
          simp only [LoopInv]
          have hc : count.val + 1 ≤ Usize.max := by scalar_tac
          have hi1v : (count.wrapping_add 1#usize).val = count.val + 1 := by simp only [Usize.wrapping_add_val_eq]; exact Nat.mod_eq_of_lt (small_add_lt _ (by scalar_tac))
          have hi2v : i1.val = i.val + 1 := by subst hi1; simp only [Usize.wrapping_add_val_eq]; exact Nat.mod_eq_of_lt (small_add_lt _ (by scalar_tac))
          rw [hi1v, hi2v, htake]
          have : p = address := hb.mp (by assumption)
          subst hp
          simp only [List.any_append, List.any_cons, List.any_nil, this, decide_true, Bool.or_true, Bool.true_or]
          refine ⟨⟨by omega, by omega, by simp⟩, by omega⟩
        · step as ⟨i2, hi2⟩
          simp only [LoopInv]
          have hi2v : i2.val = i.val + 1 := by subst hi2; simp only [Usize.wrapping_add_val_eq]; exact Nat.mod_eq_of_lt (small_add_lt _ (by scalar_tac))
          rw [hi2v, htake]
          have : p ≠ address := fun h => by simp_all
          have hk : ¬ p.key = address.key := by
            intro hk; apply this; cases p; cases address; simp_all
          subst hp
          simp only [List.any_append, List.any_cons, List.any_nil, hk, decide_false, Bool.or_false]
          refine ⟨⟨by omega, by omega, h3⟩, by omega⟩
      · simp only [WP.spec_ok]
        simp only at h1 h2 h3
        have hlen : a.val.length = 8 := by simp
        have hi : i.val = 8 := by scalar_tac
        have : a.val.take n.val = a.val.take i.val := by
          rw [List.take_of_length_le (by omega), List.take_of_length_le (by omega)]
        rw [this]; exact h3
    · simp only [WP.spec_ok]
      simp only at h1 h2 h3
      have hi : i.val = n.val := by scalar_tac
      rw [← hi]; exact h3
  · exact h

theorem is_blocked_lusterna.spec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.lusterna.is_blocked_lusterna v address ⦃ r => r = v.isBlocked address ⦄ := by
  unfold operations.lusterna.is_blocked_lusterna
  step as ⟨n, hn⟩
  step with loop_spec as ⟨c, hc⟩
  · simp [LoopInv]
  · simp only [state.Vault.isBlocked]
    rw [← hn]
    rw [Bool.eq_iff_iff, ← hc]
    simp

end toyvault.Model

namespace toyvault

@[step]
theorem operations.Vault.is_blocked.spec
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.is_blocked v address ⦃ r => r = v.isBlocked address ⦄fail := by
  unfold operations.Vault.is_blocked
  exact fspec_of_spec (fun _ => Model.is_blocked_lusterna.spec v address)

end toyvault
