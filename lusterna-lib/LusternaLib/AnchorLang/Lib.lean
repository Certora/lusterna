module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaProgram.Instruction

/-!
# The items of `anchor_lang`

The traits that the `anchor-lang` stub of `lusterna-stubs` defines in its
`lib.rs` and that have no `Error` in a method and no `DISCRIMINATOR`, with the
names and the fields Aeneas gives them, and the impls of that file.
-/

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

/-- `anchor_lang::AccountSerialize`. -/
structure anchor_lang.AccountSerialize (Self : Type _) where

/-- `anchor_lang::AccountDeserialize`. -/
structure anchor_lang.AccountDeserialize (Self : Type _) where

/-- `anchor_lang::Owner`. -/
structure anchor_lang.Owner (Self : Type _) where
  owner : Result solana_program.pubkey.Pubkey

/-- `anchor_lang::Owners`. -/
structure anchor_lang.Owners (Self : Type _) where
  owners : Result (Slice solana_program.pubkey.Pubkey)

/-- `anchor_lang::Space`. -/
structure anchor_lang.Space (Self : Type _) where
  INIT_SPACE : Result Std.Usize

/-- `anchor_lang::__private::max`. -/
@[simp, step_simps]
def anchor_lang.__private.max (a b : Std.Usize) : Result Std.Usize :=
  .ok (if a < b then b else a)

/-- The body of the default `Lamports::get_lamports`, with the `AsRef`
supertrait instance of `Lamports`. Not a Rust item: the default of the field
`get_lamports` and `get_lamports.default` are defined from it.
`anchor_lang.Lamports` is in `LusternaLib.AnchorLang.V029.Lib`,
`LusternaLib.AnchorLang.V030.Lib` and `LusternaLib.AnchorLang.V031.Lib`. -/
@[step_simps]
def anchor_lang.Lamports.getLamportsDefault {Self : Type _}
    (asRefInst : core.convert.AsRef Self solana_program.account_info.AccountInfo)
    (self : Self) : Result Std.U64 := do
  let info ← asRefInst.as_ref self
  solana_program.account_info.AccountInfo.impl.lamports info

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
