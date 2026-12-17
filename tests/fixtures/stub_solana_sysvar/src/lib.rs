//! Fixture of `tests/stubbing.rs` for the `solana-sysvar` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stubs in place of `solana-sysvar`,
//! `solana-clock`, `solana-rent` and `solana-program-error`, so the Lean code
//! builds only if `LusternaLib` defines every `solana_sysvar` item that this
//! crate uses, with the type that Aeneas expects.
//!
//! Note: This needs to be kept in sync with the solana_sysvar stub and the
//! corresponding Lean models in LusternaLib.

use solana_program_error::ProgramError;
use solana_sysvar::Sysvar;

pub mod clock;
pub mod rent;

pub fn get<T: Sysvar>() -> Result<T, ProgramError> {
    T::get()
}
