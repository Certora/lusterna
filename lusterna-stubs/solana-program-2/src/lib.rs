//! Stub of the `solana-program` crate, versions 2.2 to 2.3, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program`. As the real crate does, it re-exports the items of the
//! `solana-*` crates that define them, here from the stubs of those crates.
//! It defines no item itself, so it has no Lean model of its own.
//! `address_lookup_table` re-exports the real
//! `solana-address-lookup-table-interface` crate, which has no stub.
//!
//! # Items
//!
//! The stub has these items of `solana_program`:
//!
//! - `account_info`, `clock`, `entrypoint`, `native_token`,
//!   `program_option`, `pubkey` and `rent`: the stubs of
//!   `solana_account_info`, `solana_clock`, `solana_program_entrypoint`,
//!   `solana_native_token`, `solana_program_option`, `solana_pubkey` and
//!   `solana_rent`
//! - `address_lookup_table::{error, instruction, program, state}`: the
//!   modules of `solana_address_lookup_table_interface` with its features
//!   `bincode` and `bytemuck`
//! - `hash::{Hash, ParseHashError, HASH_BYTES, extend_and_hash, hash, hashv,
//!   Hasher}`
//! - `instruction::{AccountMeta, Instruction}`
//! - `program_error::ProgramError`
//! - `program::{invoke, invoke_unchecked, invoke_signed,
//!   invoke_signed_unchecked, MAX_RETURN_DATA, set_return_data,
//!   get_return_data}`
//! - `system_instruction::{create_account, assign, transfer, allocate,
//!   MAX_PERMITTED_DATA_LENGTH,
//!   MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION}`
//! - `{ID, id, check_id}` of `system_program`, `bpf_loader`,
//!   `bpf_loader_deprecated`, `bpf_loader_upgradeable`, `ed25519_program`,
//!   `incinerator`, `secp256k1_program` and `sysvar`
//! - `sysvar::{Sysvar, clock, rent}`
//! - `declare_id!`, `pubkey!`, `entrypoint!` and `msg!`, also as `log::msg`
//!
//! # Changes
//!
//! These items differ from `solana_program` in more than their bodies:
//!
//! - The functions of `program` are those of `solana_cpi`, where the real
//!   crate defines its own with the same names and signatures. Their Lean
//!   names are then those of `solana_cpi`, and not those of the functions of
//!   the `solana-program` 1.x stub, which have another type.
//!
//! The items that come from the stub of another crate differ as that stub
//! says.

pub mod address_lookup_table;
pub mod bpf_loader;
pub mod bpf_loader_deprecated;
pub mod bpf_loader_upgradeable;
pub mod ed25519_program;
pub mod hash;
pub mod incinerator;
pub mod instruction;
pub mod log;
pub mod program;
pub mod program_error;
pub mod secp256k1_program;
pub mod system_instruction;
pub mod system_program;
pub mod sysvar;

pub use solana_pubkey::{declare_id, pubkey};
pub use {
    solana_account_info as account_info, solana_clock as clock,
    solana_msg::msg,
    solana_native_token as native_token,
    solana_program_entrypoint::{self as entrypoint, entrypoint},
    solana_program_option as program_option, solana_pubkey as pubkey, solana_rent as rent,
};
