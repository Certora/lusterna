module
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_program::system_program`

The id of the System program, with the names Aeneas gives `ID`, `id` and
`check_id`. The id is 32 zero bytes, `Solanalib.Runtime.Pubkey.zero`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `solana_program::system_program::ID`. -/
def solana_program.system_program.ID : Result solana_program.pubkey.Pubkey :=
  .ok ⟨Solanalib.Runtime.Pubkey.zero⟩

/-- `solana_program::system_program::id`. -/
def solana_program.system_program.id : Result solana_program.pubkey.Pubkey :=
  .ok ⟨Solanalib.Runtime.Pubkey.zero⟩

/-- `solana_program::system_program::check_id`. -/
def solana_program.system_program.check_id (p : solana_program.pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Solanalib.Runtime.Pubkey.zero))

@[step] theorem solana_program.system_program.ID_spec :
    solana_program.system_program.ID ⦃ p => p.key = Solanalib.Runtime.Pubkey.zero ⦄ := by
  simp [solana_program.system_program.ID]

@[step] theorem solana_program.system_program.id_spec :
    solana_program.system_program.id ⦃ p => p.key = Solanalib.Runtime.Pubkey.zero ⦄ := by
  simp [solana_program.system_program.id]

@[step] theorem solana_program.system_program.check_id_spec (p : solana_program.pubkey.Pubkey) :
    solana_program.system_program.check_id p
    ⦃ b => b = true ↔ p.key = Solanalib.Runtime.Pubkey.zero ⦄ := by
  simp [solana_program.system_program.check_id]
