//! Stub of the `anchor-spl` crate, version 0.32, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of `anchor-spl`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! This crate depends on the `anchor-lang` stub of
//! `lusterna-stubs/anchor/anchor-lang-0.32` and on the `spl-token-2022`
//! stub.
//!
//! # Items
//!
//! The stub has these items of `anchor_spl`:
//!
//! - `token_2022::{spl_token_2022, ID}`, re-exported from the
//!   `spl-token-2022` stub
//! - `token_2022::Token2022`, with `Clone` and `Id`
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
//! - The `spl-token-2022` stub is a dependency with every set of features,
//!   where the real crate depends on `spl-token-2022` only with the feature
//!   `token_2022` or `token_2022_extensions`. A program that turns both off
//!   still needs `spl-token-2022` in its `Cargo.lock`.
//! - `AccountDeserialize` has no methods in the `anchor-lang` stub, so
//!   `TokenAccount` and `Mint` have no `try_deserialize_unchecked`.

#[cfg(feature = "token_2022")]
pub mod token_2022;

#[cfg(feature = "token_2022")]
pub mod token_interface;
