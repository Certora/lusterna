module
public import LusternaLib.SolanaProgram.SystemProgram
public import LusternaLib.SolanaProgram.SystemInstruction
public import LusternaLib.SolanaProgram.Program
public import LusternaLib.AnchorLang.Context
public import LusternaLib.AnchorLang.Error

/-!
# `anchor_lang::system_program`

`System` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, and its `Id` impl, and the CPIs into the System program with their
accounts structs.

A CPI builds its instruction with the function of
`solana_program::system_instruction` and returns the result of
`solana_program::program::invoke_signed` on it, with the signer seeds of the
`CpiContext`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::system_program::System`. -/
structure anchor_lang.system_program.System where

/-- `<System as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.system_program.System.Insts.CoreCloneClone.clone
    (self : anchor_lang.system_program.System) : Result anchor_lang.system_program.System :=
  .ok self

/-- `<System as Id>::id`: the id of the System program. -/
@[simp, step_simps]
def anchor_lang.system_program.System.Insts.Anchor_langId.id :
    Result solana_program.pubkey.Pubkey :=
  solana_program.system_program.ID

/-- The `AccountMeta` of `info`. Not a Rust item: the `to_account_metas` of
the accounts structs are defined from it. -/
def anchor_lang.system_program.accountMeta (info : solana_program.account_info.AccountInfo) :
    solana_program.instruction.AccountMeta :=
  { pubkey := info.key, is_signer := info.is_signer, is_writable := info.is_writable }

/-- `invoke_signed` on `ix`, `infos` and `signer_seeds`, with the error
converted to an `Error`. Not a Rust item: the CPIs are defined from it. -/
def anchor_lang.system_program.cpi (ix : solana_program.instruction.Instruction)
    (infos : Slice solana_program.account_info.AccountInfo)
    (signer_seeds : Slice (Slice (Slice Std.U8))) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let r ← solana_program.program.invoke_signed ix infos signer_seeds
  match r with
  | .Ok () => .ok (.Ok ())
  | .Err e => do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from e
    .ok (.Err e)

/-- `anchor_lang::system_program::Allocate`. -/
structure anchor_lang.system_program.Allocate where
  account_to_allocate : solana_program.account_info.AccountInfo

/-- `<Allocate as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def anchor_lang.system_program.Allocate.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : anchor_lang.system_program.Allocate) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.account_to_allocate] (by scalar_tac))

/-- `<Allocate as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def anchor_lang.system_program.Allocate.Insts.Anchor_langToAccountInfos.to_account_infos
    (self : anchor_lang.system_program.Allocate) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.account_to_allocate] (by scalar_tac))

/-- `anchor_lang::system_program::allocate`. -/
@[simp, step_simps]
def anchor_lang.system_program.allocate
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Allocate)
    (space : Std.U64) : Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.allocate ctx.accounts.account_to_allocate.key space
  anchor_lang.system_program.cpi ix
    (Array.make 1#usize [ctx.accounts.account_to_allocate]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::Assign`. -/
structure anchor_lang.system_program.Assign where
  account_to_assign : solana_program.account_info.AccountInfo

/-- `<Assign as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def anchor_lang.system_program.Assign.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : anchor_lang.system_program.Assign) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.account_to_assign] (by scalar_tac))

/-- `<Assign as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def anchor_lang.system_program.Assign.Insts.Anchor_langToAccountInfos.to_account_infos
    (self : anchor_lang.system_program.Assign) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.account_to_assign] (by scalar_tac))

/-- `anchor_lang::system_program::assign`. -/
@[simp, step_simps]
def anchor_lang.system_program.assign
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Assign)
    (owner : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.assign ctx.accounts.account_to_assign.key owner
  anchor_lang.system_program.cpi ix
    (Array.make 1#usize [ctx.accounts.account_to_assign]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::CreateAccount`. -/
structure anchor_lang.system_program.CreateAccount where
  «from» : solana_program.account_info.AccountInfo
  «to» : solana_program.account_info.AccountInfo

/-- `<CreateAccount as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def anchor_lang.system_program.CreateAccount.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : anchor_lang.system_program.CreateAccount) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.from,
      anchor_lang.system_program.accountMeta self.to] (by scalar_tac))

/-- `<CreateAccount as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def anchor_lang.system_program.CreateAccount.Insts.Anchor_langToAccountInfos.to_account_infos
    (self : anchor_lang.system_program.CreateAccount) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.from, self.to] (by scalar_tac))

/-- `anchor_lang::system_program::create_account`. -/
@[simp, step_simps]
def anchor_lang.system_program.create_account
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.CreateAccount)
    (lamports space : Std.U64) (owner : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.create_account ctx.accounts.from.key
    ctx.accounts.to.key lamports space owner
  anchor_lang.system_program.cpi ix
    (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::Transfer`. -/
structure anchor_lang.system_program.Transfer where
  «from» : solana_program.account_info.AccountInfo
  «to» : solana_program.account_info.AccountInfo

/-- `<Transfer as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def anchor_lang.system_program.Transfer.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : anchor_lang.system_program.Transfer) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.from,
      anchor_lang.system_program.accountMeta self.to] (by scalar_tac))

/-- `<Transfer as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def anchor_lang.system_program.Transfer.Insts.Anchor_langToAccountInfos.to_account_infos
    (self : anchor_lang.system_program.Transfer) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.from, self.to] (by scalar_tac))

/-- `anchor_lang::system_program::transfer`. -/
@[simp, step_simps]
def anchor_lang.system_program.transfer
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Transfer)
    (lamports : Std.U64) : Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.transfer ctx.accounts.from.key ctx.accounts.to.key
    lamports
  anchor_lang.system_program.cpi ix
    (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds
