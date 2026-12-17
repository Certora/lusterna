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
//! - `msg!` evaluates its arguments and writes no log.
//! - The features `alloc`, `default` and `std` exist in every version, where
//!   the real crate has `default` and `std` from 3.0 on and `alloc` from 3.1
//!   on.

#[macro_export]
macro_rules! msg {
    ($fmt:expr $(, $($rest:tt)*)?) => {{
        let _ = $fmt;
        $crate::__msg_args!($($($rest)*)?);
    }};
}

/// Evaluates each argument of `msg!` after the format string. An argument is
/// an expression or `name = expression`.
#[doc(hidden)]
#[macro_export]
macro_rules! __msg_args {
    () => {};
    ($name:ident = $arg:expr $(, $($rest:tt)*)?) => {
        let _ = $arg;
        $crate::__msg_args!($($($rest)*)?);
    };
    ($arg:expr $(, $($rest:tt)*)?) => {
        let _ = $arg;
        $crate::__msg_args!($($($rest)*)?);
    };
}
