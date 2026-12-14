module
public import LusternaLib.SolanaProgram.Instruction
public import LusternaLib.SolanaProgram.SystemProgram

/-!
# `solana_program::system_instruction`

The functions of `solana_program::system_instruction`, with the names Aeneas
gives them, and the accounts and the data of the instructions that they
build. An account is a triple of its key, `is_signer` and `is_writable`. The
data starts with the tag of the instruction as a little-endian `u32`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace LusternaLib.SolanaProgram.SystemInstruction

/-- The accounts of `system_instruction::create_account`. -/
def createAccountAccounts (from_pubkey to_pubkey : solana_program.pubkey.Pubkey) :
    List (solana_program.pubkey.Pubkey × Bool × Bool) :=
  [(from_pubkey, true, true), (to_pubkey, true, true)]

/-- The data of `system_instruction::create_account`: the tag 0, `lamports`
and `space` as little-endian `u64`, and the bytes of `owner`. -/
def createAccountData (lamports space : U64) (owner : solana_program.pubkey.Pubkey) :
    alloc.vec.Vec U8 :=
  ⟨(Array.from
    ([0#u8, 0#u8, 0#u8, 0#u8] ++ (core.num.U64.to_le_bytes lamports).val ++
      (core.num.U64.to_le_bytes space).val ++ owner.key.bytes.map (fun b => ⟨b.toBitVec⟩))
    (by simp [owner.key.length_eq]) : Array U8 52#usize).to_slice⟩

/-- The accounts of `system_instruction::assign`. -/
def assignAccounts (pubkey : solana_program.pubkey.Pubkey) :
    List (solana_program.pubkey.Pubkey × Bool × Bool) :=
  [(pubkey, true, true)]

/-- The data of `system_instruction::assign`: the tag 1 and the bytes of
`owner`. -/
def assignData (owner : solana_program.pubkey.Pubkey) : alloc.vec.Vec U8 :=
  ⟨(Array.from ([1#u8, 0#u8, 0#u8, 0#u8] ++ owner.key.bytes.map (fun b => ⟨b.toBitVec⟩))
    (by simp [owner.key.length_eq]) : Array U8 36#usize).to_slice⟩

/-- The accounts of `system_instruction::transfer`. -/
def transferAccounts (from_pubkey to_pubkey : solana_program.pubkey.Pubkey) :
    List (solana_program.pubkey.Pubkey × Bool × Bool) :=
  [(from_pubkey, true, true), (to_pubkey, false, true)]

/-- The data of `system_instruction::transfer`: the tag 2 and `lamports` as a
little-endian `u64`. -/
def transferData (lamports : U64) : alloc.vec.Vec U8 :=
  ⟨(Array.from ([2#u8, 0#u8, 0#u8, 0#u8] ++ (core.num.U64.to_le_bytes lamports).val)
    (by simp) : Array U8 12#usize).to_slice⟩

/-- The accounts of `system_instruction::allocate`. -/
def allocateAccounts (pubkey : solana_program.pubkey.Pubkey) :
    List (solana_program.pubkey.Pubkey × Bool × Bool) :=
  [(pubkey, true, true)]

/-- The data of `system_instruction::allocate`: the tag 8 and `space` as a
little-endian `u64`. -/
def allocateData (space : U64) : alloc.vec.Vec U8 :=
  ⟨(Array.from ([8#u8, 0#u8, 0#u8, 0#u8] ++ (core.num.U64.to_le_bytes space).val)
    (by simp) : Array U8 12#usize).to_slice⟩

end LusternaLib.SolanaProgram.SystemInstruction

namespace solana_program.system_instruction

open LusternaLib.SolanaProgram.SystemInstruction

/-- The `Instruction` to the System program with the accounts `accounts`,
each a triple of its key, `is_signer` and `is_writable`, and the data `data`. -/
def instruction (accounts : List (solana_program.pubkey.Pubkey × Bool × Bool))
    (h : accounts.length ≤ Usize.max) (data : alloc.vec.Vec U8) :
    Result solana_program.instruction.Instruction := do
  let program_id ← solana_program.system_program.id
  .ok {
    program_id := program_id
    accounts := alloc.vec.Vec.from
      (accounts.map fun (pubkey, is_signer, is_writable) =>
        ({ pubkey, is_signer, is_writable } : solana_program.instruction.AccountMeta))
      (by simpa using h)
    data := data }

/-- `system_instruction::create_account`. -/
def create_account (from_pubkey to_pubkey : solana_program.pubkey.Pubkey) (lamports space : U64)
    (owner : solana_program.pubkey.Pubkey) :
    Result solana_program.instruction.Instruction :=
  instruction (createAccountAccounts from_pubkey to_pubkey)
    (by simp [createAccountAccounts]; scalar_tac) (createAccountData lamports space owner)

/-- `system_instruction::assign`. -/
def assign (pubkey owner : solana_program.pubkey.Pubkey) :
    Result solana_program.instruction.Instruction :=
  instruction (assignAccounts pubkey) (by simp [assignAccounts]; scalar_tac) (assignData owner)

/-- `system_instruction::transfer`. -/
def transfer (from_pubkey to_pubkey : solana_program.pubkey.Pubkey) (lamports : U64) :
    Result solana_program.instruction.Instruction :=
  instruction (transferAccounts from_pubkey to_pubkey)
    (by simp [transferAccounts]; scalar_tac) (transferData lamports)

/-- `system_instruction::allocate`. -/
def allocate (pubkey : solana_program.pubkey.Pubkey) (space : U64) :
    Result solana_program.instruction.Instruction :=
  instruction (allocateAccounts pubkey) (by simp [allocateAccounts]; scalar_tac)
    (allocateData space)

@[step] theorem instruction_spec (accounts : List (solana_program.pubkey.Pubkey × Bool × Bool))
    (h : accounts.length ≤ Usize.max) (data : alloc.vec.Vec U8) :
    instruction accounts h data
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.accounts.val.map (fun m => (m.pubkey, m.is_signer, m.is_writable)) = accounts ∧
      i.data = data ⦄ := by
  simp [instruction, solana_program.system_program.id, alloc.vec.Vec.val, alloc.vec.Vec.from]
  conv => rhs; rw [← List.map_id accounts]
  apply List.map_congr_left
  intro x _
  rfl

@[step] theorem create_account_spec (from_pubkey to_pubkey : solana_program.pubkey.Pubkey)
    (lamports space : U64) (owner : solana_program.pubkey.Pubkey) :
    create_account from_pubkey to_pubkey lamports space owner
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.accounts.val.map (fun m => (m.pubkey, m.is_signer, m.is_writable)) =
        createAccountAccounts from_pubkey to_pubkey ∧
      i.data = createAccountData lamports space owner ⦄ := by
  exact instruction_spec _ _ _

@[step] theorem assign_spec (pubkey owner : solana_program.pubkey.Pubkey) :
    assign pubkey owner
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.accounts.val.map (fun m => (m.pubkey, m.is_signer, m.is_writable)) =
        assignAccounts pubkey ∧
      i.data = assignData owner ⦄ := by
  exact instruction_spec _ _ _

@[step] theorem transfer_spec (from_pubkey to_pubkey : solana_program.pubkey.Pubkey)
    (lamports : U64) :
    transfer from_pubkey to_pubkey lamports
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.accounts.val.map (fun m => (m.pubkey, m.is_signer, m.is_writable)) =
        transferAccounts from_pubkey to_pubkey ∧
      i.data = transferData lamports ⦄ := by
  exact instruction_spec _ _ _

@[step] theorem allocate_spec (pubkey : solana_program.pubkey.Pubkey) (space : U64) :
    allocate pubkey space
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.accounts.val.map (fun m => (m.pubkey, m.is_signer, m.is_writable)) =
        allocateAccounts pubkey ∧
      i.data = allocateData space ⦄ := by
  exact instruction_spec _ _ _

end solana_program.system_instruction
