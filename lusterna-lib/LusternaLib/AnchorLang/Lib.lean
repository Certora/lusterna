module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaProgram.Instruction
public import LusternaLib.AnchorLang.Error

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

/-- `anchor_lang::AccountsExit`. -/
structure anchor_lang.AccountsExit (Self : Type _) where
  exit : Self → solana_program.pubkey.Pubkey →
    Result (core.result.Result Unit anchor_lang.error.Error)

/-- The result of the default `AccountsExit::exit`. The value is hidden, so a
proof cannot know whether `exit` succeeds, except that calls with the same
arguments return the same result. -/
opaque anchor_lang.AccountsExit.exit.default.result {Self : Type _} (self : Self)
    (program_id : solana_program.pubkey.Pubkey) :
    core.result.Result Unit anchor_lang.error.Error :=
  .Ok ()

/-- The default `AccountsExit::exit`. The data that it writes to the account
is dropped. -/
@[step_simps, trait_default]
def anchor_lang.AccountsExit.exit.default {Self : Type _}
    (_AccountsExitInst : anchor_lang.AccountsExit Self) (self : Self)
    (program_id : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (anchor_lang.AccountsExit.exit.default.result self program_id)

/-- `anchor_lang::AccountsClose`. -/
structure anchor_lang.AccountsClose (Self : Type _) where
  close : Self → solana_program.account_info.AccountInfo →
    Result (core.result.Result Unit anchor_lang.error.Error)

/-- The result of `AccountsClose::close` of an account type. The value is
hidden, so a proof cannot know whether `close` succeeds, except that calls
with the same arguments return the same result. -/
opaque anchor_lang.AccountsClose.close.result {Self : Type _} (self : Self)
    (sol_destination : solana_program.account_info.AccountInfo) :
    core.result.Result Unit anchor_lang.error.Error :=
  .Ok ()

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

/-- `anchor_lang::InstructionData`. -/
structure anchor_lang.InstructionData (Self : Type _) where
  DiscriminatorInst : anchor_lang.Discriminator Self
  AnchorSerializeInst : anchor_lang.AnchorSerialize Self

/-- `anchor_lang::Lamports`. -/
structure anchor_lang.Lamports (Self : Type _) where
  coreconvertAsRefSelfAccountInfoInst : core.convert.AsRef Self
    solana_program.account_info.AccountInfo
  get_lamports : Self → Result Std.U64
  add_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error)
  sub_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error)

/-- The default `Lamports::get_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.get_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) : Result Std.U64 := do
  let info ← LamportsInst.coreconvertAsRefSelfAccountInfoInst.as_ref self
  solana_program.account_info.AccountInfo.impl.lamports info

/-- The default `Lamports::add_lamports`. Fails if the sum overflows. The new
amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.add_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← LamportsInst.coreconvertAsRefSelfAccountInfoInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports + amount
  .ok (.Ok self)

/-- The default `Lamports::sub_lamports`. Fails if the difference underflows.
The new amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.sub_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← LamportsInst.coreconvertAsRefSelfAccountInfoInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports - amount
  .ok (.Ok self)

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
