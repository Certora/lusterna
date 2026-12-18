module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang::context`

`Context` and `CpiContext` of the `anchor-lang` stub of `lusterna-stubs`, with
the names and the fields Aeneas gives them, `Context::new` and the functions of
`CpiContext`.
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

/-- `anchor_lang::context::CpiContext`. -/
structure anchor_lang.context.CpiContext (T : Type _) where
  accounts : T
  remaining_accounts : alloc.vec.Vec solana_program.account_info.AccountInfo
  program : solana_program.account_info.AccountInfo
  signer_seeds : Slice (Slice (Slice Std.U8))

/-- `Context::new`. The back function returns the accounts of the context. -/
@[simp, step_simps]
def anchor_lang.context.Context.new {T : Type _} {Clause0_Bumps : Type _}
    (_BumpsInst : anchor_lang.Bumps T Clause0_Bumps)
    (program_id : solana_program.pubkey.Pubkey) (accounts : T)
    (remaining_accounts : Slice solana_program.account_info.AccountInfo)
    (bumps : Clause0_Bumps) :
    Result ((anchor_lang.context.Context T Clause0_Bumps) ×
      (anchor_lang.context.Context T Clause0_Bumps → T)) :=
  .ok ({ program_id, accounts, remaining_accounts, bumps }, fun c => c.accounts)

/-- `CpiContext::new`. -/
@[simp, step_simps]
def anchor_lang.context.CpiContext.new {T : Type _}
    (_ToAccountMetasInst : anchor_lang.ToAccountMetas T)
    (_ToAccountInfosInst : anchor_lang.ToAccountInfos T)
    (program : solana_program.account_info.AccountInfo) (accounts : T) :
    Result (anchor_lang.context.CpiContext T) :=
  .ok { accounts, remaining_accounts := alloc.vec.Vec.new _, program, signer_seeds := Slice.new _ }

/-- `CpiContext::new_with_signer`. -/
@[simp, step_simps]
def anchor_lang.context.CpiContext.new_with_signer {T : Type _}
    (_ToAccountMetasInst : anchor_lang.ToAccountMetas T)
    (_ToAccountInfosInst : anchor_lang.ToAccountInfos T)
    (program : solana_program.account_info.AccountInfo) (accounts : T)
    (signer_seeds : Slice (Slice (Slice Std.U8))) :
    Result (anchor_lang.context.CpiContext T) :=
  .ok { accounts, remaining_accounts := alloc.vec.Vec.new _, program, signer_seeds }

/-- `CpiContext::with_signer`. -/
@[simp, step_simps]
def anchor_lang.context.CpiContext.with_signer {T : Type _}
    (_ToAccountMetasInst : anchor_lang.ToAccountMetas T)
    (_ToAccountInfosInst : anchor_lang.ToAccountInfos T)
    (self : anchor_lang.context.CpiContext T) (signer_seeds : Slice (Slice (Slice Std.U8))) :
    Result (anchor_lang.context.CpiContext T) :=
  .ok { self with signer_seeds }

/-- `CpiContext::with_remaining_accounts`. -/
@[simp, step_simps]
def anchor_lang.context.CpiContext.with_remaining_accounts {T : Type _}
    (_ToAccountMetasInst : anchor_lang.ToAccountMetas T)
    (_ToAccountInfosInst : anchor_lang.ToAccountInfos T)
    (self : anchor_lang.context.CpiContext T)
    (ra : alloc.vec.Vec solana_program.account_info.AccountInfo) :
    Result (anchor_lang.context.CpiContext T) :=
  .ok { self with remaining_accounts := ra }
