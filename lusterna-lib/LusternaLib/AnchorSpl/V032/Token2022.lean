module
public import LusternaLib.AnchorLang.Context
public import LusternaLib.AnchorLang.SystemProgram
public import LusternaLib.AnchorLang.V031.Error

/-!
# `anchor_spl::token_2022` of `anchor-spl` 0.32

The CPIs into the Token-2022 program of the `anchor-spl` stub of
`lusterna-stubs`, with the names Aeneas gives them, and their accounts
structs. They are not in `LusternaLib.AnchorSpl.Token2022`, because their
error type is that of `LusternaLib.AnchorLang.V031`.

The models do not run the CPI. Each one returns a hidden result that depends
only on its arguments.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace anchor_spl.token_2022

/-- `anchor_spl::token_2022::Transfer`. -/
structure Transfer where
  «from» : solana_program.account_info.AccountInfo
  «to» : solana_program.account_info.AccountInfo
  authority : solana_program.account_info.AccountInfo

/-- `<Transfer as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def Transfer.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : Transfer) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.from,
      anchor_lang.system_program.accountMeta self.to,
      anchor_lang.system_program.accountMeta self.authority] (by scalar_tac))

/-- `<Transfer as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def Transfer.Insts.Anchor_langToAccountInfos.to_account_infos (self : Transfer) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.from, self.to, self.authority] (by scalar_tac))

/-- The result of the CPI of `transfer`. The value is hidden, so a proof
cannot know whether the CPI succeeds, except that calls with the same
arguments return the same result. -/
opaque transfer.result : anchor_lang.context.CpiContext Transfer → Std.U64 →
    core.result.Result Unit anchor_lang.error.Error :=
  fun _ _ => .Ok ()

/-- `anchor_spl::token_2022::transfer`. -/
@[simp, step_simps]
def transfer (ctx : anchor_lang.context.CpiContext Transfer) (amount : Std.U64) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  .ok (transfer.result ctx amount)

/-- `anchor_spl::token_2022::TransferChecked`. -/
structure TransferChecked where
  «from» : solana_program.account_info.AccountInfo
  mint : solana_program.account_info.AccountInfo
  «to» : solana_program.account_info.AccountInfo
  authority : solana_program.account_info.AccountInfo

/-- `<TransferChecked as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def TransferChecked.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : TransferChecked) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.from,
      anchor_lang.system_program.accountMeta self.mint,
      anchor_lang.system_program.accountMeta self.to,
      anchor_lang.system_program.accountMeta self.authority] (by scalar_tac))

/-- `<TransferChecked as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def TransferChecked.Insts.Anchor_langToAccountInfos.to_account_infos (self : TransferChecked) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.from, self.mint, self.to, self.authority] (by scalar_tac))

/-- The result of the CPI of `transfer_checked`. The value is hidden, so a
proof cannot know whether the CPI succeeds, except that calls with the same
arguments return the same result. -/
opaque transfer_checked.result : anchor_lang.context.CpiContext TransferChecked → Std.U64 →
    Std.U8 → core.result.Result Unit anchor_lang.error.Error :=
  fun _ _ _ => .Ok ()

/-- `anchor_spl::token_2022::transfer_checked`. -/
@[simp, step_simps]
def transfer_checked (ctx : anchor_lang.context.CpiContext TransferChecked) (amount : Std.U64)
    (decimals : Std.U8) : Result (core.result.Result Unit anchor_lang.error.Error) :=
  .ok (transfer_checked.result ctx amount decimals)

/-- `anchor_spl::token_2022::MintTo`. -/
structure MintTo where
  mint : solana_program.account_info.AccountInfo
  «to» : solana_program.account_info.AccountInfo
  authority : solana_program.account_info.AccountInfo

/-- `<MintTo as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def MintTo.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : MintTo) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.mint,
      anchor_lang.system_program.accountMeta self.to,
      anchor_lang.system_program.accountMeta self.authority] (by scalar_tac))

/-- `<MintTo as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def MintTo.Insts.Anchor_langToAccountInfos.to_account_infos (self : MintTo) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.mint, self.to, self.authority] (by scalar_tac))

/-- The result of the CPI of `mint_to`. The value is hidden, so a proof
cannot know whether the CPI succeeds, except that calls with the same
arguments return the same result. -/
opaque mint_to.result : anchor_lang.context.CpiContext MintTo → Std.U64 →
    core.result.Result Unit anchor_lang.error.Error :=
  fun _ _ => .Ok ()

/-- `anchor_spl::token_2022::mint_to`. -/
@[simp, step_simps]
def mint_to (ctx : anchor_lang.context.CpiContext MintTo) (amount : Std.U64) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  .ok (mint_to.result ctx amount)

/-- `anchor_spl::token_2022::Burn`. -/
structure Burn where
  mint : solana_program.account_info.AccountInfo
  «from» : solana_program.account_info.AccountInfo
  authority : solana_program.account_info.AccountInfo

/-- `<Burn as ToAccountMetas>::to_account_metas`. -/
@[simp, step_simps]
def Burn.Insts.Anchor_langToAccountMetas.to_account_metas
    (self : Burn) (_is_signer : Option Bool) :
    Result (alloc.vec.Vec solana_program.instruction.AccountMeta) :=
  .ok (alloc.vec.Vec.from
    [anchor_lang.system_program.accountMeta self.mint,
      anchor_lang.system_program.accountMeta self.from,
      anchor_lang.system_program.accountMeta self.authority] (by scalar_tac))

/-- `<Burn as ToAccountInfos>::to_account_infos`. -/
@[simp, step_simps]
def Burn.Insts.Anchor_langToAccountInfos.to_account_infos (self : Burn) :
    Result (alloc.vec.Vec solana_program.account_info.AccountInfo) :=
  .ok (alloc.vec.Vec.from [self.mint, self.from, self.authority] (by scalar_tac))

/-- The result of the CPI of `burn`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque burn.result : anchor_lang.context.CpiContext Burn → Std.U64 →
    core.result.Result Unit anchor_lang.error.Error :=
  fun _ _ => .Ok ()

/-- `anchor_spl::token_2022::burn`. -/
@[simp, step_simps]
def burn (ctx : anchor_lang.context.CpiContext Burn) (amount : Std.U64) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  .ok (burn.result ctx amount)

end anchor_spl.token_2022
