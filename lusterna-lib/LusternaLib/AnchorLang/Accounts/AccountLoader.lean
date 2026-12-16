module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib
public import LusternaLib.AnchorLang.Error
public import LusternaLib.Core.Cell

/-!
# `anchor_lang::accounts::account_loader::AccountLoader`

`AccountLoader` of the `anchor-lang` stub of `lusterna-stubs`, with the name
Aeneas gives it, as the value that the data of the account holds, the first 8
bytes of the data and the `AccountInfo` of the account, with `load`,
`load_mut`, `load_init` and its `Clone`, `AsRef<AccountInfo>` and `Key` impls.

`load`, `load_mut` and `load_init` return the value that the loader holds,
in a `Ref` or a `RefMut` of `LusternaLib.Core.Cell`. Writes through the
`RefMut` are dropped. `load` and `load_mut` fail unless `discriminator` is the
discriminator of `T`, and `load_init` fails unless it is 8 zero bytes. No
function changes `discriminator`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::account_loader::AccountLoader`. -/
structure anchor_lang.accounts.account_loader.AccountLoader (T : Type _) where
  /-- The value that the data of the account holds. -/
  account : T
  /-- The first 8 bytes of the data of the account. -/
  discriminator : Array U8 8#usize
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<AccountLoader<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.CoreCloneClone.clone {T : Type _}
    (_corecloneCloneInst : core.clone.Clone T)
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result (anchor_lang.accounts.account_loader.AccountLoader T) :=
  .ok self

/-- `AccountLoader::load`. Fails with `AccountDiscriminatorMismatch` if
`discriminator` is not the discriminator of `T`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.load {T : Type}
    (ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result (core.result.Result (core.cell.Ref T) anchor_lang.error.Error) := do
  let d ← ZeroCopyInst.DiscriminatorInst.discriminator
  if self.discriminator = d then .ok (.Ok ⟨self.account⟩)
  else do
    let e ←
      anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorMismatch
    .ok (.Err e)

/-- `AccountLoader::load_mut`. Fails with `AccountNotMutable` if the account
is not writable, and with `AccountDiscriminatorMismatch` if `discriminator` is
not the discriminator of `T`. The back function returns nothing, as in the
Aeneas translation of a method that takes `&self`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.load_mut {T : Type}
    (ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result ((core.result.Result (core.cell.RefMut T) anchor_lang.error.Error) ×
      (core.result.Result (core.cell.RefMut T) anchor_lang.error.Error → Unit)) :=
  if ¬ self.info.is_writable then do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountNotMutable
    .ok (.Err e, fun _ => ())
  else do
    let d ← ZeroCopyInst.DiscriminatorInst.discriminator
    if self.discriminator = d then .ok (.Ok ⟨self.account⟩, fun _ => ())
    else do
      let e ←
        anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorMismatch
      .ok (.Err e, fun _ => ())

/-- `AccountLoader::load_init`. Fails with `AccountNotMutable` if the account
is not writable, and with `AccountDiscriminatorAlreadySet` if `discriminator`
is not 8 zero bytes. The back function returns nothing, as in the Aeneas
translation of a method that takes `&self`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.load_init {T : Type}
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result ((core.result.Result (core.cell.RefMut T) anchor_lang.error.Error) ×
      (core.result.Result (core.cell.RefMut T) anchor_lang.error.Error → Unit)) :=
  if ¬ self.info.is_writable then do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountNotMutable
    .ok (.Err e, fun _ => ())
  else if self.discriminator = Array.repeat 8#usize 0#u8 then
    .ok (.Ok ⟨self.account⟩, fun _ => ())
  else do
    let e ←
      anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorAlreadySet
    .ok (.Err e, fun _ => ())

/-- `<AccountLoader<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.CoreConvertAsRefAccountInfo.as_ref
    {T : Type _} (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<AccountLoader<T> as AccountsClose>::close`. The lamports that it moves
and the data that it clears are dropped. -/
@[step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.Anchor_langAccountsClose.close
    {T : Type _} (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T)
    (sol_destination : solana_program.account_info.AccountInfo) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (anchor_lang.AccountsClose.close.result self sol_destination)

/-- `<AccountLoader<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.Anchor_langKey.key {T : Type _}
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
