//! Stub of the `solana-msg` crate, versions 2.1 to 3.1, in the Charon build
//! of a target crate.
//!
//! Charon builds the target crate with this crate in place of `solana-msg`.
//!
//! # Items
//!
//! The stub has these items of `solana_msg`:
//!
//! - `msg!`
//!
//! # Changes
//!
//! These items differ from `solana_msg` in more than their bodies:
//!
//! - `msg!` does not evaluate its arguments.
//! - The features `alloc`, `default` and `std` exist in every version, where
//!   the real crate has `default` and `std` from 3.0 on and `alloc` from 3.1
//!   on.

#[macro_export]
macro_rules! msg {
    ($($arg:tt)*) => {};
}
