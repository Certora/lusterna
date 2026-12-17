//! Fixture of `tests/stubbing.rs` for the `solana-rent` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-rent`, so
//! the Lean code builds only if `LusternaLib` defines every `solana_rent`
//! item that this crate uses, with the type that Aeneas expects.
//!
//! Note: This needs to be kept in sync with the solana_rent stub and the
//! corresponding Lean models in LusternaLib.

use solana_rent::Rent;

pub fn clone_rent(rent: &Rent) -> Rent {
    rent.clone()
}

pub fn same_rent(a: &Rent, b: &Rent) -> bool {
    a == b
}

pub fn default_rent() -> Rent {
    Rent::default()
}

pub fn is_rent_exempt(rent: &Rent, lamports: u64, data_len: usize) -> bool {
    lamports >= rent.minimum_balance(data_len)
}
