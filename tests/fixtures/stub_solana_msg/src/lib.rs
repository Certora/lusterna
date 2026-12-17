//! Fixture of `tests/stubbing.rs` for the `solana-msg` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-msg`, so
//! the Lean code builds only if a function that calls `msg!` translates with
//! no `solana_msg` item in it.
//!
//! Note: This needs to be kept in sync with the solana_msg stub.

use solana_msg::msg;

pub fn log_transfer(amount: u64) -> u64 {
    msg!("transfer");
    msg!("amount: {}", amount);
    amount
}

/// Calls `msg!` with an argument that panics if `divisor` is 0, as a
/// positional and as a named argument.
pub fn log_share(amount: u64, divisor: u64) -> u64 {
    msg!("share: {}", amount / divisor);
    msg!("share: {share}, of {}", amount, share = amount / divisor,);
    amount
}
