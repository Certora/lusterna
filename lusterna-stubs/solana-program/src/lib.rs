//! Stub of the `solana-program` crate, version 1.17, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program`. The types are written out. The functions have no body,
//! and the Lean model gives them their meaning. The exceptions are
//! `Pubkey::new_from_array`, which rustc runs in the constant that
//! `declare_id!` defines, and the impls of `Deref`, `DerefMut` and `AsRef`
//! that return a field or `self`.
//!
//! `AccountInfo` holds its lamports and its data as values, in the types
//! `account_info::Lamports` and `account_info::Data` of this crate. The
//! `try_borrow_*` methods return `account_info::Ref` and
//! `account_info::RefMut` of this crate, not those of `std::cell`.
//!
//! The stub has these items of `solana_program`:
//!
//! - `account_info::AccountInfo` with `lamports`, `data_len`,
//!   `data_is_empty`, `try_borrow_lamports`, `try_borrow_mut_lamports`,
//!   `try_borrow_data`, `try_borrow_mut_data`, `assign`, `realloc` and
//!   `AsRef<AccountInfo>`
//! - `pubkey::Pubkey` with `new_from_array`, `to_bytes`,
//!   `find_program_address`, `create_program_address` and `AsRef<[u8]>`, and
//!   `pubkey::PubkeyError`
//! - `program_error::ProgramError`
//! - `entrypoint::ProgramResult`
//! - `clock::{Clock, Slot, Epoch, UnixTimestamp}`
//! - `sysvar::Sysvar`, implemented for `Clock`
//! - `instruction::{AccountMeta, Instruction}`
//! - `program::{invoke, invoke_signed}`
//! - `system_program::{ID, check_id, id}`
//! - `declare_id!` and `msg!`

extern crate self as solana_program;

pub mod account_info;
pub mod clock;
pub mod entrypoint;
pub mod instruction;
pub mod log;
pub mod program;
pub mod program_error;
pub mod pubkey;
pub mod system_program;
pub mod sysvar;

pub use solana_sdk_macro::program_declare_id as declare_id;
