//! Stub of the `solana-program` crate, versions 1.17.3 to 1.18, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program`. The types are written out. The functions have no body,
//! and the Lean model gives them their meaning. The exceptions are
//! `Pubkey::new_from_array` and `Pubkey::to_bytes`, which rustc runs in the
//! constants that call them, such as the one that `declare_id!` defines.
//!
//! # Items
//!
//! The stub has these items of `solana_program`:
//!
//! - `account_info::AccountInfo` with `lamports`, `data_len`,
//!   `data_is_empty`, `try_borrow_lamports`, `try_borrow_mut_lamports`,
//!   `try_borrow_data`, `try_borrow_mut_data`, `assign`, `realloc`,
//!   `AsRef<AccountInfo>` and `Debug`, and `account_info::next_account_info`
//! - `pubkey::Pubkey` with `new_from_array`, `to_bytes`,
//!   `find_program_address`, `try_find_program_address`,
//!   `create_program_address`, `From<[u8; 32]>`, `FromStr`, `AsRef<[u8]>`
//!   and the impls of `BorshSerialize` and `BorshDeserialize` of `borsh`
//!   0.9, of `borsh` 0.10 and, from 1.18, of `borsh` 1, and
//!   `pubkey::{PubkeyError, ParsePubkeyError}`
//! - `program_error::ProgramError` with `From<PubkeyError>`
//! - `entrypoint::ProgramResult`
//! - `clock::{Clock, Slot, Epoch, UnixTimestamp}`
//! - `rent::Rent` with `minimum_balance`
//! - `sysvar::Sysvar`, implemented for `Clock` and `Rent`
//! - `instruction::{AccountMeta, Instruction}`, with `AccountMeta::new` and
//!   `AccountMeta::new_readonly`
//! - `program::{invoke, invoke_signed}`
//! - `system_instruction::{create_account, assign, transfer, allocate}`
//! - `system_program::{ID, check_id, id}`
//! - `declare_id!`, `pubkey!`, `entrypoint!` and `msg!`
//!
//! # Changes
//!
//! These items differ from `solana_program` in more than their bodies:
//!
//! - `AccountInfo` holds its lamports and its data as values, in the types
//!   `account_info::Lamports` and `account_info::Data` of this crate, not as
//!   `&mut u64` and `&mut [u8]`. So `AccountInfo<'a>` is covariant in `'a`,
//!   where the real one is invariant, and the stub accepts some programs
//!   that do not compile against `solana_program`.
//! - The `try_borrow_*` methods of `AccountInfo` return `account_info::Ref`
//!   and `account_info::RefMut` of this crate, not those of `std::cell`.
//! - `Sysvar` has no supertraits and no methods other than `get`.
//! - `Rent` has no public fields.
//! - `msg!` evaluates its arguments and writes no log.
//! - `entrypoint!` expands to nothing.

// `declare_id!` expands to paths starting with `::solana_program`. This makes
// them resolve inside this crate.
extern crate self as solana_program;

pub mod account_info;
pub mod clock;
pub mod entrypoint;
pub mod instruction;
pub mod log;
pub mod program;
pub mod program_error;
pub mod pubkey;
pub mod rent;
pub mod system_instruction;
pub mod system_program;
pub mod sysvar;

pub use solana_sdk_macro::program_declare_id as declare_id;
pub use solana_sdk_macro::program_pubkey as pubkey;
