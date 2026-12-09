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
open stub_solana_program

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

namespace solana_program.program

/-- The result of the CPI of `invoke`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke.result : solana_program.instruction.Instruction →
    Slice solana_program.account_info.AccountInfo →
    core.result.Result Unit solana_program.program_error.ProgramError :=
  fun _ _ => .Ok ()

/-- `solana_program::program::invoke`. -/
def invoke (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  .ok (invoke.result instruction account_infos)

/-- The result of the CPI of `invoke_signed`. The value is hidden, so a proof
cannot know whether the CPI succeeds, except that calls with the same
arguments return the same result. -/
opaque invoke_signed.result : solana_program.instruction.Instruction →
    Slice solana_program.account_info.AccountInfo → Slice (Slice (Slice U8)) →
    core.result.Result Unit solana_program.program_error.ProgramError :=
  fun _ _ _ => .Ok ()

/-- `solana_program::program::invoke_signed`. -/
def invoke_signed (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  .ok (invoke_signed.result instruction account_infos signers_seeds)

@[step] theorem invoke_spec (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo) :
    invoke instruction account_infos ⦃ r => r = invoke.result instruction account_infos ⦄ := by
  simp [invoke]

@[step] theorem invoke_signed_spec (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    invoke_signed instruction account_infos signers_seeds
    ⦃ r => r = invoke_signed.result instruction account_infos signers_seeds ⦄ := by
  simp [invoke_signed]

end solana_program.program

namespace solana_program.clock.Clock

/-- The `Clock` that `<Clock as Sysvar>::get` returns. The value is hidden, so
a proof knows nothing about the slot or the time, except that every call
returns the same `Clock`. -/
opaque Insts.Solana_programSysvarSysvar.get.clock : solana_program.clock.Clock :=
  ⟨0#u64, 0#i64, 0#u64, 0#u64, 0#i64⟩

/-- `<Clock as Sysvar>::get`. -/
def Insts.Solana_programSysvarSysvar.get :
    Result (core.result.Result solana_program.clock.Clock
      solana_program.program_error.ProgramError) :=
  .ok (.Ok Insts.Solana_programSysvarSysvar.get.clock)

@[step] theorem Insts.Solana_programSysvarSysvar.get_spec :
    Insts.Solana_programSysvarSysvar.get
    ⦃ r => r = .Ok Insts.Solana_programSysvarSysvar.get.clock ⦄ := by
  simp [Insts.Solana_programSysvarSysvar.get]

end solana_program.clock.Clock
