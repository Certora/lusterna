module
public import LusternaLib.SolanaProgram.Instruction
public import LusternaLib.SolanaPubkey

/-!
# `solana_instruction::account_meta::AccountMeta`

`AccountMeta` of the `solana-instruction` stub of `lusterna-stubs`, with the
names Aeneas gives it and its functions. Each one is the item of
`solana_program::instruction` in `LusternaLib.SolanaProgram.Instruction`
under the name of `solana_instruction::account_meta`.
-/

@[expose] public section

namespace solana_instruction.account_meta

/- `solana_instruction::account_meta::AccountMeta`. -/
export solana_program.instruction (AccountMeta)

namespace AccountMeta

/- `AccountMeta::new` and `AccountMeta::new_readonly`. -/
export solana_program.instruction.AccountMeta (new new_readonly)

end AccountMeta

end solana_instruction.account_meta
