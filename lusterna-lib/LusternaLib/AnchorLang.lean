module
public import LusternaLib.AnchorLang.AccountLoader
public import LusternaLib.AnchorLang.Context
public import LusternaLib.AnchorLang.Error
public import LusternaLib.AnchorLang.SystemProgram
public import LusternaLib.AnchorLang.Accounts.AccountInfo
public import LusternaLib.AnchorLang.Accounts.Interface
public import LusternaLib.AnchorLang.Accounts.Program
public import LusternaLib.AnchorLang.Accounts.Signer
public import LusternaLib.AnchorLang.Accounts.SystemAccount
public import LusternaLib.AnchorLang.Accounts.Sysvar
public import LusternaLib.AnchorLang.Accounts.UncheckedAccount
public import LusternaLib.SolanaProgram.Instruction

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::Bumps`. `Self_Bumps` is the associated type `Bumps`. -/
structure anchor_lang.Bumps (Self : Type _) (Self_Bumps : Type _) where

/-- `anchor_lang::ToAccountMetas`. -/
structure anchor_lang.ToAccountMetas (Self : Type _) where
  to_account_metas : Self → Option Bool → Result (alloc.vec.Vec
    solana_program.instruction.AccountMeta)

/-- `anchor_lang::ToAccountInfos`. -/
structure anchor_lang.ToAccountInfos (Self : Type _) where
  to_account_infos : Self → Result (alloc.vec.Vec
    solana_program.account_info.AccountInfo)

/-- `anchor_lang::ToAccountInfo`. -/
structure anchor_lang.ToAccountInfo (Self : Type _) where
  to_account_info : Self → Result solana_program.account_info.AccountInfo

/-- `anchor_lang::Id`. -/
structure anchor_lang.Id (Self : Type _) where
  id : Result solana_program.pubkey.Pubkey

/-- `anchor_lang::Ids`. -/
structure anchor_lang.Ids (Self : Type _) where
  ids : Result (Slice solana_program.pubkey.Pubkey)

/-- `anchor_lang::Key`. -/
structure anchor_lang.Key (Self : Type _) where
  key : Self → Result solana_program.pubkey.Pubkey

/-- `<Pubkey as Key>::key`. -/
@[simp, step_simps]
def solana_program.pubkey.Pubkey.Insts.Anchor_langKey.key
    (self : solana_program.pubkey.Pubkey) : Result solana_program.pubkey.Pubkey :=
  .ok self

/-- `<T as ToAccountInfo>::to_account_info` for `T: AsRef<AccountInfo>`. -/
@[step_simps]
def anchor_lang.ToAccountInfo.Blanket.to_account_info {T : Type _}
    (coreconvertAsRefTAccountInfoInst : core.convert.AsRef T
      solana_program.account_info.AccountInfo)
    (self : T) : Result solana_program.account_info.AccountInfo :=
  coreconvertAsRefTAccountInfoInst.as_ref self
