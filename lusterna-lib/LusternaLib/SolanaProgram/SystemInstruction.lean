module
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_program::system_instruction`

The accounts and the data of the instructions that the functions of
`solana_program::system_instruction` build. An account is a triple of its
key, `is_signer` and `is_writable`. The data starts with the tag of the
instruction as a little-endian `u32`.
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
