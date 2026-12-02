//! Stub of the `solana-program` crate, version 1.17, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program`. The types are written out. The functions have no body,
//! and the Lean model gives them their meaning. Only `Pubkey::new_from_array`
//! is implemented, because rustc runs it in the constant that `declare_id!`
//! defines.
//!
//! The stub has these items of `solana_program`:
//!
//! - `pubkey::Pubkey` with `new_from_array`, `to_bytes`,
//!   `find_program_address`, `create_program_address` and `AsRef<[u8]>`, and
//!   `pubkey::PubkeyError`
//! - `program_error::ProgramError`
//! - `entrypoint::ProgramResult`
//! - `clock::{Clock, Slot, Epoch, UnixTimestamp}`
//! - `sysvar::Sysvar`, implemented for `Clock`
//! - `declare_id!` and `msg!`

extern crate self as solana_program;

pub mod clock;
pub mod entrypoint;
pub mod log;
pub mod program_error;
pub mod pubkey;
pub mod sysvar;

pub use solana_sdk_macro::program_declare_id as declare_id;
