//! Stub of the `anchor-spl` crate, version 0.32, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of `anchor-spl`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! This crate depends on the `anchor-lang` stub of
//! `lusterna-stubs/anchor/anchor-lang-0.32` and on the `spl-token` and
//! `spl-token-2022` stubs.
//!
//! # Items
//!
//! The stub has these items of `anchor_spl`:
//!
//! - `token::{spl_token, ID}`, re-exported from the `spl-token` stub
//! - `token::{TokenAccount, Mint}`, each with `LEN`, `Clone`, `Copy`,
//!   `Debug`, `Default`, `PartialEq`, `AccountSerialize`,
//!   `AccountDeserialize`, `Owner`, and `Deref` to the type of the same name
//!   in `spl_token::state`
//! - `token::Token`, with `Clone` and `Id`
//! - the CPIs `token::{transfer, transfer_checked, mint_to, burn}`, with
//!   their accounts structs and the `ToAccountMetas` and `ToAccountInfos`
//!   impls of these structs
//! - `token_2022::{spl_token_2022, ID}`, re-exported from the
//!   `spl-token-2022` stub
//! - `token_2022::Token2022`, with `Clone` and `Id`
//! - the CPIs `token_2022::{transfer, transfer_checked, mint_to, burn}`,
//!   with their accounts structs and the `ToAccountMetas` and
//!   `ToAccountInfos` impls of these structs
//! - `token_interface::{TokenAccount, Mint}`, each with `Clone`, `Copy`,
//!   `Debug`, `Default`, `PartialEq`, `AccountSerialize`,
//!   `AccountDeserialize`, `Owners`, and `Deref` to the type of the same
//!   name in `spl_token_2022::state`
//! - `token_interface::TokenInterface`, with `Clone` and `Ids`
//! - `token_interface` re-exports every item of `token_2022`
//!
//! # Changes
//!
//! These items differ from `anchor_spl` in more than their bodies:
//!
//! - The `spl-token` and `spl-token-2022` stubs are dependencies with every
//!   set of features, where the real crate depends on `spl-token` only with
//!   the feature `token`, and on `spl-token-2022` only with the feature
//!   `token_2022` or `token_2022_extensions`. A program that turns these off
//!   still needs both crates in its `Cargo.lock`.
//! - `AccountDeserialize` has no methods in the `anchor-lang` stub, so
//!   `TokenAccount` and `Mint` of `token` and of `token_interface` have no
//!   `try_deserialize_unchecked`.
//! - `LEN` of `token::TokenAccount` and of `token::Mint` is written as a
//!   number, where the real crate takes it from the `Pack` impl of the
//!   `spl_token::state` type.

#[cfg(feature = "token")]
pub mod token;

#[cfg(feature = "token_2022")]
pub mod token_2022;

#[cfg(feature = "token_2022")]
pub mod token_interface;
