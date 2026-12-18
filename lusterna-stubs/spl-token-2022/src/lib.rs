//! Stub of the `spl-token-2022` crate, versions 4.0.0 to 9.0.0, in the Charon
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
//! These items differ from `spl_token_2022` in more than their bodies:
//!
//! - `Pubkey` and `COption` in the types are those of the `solana-pubkey` and
//!   `solana-program-option` stubs in every version. The real crate takes
//!   them from `solana-program` before 8.0.0. They are the same types from
//!   `solana-program` 2.1 on.
//! - The features `confidential-hook` and `token-group` exist in every
//!   version, where the real crate has them only in 4.0.0.

pub mod state;

solana_pubkey::declare_id!("TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb");
