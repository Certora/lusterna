module
public import Aeneas
public import LusternaLib
public import Extraction.Types

/-!
# Functions over the `include` types of the `solana-program` stub

Aeneas generates the types that `include` in `lusterna-stubs/stubs.toml` lists
into `Extraction/Types.lean`, inside the namespace of the crate, so
`LusternaLib` cannot define the functions over them.

`AccountInfo` holds its lamports and data in an `Rc<RefCell<_>>`. The model
does not track borrows, so the `try_borrow_*` methods never fail. The methods
take `&self`, so Aeneas gives them no back function, and no write reaches the
`AccountInfo`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP
open {crate}

namespace solana_program.account_info.AccountInfo

/-- `AccountInfo::lamports`. -/
def impl.lamports (a : solana_program.account_info.AccountInfo) : Result U64 :=
  .ok a.lamports.val.val

/-- `AccountInfo::data_len`. -/
def data_len (a : solana_program.account_info.AccountInfo) : Result Usize :=
  .ok (alloc.vec.Vec.len a.data.val.val)

/-- `AccountInfo::data_is_empty`. -/
def data_is_empty (a : solana_program.account_info.AccountInfo) : Result Bool :=
  alloc.vec.Vec.is_empty a.data.val.val

/-- `AccountInfo::try_borrow_lamports`. -/
def try_borrow_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Lamports)
      solana_program.program_error.ProgramError) :=
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_mut_lamports`. -/
def try_borrow_mut_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Lamports)
      solana_program.program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_data`. -/
def try_borrow_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Data)
      solana_program.program_error.ProgramError) :=
  .ok (.Ok ⟨a.data.val.val⟩)

/-- `AccountInfo::try_borrow_mut_data`. -/
def try_borrow_mut_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Data)
      solana_program.program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.data.val.val⟩)

/-- `AccountInfo::assign`. -/
def assign (_a : solana_program.account_info.AccountInfo)
    (_new_owner : solana_program.pubkey.Pubkey) : Result Unit :=
  .ok ()

/-- `AccountInfo::realloc`. It never fails. -/
def realloc (_a : solana_program.account_info.AccountInfo) (_new_len : Usize)
    (_zero_init : Bool) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  .ok (.Ok ())

@[step] theorem impl.lamports_spec (a : solana_program.account_info.AccountInfo) :
    impl.lamports a ⦃ v => v = a.lamports.val.val ⦄ := by
  simp [impl.lamports]

@[step] theorem data_len_spec (a : solana_program.account_info.AccountInfo) :
    data_len a ⦃ n => n.val = a.data.val.val.length ⦄ := by
  simp [data_len]

@[step] theorem data_is_empty_spec (a : solana_program.account_info.AccountInfo) :
    data_is_empty a ⦃ b => b = (a.data.val.val.length = 0) ⦄ := by
  simp [data_is_empty, alloc.vec.Vec.is_empty]

@[step] theorem try_borrow_lamports_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_lamports a ⦃ r => r = .Ok ⟨a.lamports.val.val⟩ ⦄ := by
  simp [try_borrow_lamports]

@[step] theorem try_borrow_mut_lamports_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_lamports a ⦃ r => r = .Ok ⟨a.lamports.val.val⟩ ⦄ := by
  simp [try_borrow_mut_lamports]

@[step] theorem try_borrow_data_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_data a ⦃ r => r = .Ok ⟨a.data.val.val⟩ ⦄ := by
  simp [try_borrow_data]

@[step] theorem try_borrow_mut_data_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_data a ⦃ r => r = .Ok ⟨a.data.val.val⟩ ⦄ := by
  simp [try_borrow_mut_data]

@[step] theorem assign_spec (a : solana_program.account_info.AccountInfo)
    (new_owner : solana_program.pubkey.Pubkey) :
    assign a new_owner ⦃ _ => True ⦄ := by
  simp [assign]

@[step] theorem realloc_spec (a : solana_program.account_info.AccountInfo) (new_len : Usize)
    (zero_init : Bool) :
    realloc a new_len zero_init ⦃ r => r = .Ok () ⦄ := by
  simp [realloc]

end solana_program.account_info.AccountInfo

namespace solana_program.pubkey.Pubkey

/-- `Pubkey::create_program_address`. -/
def create_program_address (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    Result (core.result.Result solana_program.pubkey.Pubkey
      solana_program.pubkey.PubkeyError) :=
  match LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
  | .ok key => .ok (.Ok key)
  | .error .maxSeedLengthExceeded => .ok (.Err .MaxSeedLengthExceeded)
  | .error .invalidSeeds => .ok (.Err .InvalidSeeds)

@[step] theorem create_program_address_spec (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    create_program_address seeds program_id
    ⦃ r => match LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
      | .ok key => r = .Ok key
      | .error .maxSeedLengthExceeded => r = .Err .MaxSeedLengthExceeded
      | .error .invalidSeeds => r = .Err .InvalidSeeds ⦄ := by
  cases h : LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
  | ok key => simp [create_program_address, h]
  | error e => cases e <;> simp [create_program_address, h]

end solana_program.pubkey.Pubkey
