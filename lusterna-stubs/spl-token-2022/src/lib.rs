//! Stub of the `spl-token-2022` crate, versions 8.0.0 to 9.0.0, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `spl-token-2022`. The types are written out. The functions have no body,
//! and the Lean model gives them their meaning. The exception is the constant
//! that `declare_id!` defines, which rustc computes.
//!
//! # Items
//!
//! The stub has these items of `spl_token_2022`:
//!
//! - `ID`, `id` and `check_id`
//! - `state::Mint` with `Clone`, `Copy`, `Debug`, `Default` and `PartialEq`
//! - `state::Account` with `Clone`, `Copy`, `Debug`, `Default` and
//!   `PartialEq`, and with `is_frozen`, `is_native` and
//!   `is_owned_by_system_program_or_incinerator`
//! - `state::AccountState` with `Clone`, `Copy`, `Debug`, `Default` and
//!   `PartialEq`
//!
//! # Changes
//!
//! No item differs from `spl_token_2022` in more than its body.

pub mod state;

solana_pubkey::declare_id!("TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb");
