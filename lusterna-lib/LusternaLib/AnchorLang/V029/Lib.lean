module
public import LusternaLib.AnchorLang.Lib
public import LusternaLib.AnchorLang.V029.Error

/-!
# `anchor_lang` of `anchor-lang` 0.29

The items of the root module of `anchor_lang` that differ in other versions of
`anchor-lang`: `AccountsExit`, `AccountsClose`, `Discriminator`, `ZeroCopy`,
`InstructionData` and `Lamports`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- The result of the default `AccountsExit::exit`. The value is hidden, so a
proof cannot know whether `exit` succeeds, except that calls with the same
arguments return the same result. -/
opaque anchor_lang.AccountsExit.exit.default.result {Self : Type _} (self : Self)
    (program_id : solana_program.pubkey.Pubkey) :
    core.result.Result Unit anchor_lang.error.Error :=
  .Ok ()

/-- The body of the default `AccountsExit::exit`. The data that it writes to
the account is dropped. Not a Rust item: the default of the field `exit` and
`exit.default` are defined from it. -/
@[step_simps]
def anchor_lang.AccountsExit.exitDefault {Self : Type _} (self : Self)
    (program_id : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (anchor_lang.AccountsExit.exit.default.result self program_id)

/-- `anchor_lang::AccountsExit`. An instance that does not set `exit` has the
default `exit`. -/
structure anchor_lang.AccountsExit (Self : Type _) where
  exit : Self → solana_program.pubkey.Pubkey →
    Result (core.result.Result Unit anchor_lang.error.Error) :=
    anchor_lang.AccountsExit.exitDefault

/-- The default `AccountsExit::exit`. -/
@[step_simps, trait_default]
def anchor_lang.AccountsExit.exit.default {Self : Type _}
    (_AccountsExitInst : anchor_lang.AccountsExit Self) (self : Self)
    (program_id : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  anchor_lang.AccountsExit.exitDefault self program_id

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

/-- `anchor_lang::Discriminator`. An instance that does not set
`discriminator` has the default `discriminator`. -/
structure anchor_lang.Discriminator (Self : Type _) where
  DISCRIMINATOR : Result (Array U8 8#usize)
  discriminator : Result (Array U8 8#usize) := DISCRIMINATOR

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

/-- The body of the default `Lamports::add_lamports`, with the `AsRef`
supertrait instance of `Lamports`. Fails if the sum overflows. The new amount
is dropped. Not a Rust item: the default of the field `add_lamports` and
`add_lamports.default` are defined from it. -/
@[step_simps]
def anchor_lang.Lamports.addLamportsDefault {Self : Type _}
    (asRefInst : core.convert.AsRef Self solana_program.account_info.AccountInfo)
    (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← asRefInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports + amount
  .ok (.Ok self)

/-- The body of the default `Lamports::sub_lamports`, with the `AsRef`
supertrait instance of `Lamports`. Fails if the difference underflows. The new
amount is dropped. Not a Rust item: the default of the field `sub_lamports`
and `sub_lamports.default` are defined from it. -/
@[step_simps]
def anchor_lang.Lamports.subLamportsDefault {Self : Type _}
    (asRefInst : core.convert.AsRef Self solana_program.account_info.AccountInfo)
    (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← asRefInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports - amount
  .ok (.Ok self)

/-- `anchor_lang::Lamports`. An instance that does not set a method has the
default method. -/
structure anchor_lang.Lamports (Self : Type _) where
  coreconvertAsRefSelfAccountInfoInst : core.convert.AsRef Self
    solana_program.account_info.AccountInfo
  get_lamports : Self → Result Std.U64 :=
    anchor_lang.Lamports.getLamportsDefault coreconvertAsRefSelfAccountInfoInst
  add_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error) :=
    anchor_lang.Lamports.addLamportsDefault coreconvertAsRefSelfAccountInfoInst
  sub_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error) :=
    anchor_lang.Lamports.subLamportsDefault coreconvertAsRefSelfAccountInfoInst

/-- The default `Lamports::get_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.get_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) : Result Std.U64 :=
  anchor_lang.Lamports.getLamportsDefault LamportsInst.coreconvertAsRefSelfAccountInfoInst self

/-- The default `Lamports::add_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.add_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  anchor_lang.Lamports.addLamportsDefault LamportsInst.coreconvertAsRefSelfAccountInfoInst
    self amount

/-- The default `Lamports::sub_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.sub_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  anchor_lang.Lamports.subLamportsDefault LamportsInst.coreconvertAsRefSelfAccountInfoInst
    self amount
