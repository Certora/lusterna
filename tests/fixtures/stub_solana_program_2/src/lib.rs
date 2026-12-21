//! Fixture of `tests/stubbing.rs` for the `solana-program` stub for 2.2 up
//! to 2.3 in `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stubs in place of `solana-program`
//! and of the `solana-*` crates that it re-exports, so the Lean code builds
//! only if `LusternaLib` defines every item that this crate uses, with the
//! type that Aeneas expects.
//!
//! `program` calls the functions of `solana_program::program`. `reexports`
//! uses the items of the other stubs through the paths of `solana_program`.
//! `processor` is the program of the `stub_solana_program` fixture, with no
//! change. `address_lookup_table` reads a lookup table through the path of
//! `solana_program`: it compiles only if the stub turns on the features
//! `bincode` and `bytemuck` of `solana-address-lookup-table-interface`, which
//! need the `serde` and `bytemuck` impls of the `solana-pubkey` stub and
//! `InstructionError` and `new_with_bincode` of the `solana-instruction`
//! stub. `lean/FunsExternal.lean` declares the functions of that crate and of
//! `alloc` that the module uses.
//!
//! Note: This needs to be kept in sync with the solana_program stub and the
//! corresponding Lean models in LusternaLib.

#![allow(deprecated)]

pub mod address_lookup_table;
pub mod processor;
pub mod program;
pub mod reexports;
