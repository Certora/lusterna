module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.V031.Lib
public import LusternaLib.Core.Cell

/-!
# `anchor_lang::accounts::account_loader::AccountLoader` of `anchor-lang` 0.31 and 0.32

`AccountLoader` of the `anchor-lang` 0.31 and 0.32 stubs of `lusterna-stubs`,
with the name Aeneas gives it, as the value that the data of the account
holds, the bytes of the data before that value and the `AccountInfo` of the
account, with `load`, `load_mut`, `load_init` and its `Clone`,
`AsRef<AccountInfo>` and `Key` impls.

`load`, `load_mut` and `load_init` return the value that the loader holds,
in a `Ref` or a `RefMut` of `LusternaLib.Core.Cell`. Writes through the
`RefMut` are dropped. `load` and `load_mut` fail unless `discriminator` is the
discriminator of `T`, and `load_init` fails unless all its bytes are zero. No
function changes `discriminator`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::account_loader::AccountLoader`. -/
structure anchor_lang.accounts.account_loader.AccountLoader (T : Type _) where
  /-- The value that the data of the account holds. -/
  account : T
  /-- The bytes of the data of the account before `account`: as many as the
  discriminator of `T` has. -/
  discriminator : Slice U8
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
  let d ← ZeroCopyInst.DiscriminatorInst.DISCRIMINATOR
  if self.discriminator = d then .ok (.Ok ⟨self.account⟩)
  else .ok (.Err (.ofCode 3002#u32))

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
  if ¬ self.info.is_writable then .ok (.Err (.ofCode 3006#u32), fun _ => ())
  else do
    let d ← ZeroCopyInst.DiscriminatorInst.DISCRIMINATOR
    if self.discriminator = d then .ok (.Ok ⟨self.account⟩, fun _ => ())
    else .ok (.Err (.ofCode 3002#u32), fun _ => ())

/-- `AccountLoader::load_init`. Fails with `AccountNotMutable` if the account
is not writable, and with `AccountDiscriminatorAlreadySet` if `discriminator`
has a byte that is not zero. The back function returns nothing, as in the
Aeneas translation of a method that takes `&self`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.load_init {T : Type}
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result ((core.result.Result (core.cell.RefMut T) anchor_lang.error.Error) ×
      (core.result.Result (core.cell.RefMut T) anchor_lang.error.Error → Unit)) :=
  if ¬ self.info.is_writable then .ok (.Err (.ofCode 3006#u32), fun _ => ())
  else if ∀ b ∈ self.discriminator.val, b = 0#u8 then
    .ok (.Ok ⟨self.account⟩, fun _ => ())
  else .ok (.Err (.ofCode 3000#u32), fun _ => ())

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
