//! Stub of the `solana-program-entrypoint` crate, versions 2.1 to 2.3, in
//! the Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program-entrypoint`.
//!
//! # Items
//!
//! The stub has these items of `solana_program_entrypoint`:
//!
//! - `entrypoint!`
//! - `ProgramResult`
//! - `HEAP_START_ADDRESS` and `HEAP_LENGTH`
//!
//! # Changes
//!
//! These items differ from `solana_program_entrypoint` in more than their
//! bodies:
//!
//! - `entrypoint!` expands to nothing.

pub use solana_program_error::ProgramResult;

pub const HEAP_START_ADDRESS: u64 = 0x300000000;

pub const HEAP_LENGTH: usize = 32 * 1024;

#[macro_export]
macro_rules! entrypoint {
    ($process_instruction:ident) => {};
}
