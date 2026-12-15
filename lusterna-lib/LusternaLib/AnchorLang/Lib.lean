module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaProgram.Instruction

/-!
# The items of `anchor_lang`

The traits that the `anchor-lang` stub of `lusterna-stubs` defines in its
`lib.rs`, with the names and the fields Aeneas gives them, and the impls of
that file.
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

/-- `anchor_lang::AnchorSerialize`. -/
structure anchor_lang.AnchorSerialize (Self : Type _) where

/-- `anchor_lang::AnchorDeserialize`. -/
structure anchor_lang.AnchorDeserialize (Self : Type _) where

/-- `anchor_lang::Owner`. -/
structure anchor_lang.Owner (Self : Type _) where
  owner : Result solana_program.pubkey.Pubkey

/-- `anchor_lang::Owners`. -/
structure anchor_lang.Owners (Self : Type _) where
  owners : Result (Slice solana_program.pubkey.Pubkey)

/-- `anchor_lang::Discriminator`. -/
structure anchor_lang.Discriminator (Self : Type _) where
  DISCRIMINATOR : Result (Array U8 8#usize)
  discriminator : Result (Array U8 8#usize)

/-- The default `Discriminator::discriminator`. -/
@[step_simps, trait_default]
def anchor_lang.Discriminator.discriminator.default {Self : Type _}
    (DiscriminatorInst : anchor_lang.Discriminator Self) : Result (Array U8 8#usize) :=
  DiscriminatorInst.DISCRIMINATOR

/-- `anchor_lang::ZeroCopy`. -/
structure anchor_lang.ZeroCopy (Self : Type _) where
  DiscriminatorInst : anchor_lang.Discriminator Self
  coremarkerCopyInst : core.marker.Copy Self
  corecloneCloneInst : core.clone.Clone Self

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
