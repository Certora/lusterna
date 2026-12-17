module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `anchor_lang::error`

The error types of the `anchor-lang` stub of `lusterna-stubs`, with the names,
the fields and the constructors Aeneas gives them, and their `From` impls and
the `with_*` methods of `Error`.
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

/-- `anchor_lang::error::ProgramErrorWithOrigin`. -/
structure anchor_lang.error.ProgramErrorWithOrigin where
  program_error : solana_program.program_error.ProgramError
  error_origin : Option anchor_lang.error.ErrorOrigin
  compared_values : Option anchor_lang.error.ComparedValues

/-- `anchor_lang::error::AnchorError`. -/
structure anchor_lang.error.AnchorError where
  error_name : Str
  error_code_number : Std.U32
  error_msg : Str
  error_origin : Option anchor_lang.error.ErrorOrigin
  compared_values : Option anchor_lang.error.ComparedValues

/-- `anchor_lang::error::Error`. -/
@[discriminant isize]
inductive anchor_lang.error.Error where
| AnchorError : anchor_lang.error.AnchorError → anchor_lang.error.Error
| ProgramError :
  anchor_lang.error.ProgramErrorWithOrigin →
  anchor_lang.error.Error

/-- `<Error as From<AnchorError>>::from`. -/
@[simp, step_simps]
def anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from
    (ae : anchor_lang.error.AnchorError) : Result anchor_lang.error.Error :=
  .ok (.AnchorError ae)

/-- `<ProgramErrorWithOrigin as From<ProgramError>>::from`. -/
@[simp, step_simps]
def anchor_lang.error.ProgramErrorWithOrigin.Insts.CoreConvertFromProgramError.from
    (program_error : solana_program.program_error.ProgramError) :
    Result anchor_lang.error.ProgramErrorWithOrigin :=
  .ok { program_error, error_origin := none, compared_values := none }

/-- `<Error as From<ProgramError>>::from`. -/
@[simp, step_simps]
def anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from
    (e : solana_program.program_error.ProgramError) : Result anchor_lang.error.Error :=
  .ok (.ProgramError { program_error := e, error_origin := none, compared_values := none })

/-- `<Error as From<ProgramErrorWithOrigin>>::from`. -/
@[simp, step_simps]
def anchor_lang.error.Error.Insts.CoreConvertFromProgramErrorWithOrigin.from
    (pe : anchor_lang.error.ProgramErrorWithOrigin) : Result anchor_lang.error.Error :=
  .ok (.ProgramError pe)

/-- `<ProgramError as From<Error>>::from`. -/
@[simp, step_simps]
def solana_program.program_error.ProgramError.Insts.CoreConvertFromError.from
    (e : anchor_lang.error.Error) : Result solana_program.program_error.ProgramError :=
  match e with
  | .AnchorError error => .ok (.Custom error.error_code_number)
  | .ProgramError program_error => .ok program_error.program_error

/-- The name of the `ErrorCode` with the code `code`. The value is hidden. -/
opaque anchor_lang.error.Error.ofCode.name : Std.U32 → Str := fun _ => toStr ""

/-- The message of the `ErrorCode` with the code `code`. The value is hidden. -/
opaque anchor_lang.error.Error.ofCode.msg : Std.U32 → Str := fun _ => toStr ""

/-- The `AnchorError` of the `ErrorCode` with the code `code`. Not a Rust item:
the conversion of an `ErrorCode` and the `load` methods of `AccountLoader` are
defined from it. -/
@[simp]
def anchor_lang.error.Error.ofCode (code : Std.U32) : anchor_lang.error.Error :=
  .AnchorError {
    error_name := anchor_lang.error.Error.ofCode.name code,
    error_code_number := code,
    error_msg := anchor_lang.error.Error.ofCode.msg code,
    error_origin := none,
    compared_values := none }

/-- `self` with `error_origin` set to `origin`. Not a Rust item:
`with_account_name` and `with_source` are defined from it. -/
def anchor_lang.error.Error.withOrigin (self : anchor_lang.error.Error)
    (origin : anchor_lang.error.ErrorOrigin) : anchor_lang.error.Error :=
  match self with
  | .AnchorError ae => .AnchorError { ae with error_origin := some origin }
  | .ProgramError pe => .ProgramError { pe with error_origin := some origin }

/-- `self` with `compared_values` set to `values`. Not a Rust item:
`with_pubkeys` and `with_values` are defined from it. -/
def anchor_lang.error.Error.withCompared (self : anchor_lang.error.Error)
    (values : anchor_lang.error.ComparedValues) : anchor_lang.error.Error :=
  match self with
  | .AnchorError ae => .AnchorError { ae with compared_values := some values }
  | .ProgramError pe => .ProgramError { pe with compared_values := some values }

/-- The account name that `Error::with_account_name` stores for `account_name`.
The value is hidden. -/
opaque anchor_lang.error.Error.with_account_name.name {T0 : Type _} : T0 → Str :=
  fun _ => toStr ""

/-- `Error::with_account_name`. -/
@[simp, step_simps]
def anchor_lang.error.Error.with_account_name {T0 : Type _}
    (self : anchor_lang.error.Error) (account_name : T0) : Result anchor_lang.error.Error :=
  .ok (self.withOrigin
    (.AccountName (anchor_lang.error.Error.with_account_name.name account_name)))

/-- `Error::with_source`. -/
@[simp, step_simps]
def anchor_lang.error.Error.with_source (self : anchor_lang.error.Error)
    (source : anchor_lang.error.Source) : Result anchor_lang.error.Error :=
  .ok (self.withOrigin (.Source source))

/-- `Error::with_pubkeys`. -/
@[simp, step_simps]
def anchor_lang.error.Error.with_pubkeys (self : anchor_lang.error.Error)
    (pubkeys : solana_program.pubkey.Pubkey × solana_program.pubkey.Pubkey) :
    Result anchor_lang.error.Error :=
  .ok (self.withCompared (.Pubkeys (Array.make 2#usize [pubkeys.1, pubkeys.2])))

/-- The two strings that `Error::with_values` stores for `values`. The value is
hidden. -/
opaque anchor_lang.error.Error.with_values.strings {T0 : Type _} {T1 : Type _} :
    T0 × T1 → Array Str 2#usize :=
  fun _ => Array.make 2#usize [toStr "", toStr ""]

/-- `Error::with_values`. -/
@[simp, step_simps]
def anchor_lang.error.Error.with_values {T0 : Type _} {T1 : Type _}
    (self : anchor_lang.error.Error) (values : T0 × T1) : Result anchor_lang.error.Error :=
  .ok (self.withCompared (.Values (anchor_lang.error.Error.with_values.strings values)))
