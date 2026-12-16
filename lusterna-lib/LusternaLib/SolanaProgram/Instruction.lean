module
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_program::instruction::{AccountMeta, Instruction}`

`AccountMeta` and `Instruction` of the `solana-program` stub of
`lusterna-stubs`, with the names and the fields Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `solana_program::instruction::AccountMeta`. -/
structure solana_program.instruction.AccountMeta where
  pubkey : solana_program.pubkey.Pubkey
  is_signer : Bool
  is_writable : Bool

/-- `solana_program::instruction::Instruction`. -/
structure solana_program.instruction.Instruction where
  program_id : solana_program.pubkey.Pubkey
  accounts : alloc.vec.Vec solana_program.instruction.AccountMeta
  data : alloc.vec.Vec Std.U8

/-- `AccountMeta::new`. -/
@[simp, step_simps]
def solana_program.instruction.AccountMeta.new (pubkey : solana_program.pubkey.Pubkey)
    (is_signer : Bool) : Result solana_program.instruction.AccountMeta :=
  .ok { pubkey, is_signer, is_writable := true }

/-- `AccountMeta::new_readonly`. -/
@[simp, step_simps]
def solana_program.instruction.AccountMeta.new_readonly (pubkey : solana_program.pubkey.Pubkey)
    (is_signer : Bool) : Result solana_program.instruction.AccountMeta :=
  .ok { pubkey, is_signer, is_writable := false }
