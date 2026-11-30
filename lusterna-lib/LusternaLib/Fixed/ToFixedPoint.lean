module
public import LusternaLib.Fixed.Model
public import LusternaLib.Fixed.FixedPoint

/-!
# `U68F60` as `FixedPoint 60`

`toFixedPoint` maps a `U68F60` to the `FixedPoint 60` with the same
bits. When an operation succeeds and its exact result fits in 128 bits, its
result maps to the result of the `FixedPoint` operation with the same
rounding: addition and subtraction are exact, multiplication and division
round down.
-/

@[expose] public section

open Aeneas Aeneas.Std Result

namespace LusternaLib.Fixed

open FixedPoint

/-- The `FixedPoint 60` with the bits of `a`. -/
def toFixedPoint (a : U68F60) : FixedPoint 60 := ⟨val a⟩

theorem toFixedPoint_add {c : OverflowSettings} {a b r : U68F60} (h : add c a b = ok r)
    (hfit : val a + val b < 2 ^ 128) : toFixedPoint r = toFixedPoint a + toFixedPoint b := by
  obtain rfl := eq_wrap_of_wrapOrFail h
  ext
  simp [toFixedPoint, val_wrap_of_lt hfit]

theorem toFixedPoint_sub {c : OverflowSettings} {a b r : U68F60} (h : sub c a b = ok r)
    (hle : val b ≤ val a) : toFixedPoint r = toFixedPoint a - toFixedPoint b := by
  unfold sub at h
  simp only [hle, ite_true, Result.ok.injEq] at h
  subst h
  ext
  simp only [toFixedPoint, bits_sub]
  rw [val_wrap_of_lt (by have := val_lt a; omega)]
  push_cast [hle]
  rfl

theorem toFixedPoint_mul {c : OverflowSettings} {a b r : U68F60} (h : mul c a b = ok r)
    (hfit : val a * val b / scale < 2 ^ 128) :
    toFixedPoint r = toFixedPoint a *↓ toFixedPoint b := by
  obtain rfl := eq_wrap_of_wrapOrFail h
  ext
  simp only [toFixedPoint, val_wrap_of_lt hfit, bits_mulFloor]
  rw [Int.fdiv_eq_ediv_of_nonneg _ (by positivity)]
  norm_cast

theorem toFixedPoint_div {c : OverflowSettings} {a b r : U68F60} (h : div c a b = ok r)
    (hfit : val a * scale / val b < 2 ^ 128) :
    toFixedPoint r = toFixedPoint a /↓ toFixedPoint b := by
  unfold div at h
  split at h
  · simp at h
  · obtain rfl := eq_wrap_of_wrapOrFail h
    ext
    simp only [toFixedPoint, val_wrap_of_lt hfit, bits_divFloor]
    rw [Int.fdiv_eq_ediv_of_nonneg _ (by positivity)]
    norm_cast

end LusternaLib.Fixed
