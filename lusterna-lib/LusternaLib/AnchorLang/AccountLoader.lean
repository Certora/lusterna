module
public import Aeneas
public import LusternaLib.Core.Cell
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `anchor_lang::accounts::account_loader::AccountLoader`

Anchor's `AccountLoader` with the name Aeneas gives it, as the account's
key, its writable flag and the value of type `T` that the account data
decodes to.

The types of Aeneas's `load`, `load_mut` and `key` name `anchor_lang`
types that Aeneas writes into the crate's own `Types.lean`. So this file
gives `load`, `loadMut` and `key` in the namespace
`LusternaLib.AnchorLang.AccountLoader`, and the crate's `FunsExternal.lean`
defines the Aeneas functions from them:

```
def anchor_lang.accounts.account_loader.AccountLoader.load_mut {T : Type}
    (_ : anchor_lang.ZeroCopy T) (_ : anchor_lang.Owner T) :=
  LusternaLib.AnchorLang.AccountLoader.loadMut (T := T) toAnchorError
```

where `toAnchorError : LusternaLib.AnchorLang.Error → anchor_lang.error.Error`
builds the crate's Anchor error.

`load` and `loadMut` return the value that the loader holds. Writes through
the `RefMut` that `loadMut` returns are dropped.
-/

@[expose] public section

open Aeneas.Std

/-- The Anchor error codes (`anchor_lang::error::ErrorCode`) that `loadMut`
returns. -/
inductive LusternaLib.AnchorLang.Error where
  /-- `AccountNotMutable`: `load_mut` on an account that is not writable. -/
  | accountNotMutable
  deriving Repr, DecidableEq

/-- `anchor_lang::accounts::account_loader::AccountLoader<'info, T>`. -/
structure anchor_lang.accounts.account_loader.AccountLoader (T : Type) where
  /-- The address of the account. -/
  key : solana_program.pubkey.Pubkey
  /-- True if the instruction marks the account as writable. -/
  isWritable : Bool
  /-- The value that the account data decodes to. -/
  value : T

namespace LusternaLib.AnchorLang.AccountLoader

variable {T E : Type}

/-- `AccountLoader::load`. -/
def load (l : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result (core.result.Result (core.cell.Ref T) E) :=
  .ok (.Ok ⟨l.value⟩)

/-- `AccountLoader::load_mut`. `toError` converts the error to the crate's
Anchor error. The back function returns nothing, as in the Aeneas
translation of a method that takes `&self`. -/
def loadMut (toError : Error → E)
    (l : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result ((core.result.Result (core.cell.RefMut T) E) ×
      (core.result.Result (core.cell.RefMut T) E → Unit)) :=
  if l.isWritable then .ok (.Ok ⟨l.value⟩, fun _ => ())
  else .ok (.Err (toError .accountNotMutable), fun _ => ())

/-- `<AccountLoader<'info, T> as Key>::key`. -/
def key (l : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result solana_program.pubkey.Pubkey :=
  .ok l.key

@[simp] theorem load_eq (l : anchor_lang.accounts.account_loader.AccountLoader T) :
    (load l : Result (core.result.Result (core.cell.Ref T) E)) = .ok (.Ok ⟨l.value⟩) := rfl

theorem loadMut_of_writable (toError : Error → E)
    (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (h : l.isWritable = true) :
    loadMut toError l = .ok (.Ok ⟨l.value⟩, fun _ => ()) := by
  simp [loadMut, h]

end LusternaLib.AnchorLang.AccountLoader
