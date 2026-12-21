//! Fixture of `tests/stubbing.rs` for the `solana-program` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-program`
//! and deletes the types of the stub from `Types.lean`, so the Lean code builds
//! only if `LusternaLib` defines every `solana_program` item that this crate
//! uses, with the type that Aeneas expects. `lean/FunsExternal.lean` and
//! `lean/TypesExternal.lean` declare the borsh impls of `Pubkey` and the
//! items of the real `borsh` crates and of `std::io` that this crate uses.
//!
//! Each module except `processor` has the name of a module of the stub and
//! uses the items of that module. `processor` uses them together, as a
//! program does.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each struct that is in `transparent` of
//! `lusterna-stubs/stubs.toml` with a struct literal, and matches each enum
//! on all variants without a wildcard arm. A field or a variant that
//! `LusternaLib` lacks, has in addition or has with another type then fails
//! the Lean build. A new type in `transparent` needs such a function here.
//!
//! Note: This needs to be kept in sync with the solana_program stub and the
//! corresponding Lean models in LusternaLib.
//!
//! Setup first builds the crate against the real `solana-program`. Code that
//! compiles only against the stub is behind `#[cfg(feature = "lusterna")]`,
//! the feature that setup adds and that only `extract.sh` enables.

pub mod account_info;
pub mod clock;
pub mod entrypoint;
pub mod instruction;
pub mod log;
pub mod processor;
pub mod program;
pub mod program_error;
pub mod pubkey;
pub mod rent;
pub mod system_instruction;
pub mod system_program;
pub mod sysvar;

solana_program::declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");
