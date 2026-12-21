# Stubbing

Lusterna by default replaces some dependencies of the targeted crate with a stub implementation. Stubs are necessary for dependencies that Charon or Aeneas fail on, but that cannot be made fully opaque (e.g. because the translation of types fails).

At runtime, during the *Translate* (and only there), Lusterna swaps the original dependency out for the stub using a cargo patch. Therefore, a stub has two requirements:

- The crate name and the version (declare in the stubs Cargo.toml) must align the crate name and version declared as the dependency.
- The stub must have the same public interface, including module hierarchy, as the original crate.

A stub must not be complete (i.e. some functions or types might be missing) but then Lusterna will fail on a crate with a stubbed dependency that uses the missing item.

By default, all items of a stub are kept opaque during translation. Stubs can themselves implement logic, but it is preferred to instead provide Lean models of the stubbed crate directly (see below in [Lean Models](#lean-models)).
If the stub itself must implement a functions that should survives translation, it must be made transparent (see [Stub Declaration](#stub-declarations)).
Note that either way, a stub can introduce unsoundness into the whole system. If a stub implements logic or supplies a lean model that is inconsistent with stubbed dependency, any theorem about that item will inherit this inconsistency.

Lusterna currently has stubs for

- `solana_program`: reason why its stubbed
- `fixed`: reason why its stubbed
- `uint`: reason why its stubbed

## Stub Declarations

Stubs must live this directory (one crate per stub) and must additionally be declared in [`stubs.toml`](stubs.toml), otherwise Lusterna will not find and apply it at runtime. The declaration

## Lean Models

A Lean model does not have to match the stubbed item exactly: it can leave out detail that no property needs, and sometimes it has to, because Aeneas cannot express what the item does. [Preferred Model Behavior](#preferred-model-behavior) says how a model should differ.

### Preferred Model Behavior

A model that does not reproduce the stubbed item exactly must overapproximate it: whatever the real item can return, including an error or a panic, the model can return as well. A result that the model cannot determine is an `opaque` value, so a theorem holds for every possible result, and a theorem that needs a specific one states it as a hypothesis. A model must never underapproximate, for example by always succeeding where the real item can fail, because theorems would then assume the missing case away without saying so.

There are two exceptions, both for interior mutability (`RefCell`), which the pure functions that Aeneas produces cannot express:

- A write through a shared reference is dropped. Such a model uses the axiom `LusternaLib.refMutWriteDropped`, and the *Prove* stage reports every theorem that depends on it.
- A borrow always succeeds, because the models do not track which `RefCell` is borrowed.

## Testing Stubs

## Limitations

The stubs cover Solana programs written with `solana-program` or Anchor. The limitations below hold for all stubs together. [Stub Details](#stub-details) has the list for each crate.

### Programs Without a Stub

A crate that depends on one of the following fails in the *Translate* stage:

- `pinocchio`.
- `solana-program` before 1.17.3, 2.0, 2.1, or 3.0 and later, and the split `solana-*` crates of 3.0 and later.
- `anchor-lang` before 0.29 or after 0.32.
- `anchor-spl` before 0.32.
- `spl-token` before 5.0.0 or from 9.0.0 on, and `spl-token-2022` before 4.0.0 or from 10.0.0 on.
- An item of a stubbed crate that [Stub Details](#stub-details) lists as not stubbed.

### Code That Does Not Translate

A crate with one of the following fails in the *Translate* stage:

- A call to a `serde` or `bincode` function.
- A hand-written impl of `AccountSerialize` or `AccountDeserialize` that defines `try_serialize`, `try_deserialize` or `try_deserialize_unchecked`, or a call to one of them through a type parameter. A call on a type with `#[account]` translates.
- A generic type with `#[derive(BorshDeserialize)]` or `#[derive(AnchorDeserialize)]`, when a translated function deserializes it.
- A generic type with a hand-written impl of `BorshDeserialize` or `AnchorDeserialize` that does not define `deserialize`, when a translated function deserializes it.
- A type with `#[derive(BorshSerialize)]` or `#[derive(BorshDeserialize)]` of `borsh` 0.10, when the verification scope is the whole crate or the module of the type and no translated function serializes or deserializes it. The Anchor derives do not have this limitation.
- `anchor-lang` 0.29 or 0.30 with `borsh` 0.9 in the `Cargo.lock` of the crate.

### Behavior Outside the Models

A theorem about a crate that uses the stubs does not cover the following:

- The program entrypoint, the decoding of the instruction data and the dispatch to the instruction handler. The verification scope starts at the instruction handlers or below them.
- The account constraints of `#[derive(Accounts)]`. A handler is verified without them, and a theorem that needs a constraint states it as a hypothesis.
- The loading of the accounts before a handler runs and the write of the account data after it returns.
- The effect of a cross-program invocation. Its result is an unknown value and the accounts stay as they were, also for the token instructions of `anchor-spl`.
- A write to account data or lamports through a `RefCell` borrow, see [Preferred Model Behavior](#preferred-model-behavior).
- Serialized data: `borsh` has no Lean models, so the result of every `borsh` function is an unknown value.
- The value of a hash or of a program derived address: the models compute both with an unspecified hash function.
- Logs, events and the text of errors: `msg!`, `emit!` and `emit_cpi!` write nothing, and the Anchor error types hold no name and no message.
- `Display` and `Debug` impls.

## Stub Details

### Anchor

`anchor-lang` has three stub crates, all in [`anchor/`](anchor):

- [`anchor/anchor-lang`](anchor/anchor-lang) for 0.29 and 0.30, on top of the `solana-program` 1.x stub.
- [`anchor/anchor-lang-0.31`](anchor/anchor-lang-0.31) for 0.31, on top of the `solana-program` 2.x stub.
- [`anchor/anchor-lang-0.32`](anchor/anchor-lang-0.32) for 0.32, on top of the stubs of the split `solana-*` crates. It uses the Lean models of 0.31.

`AnchorSerialize` and `AnchorDeserialize` are the traits of the real `borsh` crate, and `prelude::borsh` is the real `borsh` crate. Their derives are those of the `anchor-derive-serde` stub, which emits the impls of the real derives without the `where` clauses on types that name no type parameter: Aeneas does not translate an impl with such a clause unless a function uses the impl. `borsh` has no Lean models yet. Lean models for `borsh` are planned. Until then, the translation of a crate declares each `borsh` function it uses as an axiom, and also `From<std::io::Error> for Error` and the `borsh` impls of `Pubkey`.

`#[derive(InitSpace)]` is the derive of the real `anchor-derive-space` crate.

The `anchor-attribute-*` and `anchor-derive-*` stubs are shared by all four versions.

The crate doc comment in the `lib.rs` of each stub lists the stubbed items under `# Items`, and the items that differ from the real crate in more than their body under `# Changes`.

The following parts of `anchor-lang` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The methods of `AccountSerialize` and `AccountDeserialize`: a type with `#[account]` has `try_serialize`, `try_deserialize` and `try_deserialize_unchecked` as its own functions.
- The trait `Event`.
- `declare_program!` (from 0.30) and the `#[interface]` attribute.
- `ProgramData` and `UpgradeableLoaderState`.
- `LazyAccount` and `#[derive(Lazy)]` (from 0.31).
- In 0.29 and 0.30, a `Cargo.lock` with `anchor-lang` on `borsh` 0.9: the stub is built on `borsh` 0.10.
- A function that is generic over `T: InstructionData` and serializes a `T`: `InstructionData` has no supertrait `AnchorSerialize`.
- In 0.32, the modules `feature`, `program_memory`, `program_option`, `program_pack` and `bpf_loader_upgradeable` of `anchor_lang::solana_program`, `log::sol_log`, `log::sol_log_data`, `instruction::get_stack_height`, and every module of `sysvar` except `clock` and `rent`.

### anchor-spl

[`anchor/anchor-spl-0.32`](anchor/anchor-spl-0.32) covers 0.32, on top of the `anchor-lang` 0.32 stub and the `spl-token` and `spl-token-2022` stubs. The versions before 0.32 have no stub.

The following parts of `anchor-spl` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The modules `associated_token`, `governance`, `memo`, `metadata`, `mint`, `stake` and `token_2022_extensions`.
- The functions of `token` and of `token_2022` other than `transfer`, `transfer_checked`, `mint_to` and `burn`, with their accounts structs, and the module `token::accessor`.
- `token_interface::{ExtensionsVec, find_mint_account_size, get_mint_extension_data}`.
- `try_deserialize` and `try_deserialize_unchecked` of `TokenAccount` and `Mint`, in `token` and in `token_interface`.
- A build without the default feature `token`, or without both `token_2022` and `token_2022_extensions`: the stub needs `spl-token` and `spl-token-2022` in the `Cargo.lock`.

### solana-instruction

[`solana-instruction`](solana-instruction) covers 2.1.0 to 2.3.3.

`Instruction::new_with_bincode`, behind the feature `bincode`, and the `serde` impls, behind the feature `serde`, are there for the dependencies of a crate that need them. A crate that calls them itself fails in the *Translate* stage: the Lean code that Aeneas writes for the traits of `serde` does not build.

The following parts of `solana-instruction` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- `Instruction::new_with_borsh` and `Instruction::new_with_bytes`.
- `ProcessedSiblingInstruction`, `BorrowedAccountMeta`, `BorrowedInstruction`, `TRANSACTION_LEVEL_STACK_HEIGHT` and the module `syscalls`.
- In `error`: the `u64` constants, `LamportsError`, and the impls `Display`, `Error`, `From<T: ToPrimitive>` and `From<LamportsError>` of `InstructionError`.
- The derives behind the feature `frozen-abi`.

### solana-invoke

[`solana-invoke`](solana-invoke) covers 0.4.0, the only version built on the split `solana-*` 2.x crates, and stubs every public function of it. The versions 0.1.0 and 0.2.0 depend on `solana-program` 1.18, and 0.3.0, 0.5.0 and 0.5.1 on the split crates of 3.x; they have no stub.

### solana-program

[`solana-program`](solana-program) covers 1.17.3 to 1.18. `Pubkey` has the impls of `BorshSerialize` and `BorshDeserialize` of `borsh` 0.9, of `borsh` 0.10 and, from 1.18, of `borsh` 1. They have no Lean model, as in the `solana-pubkey` stub. The `BorshSchema` impls of `Pubkey` are not stubbed.

[`solana-program-2`](solana-program-2) covers 2.2.0 to 2.3.0. It re-exports the stubs of the `solana-*` crates under the paths of `solana_program`, and the real `solana-address-lookup-table-interface` as `address_lookup_table`.

The following parts of `solana-program` 2.x are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- `address_lookup_table::AddressLookupTableAccount`.
- The modules `compute_units`, `config`, `entrypoint_deprecated`, `epoch_schedule`, `epoch_stake`, `lamports`, `loader_upgradeable_instruction`, `loader_v4`, `loader_v4_instruction`, `nonce`, `program_utils`, `sdk_ids`, `slot_hashes`, `slot_history`, `stake`, `stake_history`, `syscalls` and `wasm`.
- The re-exported crates `big_mod_exp`, `blake3`, `borsh`, `borsh0_10`, `borsh1`, `decode_error`, `epoch_rewards`, `feature`, `fee_calculator`, `keccak`, `last_restart_slot`, `loader_instruction`, `message`, `program_memory`, `program_pack`, `sanitize`, `secp256k1_recover`, `serde_varint`, `serialize_utils`, `short_vec`, `stable_layout`, `program_stubs` and `vote`.
- The macros `declare_deprecated_id!`, `declare_sysvar_id!`, `declare_deprecated_sysvar_id!`, `impl_sysvar_get!` and `unchecked_div_by_const!`, and `account_info::debug_account_data`.
- In a module that the stub has, every item that the stub's crate documentation does not list under `# Items`.

### solana-program-entrypoint

[`solana-program-entrypoint`](solana-program-entrypoint) covers 2.1.0 to 2.3.0.

The following parts of `solana-program-entrypoint` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The macros `entrypoint_no_alloc!`, `custom_heap_default!` and `custom_panic_default!`.
- `BumpAllocator`, `ProcessInstruction`, `deserialize` and `deserialize_into`.
- The constants `SUCCESS`, `NON_DUP_MARKER`, `BPF_ALIGN_OF_U128` and `MAX_PERMITTED_DATA_INCREASE`.

### solana-program-option

[`solana-program-option`](solana-program-option) covers 0.0.2 to 3.1.0. It is stubbed because the token account and mint types of the SPL stubs have `COption` fields, and a Lean model in `LusternaLib` can only name types of stub crates.

The following parts of `solana-program-option` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The methods of `COption` that take a closure, such as `map` and `and_then`.
- The methods of `COption` with a reference inside a `COption` or a returned reference: `as_ref`, `as_mut`, `as_deref`, `as_deref_mut`, `copied`, `cloned` and `get_or_insert`, and the two `From` impls for `COption<&T>` and `COption<&mut T>`.
- The `PartialOrd`, `Ord` and `Hash` impls of `COption`.

### solana-pubkey

[`solana-pubkey`](solana-pubkey) covers 2.1.0 to 2.4.0.

The borsh impls of `Pubkey`, behind the feature `borsh`, have no Lean model: `LusternaLib` cannot name `std::io::Write`, `std::io::Read` and `std::io::Error`. The *Translate* stage declares them as axioms, as it does for the functions of `borsh` itself. The `serde` impls, behind the feature `serde`, are there for the dependencies of a crate that need them. A crate that calls them itself fails in the *Translate* stage: the Lean code that Aeneas writes for the traits of `serde` does not build.

The following parts of `solana-pubkey` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The methods `new_unique`, `create_with_seed`, `as_array`, `is_on_curve` and `log` of `Pubkey`.
- The impls `TryFrom<&[u8]>`, `TryFrom<Vec<u8>>`, `TryFrom<&str>`, `From<&Pubkey>`, `AsMut<[u8]>`, `Display` and `Sanitize` of `Pubkey`.
- The `BorshSchema` impls behind the feature `borsh`.
- The impls `From<u64>`, `ToPrimitive`, `FromPrimitive`, `DecodeError`, `Display` and `Error` of `PubkeyError` and `ParsePubkeyError`, and `From<Infallible>` of `ParsePubkeyError`.
- `declare_deprecated_id!`, `bytes_are_curve_point`, `new_rand`, the constants `PUBKEY_BYTES`, `MAX_SEED_LEN` and `MAX_SEEDS`, and the module `syscalls`.

### spl-token

[`spl-token`](spl-token) covers 5.0.0 to 8.0.0. The versions up to 4.0.3 depend on `solana-program` 1.x, and 9.0.0 re-exports the types from `spl-token-interface`; they have no stub. A crate on 5.0.0 to 7.0.0 must lock `solana-program` 2.2 or later, the versions the `solana-program` stub covers.

The stub has the program id and `state::{Mint, Account, AccountState}`. The following parts of `spl-token` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The `Pack`, `IsInitialized` and `GenericTokenAccount` impls of `Mint` and `Account`, and the conversion from `u8` to `AccountState`.
- `state::Multisig`.
- Every module other than `state`, among them `instruction`, `error` and `native_mint`.

### spl-token-2022

[`spl-token-2022`](spl-token-2022) covers 4.0.0 to 9.0.0. The versions up to 3.0.5 depend on `solana-program` 1.x, and the versions from 10.0.0 on re-export the types from `spl-token-2022-interface`; they have no stub. A crate on 4.0.0 to 7.0.0 must lock `solana-program` 2.2 or later, the versions the `solana-program` stub covers.

The stub has the program id and `state::{Mint, Account, AccountState}`. The following parts of `spl-token-2022` are not stubbed. A crate that uses one of them fails in the *Translate* stage, when Cargo builds it against the stub:

- The `Pack`, `IsInitialized`, `GenericTokenAccount` and `PackedSizeOf` impls of `Mint` and `Account`, and the conversions between `AccountState` and `u8`.
- `state::Multisig`.
- Every module other than `state`, among them `instruction`, `extension`, `error` and `native_mint`.
