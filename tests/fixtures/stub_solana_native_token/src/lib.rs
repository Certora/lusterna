//! Fixture of `tests/stubbing.rs` for the `solana-native-token` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of
//! `solana-native-token` and deletes the types of the stub from `Types.lean`,
//! so the Lean code builds only if `LusternaLib` defines every
//! `solana_native_token` item that this crate uses, with the type that Aeneas
//! expects.
//!
//! Note: This needs to be kept in sync with the solana_native_token stub and
//! the corresponding Lean models in LusternaLib.

use solana_native_token::{sol_str_to_lamports, Sol, LAMPORTS_PER_SOL};

pub fn whole_sol(lamports: u64) -> u64 {
    lamports / LAMPORTS_PER_SOL
}

pub fn parse_lamports(sol: &str) -> Option<u64> {
    sol_str_to_lamports(sol)
}

pub fn sol(lamports: u64) -> Sol {
    Sol(lamports)
}

pub fn lamports(sol: &Sol) -> u64 {
    sol.0
}
