module
import LusternaLib
import LusternaLib.AnchorLang.V030
meta import Aeneas.Extract.Extract

/-!
# Tests of `LusternaLib.AnchorLang.V030`

Regression tests for the Lean models of `anchor-lang` 0.30. They are not in
`LusternaLibTest.lean`, because that file imports
`LusternaLib.AnchorLang.V029`, which defines the same names. Each `example`
passes iff the file type-checks.
-/

open Aeneas Aeneas.Std

/-- The conversion of `InvalidNumericConversion` and of a `TryFromIntError`
give the error with the code 4102. -/
example (e : core.num.error.TryFromIntError) :
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .InvalidNumericConversion
      = .ok (.ofCode 4102#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromTryFromIntError.from e
      = .ok (.ofCode 4102#u32) := by
  have h : IScalar.hcast .U32 4102#isize = 4102#u32 := by scalar_tac
  simp [read_discriminant, anchor_lang.error.ErrorCode.read_discriminant, h]

/-- The codes that the `load` methods of `AccountLoader` return are those of
`AccountDiscriminatorAlreadySet`, `AccountDiscriminatorMismatch` and
`AccountNotMutable`. -/
example :
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorAlreadySet
      = .ok (.ofCode 3000#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorMismatch
      = .ok (.ofCode 3002#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountNotMutable
      = .ok (.ofCode 3006#u32) := by
  have h0 : IScalar.hcast .U32 3000#isize = 3000#u32 := by scalar_tac
  have h2 : IScalar.hcast .U32 3002#isize = 3002#u32 := by scalar_tac
  have h6 : IScalar.hcast .U32 3006#isize = 3006#u32 := by scalar_tac
  simp [read_discriminant, anchor_lang.error.ErrorCode.read_discriminant, h0, h2, h6]

/-- The default `sub_lamports` returns `ArithmeticOverflow` when the amount
is more than the lamports, and the account otherwise. -/
example {Self : Type} (inst : anchor_lang.Lamports Self) (s : Self) (lamports amount : U64)
    (h : inst.get_lamports s = .ok lamports) :
    anchor_lang.Lamports.sub_lamports.default inst s amount
      ⦃ r => if amount.val ≤ lamports.val then r = .Ok s
        else ∃ pe, r = .Err (.ProgramError pe) ∧ pe.program_error = .ArithmeticOverflow ⦄ := by
  by_cases hc : amount.val ≤ lamports.val <;>
    simp [anchor_lang.Lamports.sub_lamports.default, anchor_lang.Lamports.subLamportsDefault, h, hc]

/-- The default `add_lamports` returns `ArithmeticOverflow` when the sum is
more than `U64.max`, and the account otherwise. -/
example {Self : Type} (inst : anchor_lang.Lamports Self) (s : Self) (lamports amount : U64)
    (h : inst.get_lamports s = .ok lamports) :
    anchor_lang.Lamports.add_lamports.default inst s amount
      ⦃ r => if lamports.val + amount.val ≤ U64.max then r = .Ok s
        else ∃ pe, r = .Err (.ProgramError pe) ∧ pe.program_error = .ArithmeticOverflow ⦄ := by
  by_cases hc : lamports.val + amount.val ≤ U64.max <;>
    simp [anchor_lang.Lamports.add_lamports.default, anchor_lang.Lamports.addLamportsDefault, h, hc]
