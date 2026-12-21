//! Stub of the `spl-token` crate, versions 5.0.0 to 8.0.0, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of `spl-token`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning. The exception is the constant that `declare_id!`
//! defines, which rustc computes.
//!
//! # Items
//!
//! The stub has these items of `spl_token`:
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
//! These items differ from `spl_token` in more than their bodies:
//!
//! - `Pubkey` and `COption` in the types are those of the `solana-pubkey` and
//!   `solana-program-option` stubs in every version. The real crate takes
//!   them from `solana-program` before 8.0.0. They are the same types from
//!   `solana-program` 2.1 on. A program on 5.0.0 that locks `solana-program`
//!   1.18 does not compile against the stub.

pub mod state;

solana_pubkey::declare_id!("TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA");
