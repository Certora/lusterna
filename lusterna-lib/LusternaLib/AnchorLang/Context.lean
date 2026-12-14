module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::context::Context`

`Context` of the `anchor-lang` stub of `lusterna-stubs`, with the name and
the fields Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::context::Context`. `Clause0_Bumps` is the bumps type of `T`. -/
structure anchor_lang.context.Context (T : Type _) (Clause0_Bumps : Type _)
  where
  program_id : solana_program.pubkey.Pubkey
  accounts : T
  remaining_accounts : Slice solana_program.account_info.AccountInfo
  bumps : Clause0_Bumps
