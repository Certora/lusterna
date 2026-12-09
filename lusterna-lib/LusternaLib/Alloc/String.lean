module
public import Aeneas

/-!
# `alloc::string::String`

The `PartialEq` impl of `String`, with the name Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `<String as PartialEq>::eq`. -/
def alloc.string.String.Insts.CoreCmpPartialEqString.eq (a b : String) : Result Bool :=
  .ok (decide (a = b))

@[step] theorem alloc.string.String.Insts.CoreCmpPartialEqString.eq_spec (a b : String) :
    alloc.string.String.Insts.CoreCmpPartialEqString.eq a b ⦃ r => r = true ↔ a = b ⦄ := by
  simp [alloc.string.String.Insts.CoreCmpPartialEqString.eq]
