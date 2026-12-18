module
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `anchor_lang::error`

The error types of the `anchor-lang` stub of `lusterna-stubs` that hold no
`ProgramError`, with the names, the fields and the constructors Aeneas gives
them.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::error::ERROR_CODE_OFFSET`. -/
@[simp, step_simps]
def anchor_lang.error.ERROR_CODE_OFFSET : Result Std.U32 := .ok 6000#u32

/-- `anchor_lang::error::ComparedValues`. -/
@[discriminant isize]
inductive anchor_lang.error.ComparedValues where
| Values : Array Str 2#usize → anchor_lang.error.ComparedValues
| Pubkeys :
  Array solana_program.pubkey.Pubkey 2#usize →
  anchor_lang.error.ComparedValues

/-- `anchor_lang::error::Source`. -/
structure anchor_lang.error.Source where
  filename : Str
  line : Std.U32

/-- `anchor_lang::error::ErrorOrigin`. -/
@[discriminant isize]
inductive anchor_lang.error.ErrorOrigin where
| Source : anchor_lang.error.Source → anchor_lang.error.ErrorOrigin
| AccountName : Str → anchor_lang.error.ErrorOrigin

/-- `anchor_lang::error::AnchorError`. -/
structure anchor_lang.error.AnchorError where
  error_name : Str
  error_code_number : Std.U32
  error_msg : Str
  error_origin : Option anchor_lang.error.ErrorOrigin
  compared_values : Option anchor_lang.error.ComparedValues
