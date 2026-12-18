module
public import LusternaLib.SolanaProgram.SystemProgram
public import LusternaLib.AnchorLang.Context

/-!
# `anchor_lang::system_program`

`System` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, and its `Id` impl, and the accounts structs of the CPIs into the
System program.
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
