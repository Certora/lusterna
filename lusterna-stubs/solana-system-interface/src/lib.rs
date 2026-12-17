//! Stub of the `solana-system-interface` crate, version 1, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-system-interface`. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_system_interface`:
//!
//! - `MAX_PERMITTED_DATA_LENGTH` and
//!   `MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION`
//! - `program::{ID, id, check_id}`
//! - `instruction::{create_account, assign, transfer, allocate}`
//!
//! # Changes
//!
//! These items differ from `solana_system_interface` in more than their
//! bodies:
//!
//! - The functions of `instruction` exist without the feature `bincode`.

pub mod instruction;

pub const MAX_PERMITTED_DATA_LENGTH: u64 = 10 * 1024 * 1024;

pub const MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION: i64 =
    MAX_PERMITTED_DATA_LENGTH as i64 * 2;

pub mod program {
    solana_pubkey::declare_id!("11111111111111111111111111111111");
}
