import Mathlib.Tactic.Linarith

/-!
# Arithmetic lemmas for "No dilution" (property 2)

Two inequalities on natural numbers that reduce the conclusions of
`Spec.NoDilution.deposit_no_dilution` and `Spec.NoDilution.redeem_no_dilution`
to the rounding of the share conversions.
-/

namespace Spec.NoDilutionAux

/-- A deposit of `x` assets that issues `y` shares with `a * y ≤ x * s` does
not decrease the assets per share. -/
theorem deposit_ratio (a s x y : Nat) (h : a * y ≤ x * s) :
    a * (s + y) ≤ (a + x) * s := by
  nlinarith

/-- A redeem of `n` shares that pays `p` assets with `p * s ≤ n * a` does not
decrease the assets per share. -/
theorem redeem_ratio (a s n p a' s' : Nat) (hs : s' + n = s) (ha : a' + p = a)
    (h : p * s ≤ n * a) : a * s' ≤ a' * s := by
  subst hs ha
  nlinarith

end Spec.NoDilutionAux
