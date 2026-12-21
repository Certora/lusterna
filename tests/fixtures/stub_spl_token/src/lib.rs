//! Fixture of `tests/stubbing.rs` for the `spl-token` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `spl-token`
//! and deletes the types of the stub from `Types.lean`, so the Lean code
//! builds only if `LusternaLib` defines every `spl_token` item that this
//! crate uses, with the type that Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each struct that is in `transparent` of
//! `lusterna-stubs/stubs.toml` with a struct literal, and matches each enum
//! on all variants without a wildcard arm. A new type in `transparent` needs
//! such a function here.
//!
//! Each module has the path of a module of the stub and uses the items of
//! that module. This file uses the items that the stub defines in its
//! `lib.rs`.
//!
//! Note: This needs to be kept in sync with the spl_token stub and the
//! corresponding Lean models in LusternaLib.

use solana_pubkey::Pubkey;

pub mod state;

/// The program id, from `ID` and from `id`.
pub fn program_ids() -> (Pubkey, Pubkey) {
    (spl_token::ID, spl_token::id())
}

pub fn is_token_program(key: &Pubkey) -> bool {
    spl_token::check_id(key)
}
