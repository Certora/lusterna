# Why Aeneas cannot translate Solana instruction handlers

Aeneas fails on Solana instruction handlers because of nested borrows. A nested borrow is a reference to a value that itself contains a reference with another lifetime, such as `&'c [AccountInfo<'info>]` when `AccountInfo<'info>` holds a `&'info mut`. Anchor's `Context` is built from them, and native handlers create them when they compare the reference fields of `AccountInfo`. Aeneas does not support nested borrows: its source says "Nested borrows are not supported yet" in `interp/InterpMatchCtxs.ml`, and where no such check exists it fails with internal errors. `Rc<RefCell<…>>` inside `AccountInfo` is not the cause.

Versions: Aeneas `8f06871e` (2026-12-01), Charon `a38ba76f6` (2026-11-29), `anchor-lang` 0.29.0, `solana-program` 1.17.18, `pinocchio` 0.10.2 with `solana-account-view` 1.0.0, and `solana-account-view` 2.1.0. Each function was extracted on its own with `charon cargo --preset=aeneas --sysroot default --start-from <fn>` and translated with `aeneas -backend lean -print-error-emitters`. The Aeneas source locations below are the ones `-print-error-emitters` reports.

## The four failing shapes

The reproducers use these types and need no dependencies:

```rust
pub struct Acc {
    pub x: u64,
}

pub struct MutU<'info> {
    pub d: &'info mut u64,
}
```

### 1. A struct passed by value that holds a borrow of a value containing a `&mut`

```rust
pub struct SharedOverMut<'c, 'info> {
    pub r: &'c MutU<'info>,
}

pub fn shared_over_mut_val(s: SharedOverMut) -> u64 {
    *s.r.d
}
```

Error: "Internal error: please file an issue", raised in `symbolic/SymbolicToPureValues.ml`, line 366. With `&'c mut MutU<'info>` as the field, the error is "Unimplemented" at line 802 of the same file.

The same error comes from a slice of a struct that holds a `&mut`, which is the shape of `remaining_accounts`:

```rust
pub struct Info<'info> {
    pub key: &'info u64,
    pub data: &'info mut [u8],
}

pub struct RemPlain<'c, 'info> {
    pub rem: &'c [Info<'info>],
}

pub fn remplain_val(ctx: RemPlain) -> u64 {
    *ctx.rem[0].key
}
```

It also fails when `data` is `Rc<RefCell<&'info mut [u8]>>`, as in `AccountInfo`.

Anchor 0.29 defines `Context` as:

```rust
pub struct Context<'a, 'b, 'c, 'info, T: Bumps> {
    pub program_id: &'a Pubkey,
    pub accounts: &'b mut T,
    pub remaining_accounts: &'c [AccountInfo<'info>],
    pub bumps: T::Bumps,
}
```

`remaining_accounts` has shape 1. Every Anchor handler takes `Context` by value, so every handler fails, whatever its body does. This fails too:

```rust
pub fn ctx_val_write_noret(ctx: Context<Approve>) {
    ctx.accounts.multisig.threshold = 1;
}
```

The functions in the `#[program]` module fail the same way.

### 2. A shared borrow of a value containing a `&mut`, with a branch

```rust
pub fn shared_over_mut_param_branch(r: &MutU) -> Result<u64, u32> {
    if *r.d == 0 {
        return Err(1);
    }
    Ok(*r.d)
}
```

Error: "Unreachable", raised in `interp/InterpBorrows.ml`, line 1542. Without the `if`, the function translates. An `if` without an early return fails as well.

When the function returns, Aeneas ends the borrows its inputs hold, to compute what flows back to the caller. Inside the shared input it finds the `&mut`. The lookup of that borrow reports that an enclosing loan has to end first, and the code at that point assumes this cannot happen.

In Anchor, `&Context` has this shape through `accounts: &'b mut T`. Any `require!` or `?` in a function that takes `&Context` fails.

### 3. A mutable borrow of a value containing a `&mut` to a type with a lifetime, with an early return

```rust
pub struct OInfo<'info> {
    pub key: &'info u64,
}

pub struct OAcc<'info> {
    pub info: OInfo<'info>,
    pub x: u64,
}

pub struct OCtx<'a, 'b, 'info> {
    pub id: &'a u64,
    pub accounts: &'b mut OAcc<'info>,
}

pub fn octx_mut_ret(ctx: &mut OCtx, n: u64) -> Result<(), u32> {
    if n == 0 {
        return Err(1);
    }
    ctx.accounts.x = n;
    Ok(())
}
```

`OInfo` is made opaque with `--opaque nb::OInfo`, as `AccountInfo` is opaque to the program. Error: "end_abs_aux: detected a loop in the chain of ids", raised in `interp/InterpBorrowsCore.ml`, line 98. The same function over a `&'b mut Acc`, where `Acc` has no lifetime, translates.

In Anchor, `&mut Context<Approve>` has this shape, because the accounts struct `Approve<'info>` has a lifetime.

### 4. Comparing a field of reference type after a branch, then passing the struct to a function

```rust
pub struct KeyOnly<'a> {
    pub key: &'a u64,
}

pub fn key_only_use(i: &KeyOnly) -> u64 {
    *i.key
}

pub fn key_only_ref_cmp_then_call(i: &KeyOnly, w: bool, k: &u64) -> Result<u64, u32> {
    if !w {
        return Err(1);
    }
    if i.key != k {
        return Err(2);
    }
    Ok(key_only_use(i))
}
```

Error: "Unreachable", raised in `interp/InterpProjectors.ml`, line 84, at the call of `key_only_use`. `i.key != k` calls `PartialEq::ne` on `&i.key` and `&k`, which are borrows of references. Each of these changes makes the function translate:

- Remove the first `if`.
- Return `*i.key` in place of the call.
- Compare the referenced values: `*i.key != *k`.

The `key` and `owner` fields of `AccountInfo` are references, and native handlers compare them before they borrow the data of the account. This handler fails at the call of `try_borrow_mut_data`:

```rust
pub fn native_index(program_id: &Pubkey, accounts: &[AccountInfo], data: &[u8]) -> ProgramResult {
    let a = &accounts[0];
    if a.owner != program_id {
        return Err(ProgramError::IncorrectProgramId);
    }
    let mut d = a.try_borrow_mut_data()?;
    d[0] = data[0];
    Ok(())
}
```

The same happens with `try_borrow_data`, with `next_account_info(iter)?` in place of `&accounts[0]`, and with a call of a function of the crate that takes `a`. With `a: &AccountInfo` as a parameter in place of `&accounts[0]`, the function translates. So does a function with two checks of `bool` fields before the borrow.

With every comparison of reference fields written as a comparison of the referenced values, a full native handler translates:

```rust
pub fn native_handler_deref_cmp_all(program_id: &Pubkey, accounts: &[AccountInfo], amount: u64) -> ProgramResult {
    let iter = &mut accounts.iter();
    let user = next_account_info(iter)?;
    if !user.is_signer {
        return Err(ProgramError::MissingRequiredSignature);
    }
    let vault = next_account_info(iter)?;
    if *vault.owner != *program_id {
        return Err(ProgramError::IncorrectProgramId);
    }
    if *vault.key == *user.key {
        return Err(ProgramError::InvalidArgument);
    }
    let mut data = vault.try_borrow_mut_data()?;
    if data[0] != 0 {
        return Err(ProgramError::InvalidAccountData);
    }
    data[0] = 1;
    **user.try_borrow_mut_lamports()? -= amount;
    Ok(())
}
```

With `vault.key == user.key` left as it is, the handler still fails.

## What is not the reason

`AccountInfo` itself translates. These all pass: `AccountInfo` by value, `&AccountInfo` with a read or a write, and `&[AccountInfo]` with a branch, such as:

```rust
pub fn native_branch(program_id: &Pubkey, accounts: &[AccountInfo]) -> ProgramResult {
    if accounts[0].owner != program_id {
        return Err(ProgramError::IncorrectProgramId);
    }
    Ok(())
}
```

A struct of the crate that holds `Rc<RefCell<&'info mut [u8]>>` also translates, by value and by reference.

`Rc<RefCell<…>>` matters for what the translation means: a write through `RefCell::borrow_mut` on a value behind `&` translates, but the write is lost. This function:

```rust
pub fn native_noret(accounts: &[AccountInfo], data: &[u8]) {
    let a = &accounts[0];
    let mut d = a.data.borrow_mut();
    d[0] = data[0];
}
```

translates to Lean that discards the backward functions of `borrow_mut` and `deref_mut`, so its result says nothing about the new data:

```lean
def t.native_noret
  (accounts : Slice solana_program.account_info.AccountInfo)
  (data : Slice Std.U8) :
  Result Unit
  := do
  let ai ← Slice.index_usize accounts 0#usize
  let rc ←
    alloc.rcs.rc.Rc.Insts.CoreOpsDerefDeref.deref alloc.alloc.Global ai.data
  let (d, _, _) ← core.cell.RefCell.borrow_mut rc
  let _ ← Slice.index_usize data 0#usize
  let (s, _, _, _) ← core.cell.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut d
  let _ ← Slice.index_mut_usize s 0#usize
  ok ()
```

The Anchor accounts struct translates. This function passes:

```rust
pub fn accounts_mut_ref_write(accounts: &mut Approve) -> Result<()> {
    let member_key = accounts.member.key();
    let threshold = accounts.multisig.threshold;
    approve_state(&mut accounts.proposal, member_key, threshold)?;
    Ok(())
}
```

Its fields (`Account<'info, T>`, `Signer<'info>`, `AccountLoader<'info, T>`) are opaque types with one lifetime each, so Aeneas sees no nested borrow. The write to `proposal` comes back through the backward function of `Account::deref_mut`, which is an axiom.

## Making `Context` and `AccountInfo` opaque does not help

The failures do not happen inside the dependencies. Charon already leaves the function bodies of `anchor_lang` and `solana_program` out of the translation. The failures happen in the handler body, when Aeneas tracks the borrows of the types that the handler takes and holds.

The types can be made opaque with `--opaque 'anchor_lang::context::Context'` and `--opaque 'solana_program::account_info::AccountInfo'`. Two problems follow.

First, the handler can no longer read their fields. `ctx.accounts`, `a.owner` and `a.data` all fail with "Unexpected error", raised in `llbc/Substitute.ml`, line 242, because Aeneas does not know the fields of an opaque type. `Context` has no methods that return its fields, so every Anchor handler reads them directly.

Second, the nested borrows remain. An opaque type keeps its lifetime parameters, and Aeneas has to assume it holds borrows of each of them, so `Context<'a, 'b, 'c, 'info, T>` is still a nested borrow. These functions read no field of `Context`:

```rust
pub fn ctx_val_nofield(_ctx: Context<Approve>, n: u64) -> Result<()> {
    require!(n > 0, ProbeError::Stale);
    Ok(())
}

pub fn ctx_ref_nofield(_ctx: &Context<Approve>, n: u64) -> Result<()> {
    require!(n > 0, ProbeError::Stale);
    Ok(())
}

pub fn ctx_mut_nofield(_ctx: &mut Context<Approve>, n: u64) -> Result<()> {
    require!(n > 0, ProbeError::Stale);
    Ok(())
}
```

With `Context` transparent, all three fail, with the errors of shapes 1, 2 and 3. With `Context` opaque:

- `ctx_val_nofield` fails with "Unimplemented", raised in `symbolic/SymbolicToPureExpressions.ml`, line 1350.
- `ctx_mut_nofield` fails with "end_abs_aux: detected a loop in the chain of ids".
- Only `ctx_ref_nofield` translates.

## By program kind

### Anchor

Every handler fails because of `Context` (shapes 1 to 3).

There is a second failure that has nothing to do with borrows. The impls of `AccountSerialize` and `AccountDeserialize` that `#[account]` generates pull in `io::Error::new`, whose signature uses `dyn Error`. Aeneas reports "Dynamic trait types are not supported yet". Making the impls opaque removes it:

```
--opaque '{impl anchor_lang::AccountSerialize for _}'
--opaque '{impl anchor_lang::AccountDeserialize for _}'
--opaque '{impl borsh::de::BorshDeserialize for _}'
--opaque '{impl borsh::ser::BorshSerialize for _}'
```

A handler that takes `&mut Approve`, with `remaining_accounts` and `bumps` as separate parameters, avoids shapes 1 to 3.

### Native `solana_program`

Handlers fail where they compare the `key` or `owner` field of an `AccountInfo` with `==` or `!=` (shape 4). With those comparisons written as `*a.owner != *program_id`, they translate. Writes to the data and the lamports through `try_borrow_mut_data`, `try_borrow_mut_lamports` and the `RefCell` fields are lost.

### Pinocchio

`AccountView` in `solana-account-view` 2.1.0 holds a raw pointer and has no lifetime:

```rust
pub struct AccountView {
    raw: *mut RuntimeAccount,
}
```

So pinocchio handlers have no nested borrows. This handler translates:

```rust
pub fn handler_index(accounts: &mut [AccountView], data: &[u8]) -> Result<(), ProgramError> {
    if accounts.len() == 0 {
        return Err(ProgramError::NotEnoughAccountKeys);
    }
    let a = &mut accounts[0];
    if !a.is_signer() {
        return Err(ProgramError::MissingRequiredSignature);
    }
    let mut d = a.try_borrow_mut()?;
    if d.len() == 0 {
        return Err(ProgramError::InvalidAccountData);
    }
    d[0] = data[0];
    Ok(())
}
```

`try_borrow_mut` takes `&mut self` in 2.1.0, so the write comes back to the caller through its backward function and the Lean function returns the new `accounts`.

Manifest uses `pinocchio` 0.10.2 with `solana-account-view` 1.0.0. There, `try_borrow_mut` and `set_lamports` take `&self`. A handler in the style of manifest translates: it loads a struct of checked accounts from `&[AccountView]` with `next_account_info(iter)?`, owner and signer checks, then passes the accounts by reference to a function that borrows the data, branches on it, writes it and sets lamports. The writes to the data and the lamports are lost, because the methods take `&self`.

The only failure was a slice pattern:

```rust
let [a, ..] = accounts else {
    return Err(ProgramError::NotEnoughAccountKeys);
};
```

Error with `solana-account-view` 2.1.0: "Unsupported operation: &raw const (*accounts) with_metadata(read accounts.metadata)", raised in `interp/InterpExpressions.ml`, line 1497. With `pinocchio` 0.10.2: "Inconsistent projection". A length check and indexing translate:

```rust
if accounts.len() < 1 {
    return Err(ProgramError::NotEnoughAccountKeys);
}
let a = &accounts[0];
```
