//! Stub of the `anchor-lang` crate, version 0.32, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of `anchor-lang`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! The stub of 0.29 and 0.30 is `lusterna-stubs/anchor/anchor-lang`, that of
//! 0.31 is `lusterna-stubs/anchor/anchor-lang-0.31`. This crate depends on
//! the stubs of the split `solana-*` crates and not on a `solana-program`
//! stub, as the real crate does.
//!
//! # Items
//!
//! The stub has these items of `anchor_lang`:
//!
//! - `Result`, and the traits `Accounts`, `AccountsExit`, `Bumps`, `Id`,
//!   `Ids`, `Key`, `ToAccountInfo`, `ToAccountInfos` and `ToAccountMetas`
//! - the traits `AccountSerialize`, `AccountDeserialize`, `Owner`, `Owners`,
//!   `Discriminator`, `ZeroCopy` and `InstructionData`
//! - `AnchorSerialize` and `AnchorDeserialize`, the traits `BorshSerialize`
//!   and `BorshDeserialize` of the real `borsh` crate, with the derives of
//!   the `anchor-derive-serde` stub
//! - the trait `Lamports` with `get_lamports`, `add_lamports` and
//!   `sub_lamports`, for every `AsRef<AccountInfo>` type
//! - the trait `Space` with `INIT_SPACE`, with `#[derive(InitSpace)]` of the
//!   real `anchor-derive-space` crate
//! - `__private::bytemuck`, the `bytemuck` crate, and `__private::max`
//! - `accounts::account_loader::AccountLoader` with `load`, `load_mut`,
//!   `load_init`, `Key` and `AsRef<AccountInfo>`
//! - `context::Context` with `new`, and `context::CpiContext` with `new`,
//!   `new_with_signer`, `with_signer` and `with_remaining_accounts`
//! - `accounts::signer::Signer`,
//!   `accounts::system_account::SystemAccount` and
//!   `accounts::unchecked_account::UncheckedAccount`,
//!   `accounts::program::Program` and `accounts::interface::Interface`, each
//!   with `Key`, `Deref` and `AsRef<AccountInfo>`
//! - `accounts::sysvar::Sysvar` with `Key`, `AsRef<AccountInfo>`, and
//!   `Deref` and `DerefMut` to the sysvar
//! - `accounts::account::Account` and
//!   `accounts::interface_account::InterfaceAccount`, each with `Key`,
//!   `AsRef<AccountInfo>`, `AsRef<T>`, `Deref` and `DerefMut` to the account
//!   data, `into_inner` and `set_inner`
//! - `Account::reload` and `Account::try_from`
//! - `AccountsExit` with `exit`, for every account type above and for
//!   `AccountInfo`, and `AccountsClose` with `close`, for `Account`,
//!   `InterfaceAccount` and `AccountLoader`
//! - `system_program::{System, ID}`, with `Id` for `System`
//! - the CPIs `system_program::{allocate, assign, create_account, transfer}`,
//!   with their
//!   accounts structs and the `ToAccountMetas` and `ToAccountInfos` impls of
//!   these structs
//! - `Clone` and `Debug` for these account types and for `System`, as far as
//!   the real crate has them
//! - `Key` for `AccountInfo` and for `Pubkey`
//! - the error types of `error`, with `ErrorCode`, `ERROR_CODE_OFFSET`,
//!   `From<Error> for ProgramError` and `From<std::io::Error> for Error`
//! - the macros `require!`, `require_eq!`, `require_neq!`, `require_gt!`,
//!   `require_gte!`, `require_keys_eq!`, `require_keys_neq!`, `err!`, `error!`
//!   and `source!`
//! - the macros of the `anchor-attribute-*` and `anchor-derive-*` stubs
//! - the module `solana_program`, with `account_info`, `clock`, `entrypoint`,
//!   `instruction`, `log::msg`, `msg`, `program`, `program_error`, `pubkey`,
//!   `rent`, `system_instruction`, `system_program` and
//!   `sysvar::{clock, rent, Sysvar}`, re-exported from the stubs of the split
//!   `solana-*` crates
//! - `prelude`, with the items above and `borsh`, the real crate
//!
//! # Changes
//!
//! These items differ from `anchor_lang` in more than their bodies:
//!
//! - `Accounts` has no supertraits and no methods, and `AccountsExit` and
//!   `AccountsClose` have no supertraits: the stub `#[derive(Accounts)]` does
//!   not implement them.
//! - No account type overrides `AccountsExit::exit`.
//! - `Bumps` does not bound the bumps type by `Debug`.
//! - `AccountSerialize` and `AccountDeserialize` have no methods. The stub
//!   `#[account]` adds `try_serialize`, `try_deserialize` and
//!   `try_deserialize_unchecked` to the struct as functions. A program that
//!   writes one of them in an impl of the traits, or calls one through a
//!   type parameter, does not compile against the stub.
//! - `InstructionData` has no `data` method and no supertrait
//!   `AnchorSerialize`. Aeneas translates the `borsh` traits with the target
//!   crate, so the Lean model of `InstructionData` cannot name them. A
//!   function that is generic over `T: InstructionData` and serializes a `T`
//!   does not compile against the stub.
//! - `ZeroCopy` does not have the supertraits `Zeroable` and `Pod` of
//!   `bytemuck`. Aeneas translates the `bytemuck` traits with the target
//!   crate, so the Lean model of `ZeroCopy` cannot name them. A function
//!   that is generic over `T: ZeroCopy` and passes `T` to a `bytemuck`
//!   function does not compile against the stub. `#[account(zero_copy)]`
//!   still implements `Zeroable` and `Pod` for the struct.
//! - The error types hold no text: their text fields are `&'static str` in
//!   place of `String`, `From<ErrorCode>` leaves the error name and message
//!   empty, and `with_account_name` and `with_values` take any argument and
//!   store empty strings. `error!` adds no source location. A program that
//!   puts a `String` into one of these fields, for example in an
//!   `AnchorError` it builds itself, does not compile against the stub.
//! - `ErrorCode` and the error types have no `Display` and no `name`.
//! - `prelude` has only the items that the stubs have.
//! - `Context::new` does not bound `T` by `Accounts`.
//! - `prelude` re-exports all of `solana_program`, which the real crate does
//!   from 0.32.1. A program on 0.32.0 that names a module of `solana_program`
//!   through the prelude compiles against the stub only.

extern crate self as anchor_lang;

pub mod accounts;
pub mod context;
pub mod error;
pub mod system_program;

pub use anchor_attribute_access_control::access_control;
pub use anchor_attribute_account::{account, declare_id, pubkey, zero_copy};
pub use anchor_attribute_constant::constant;
pub use anchor_attribute_error::error_code;
pub use anchor_attribute_event::{emit, emit_cpi, event, event_cpi};
pub use anchor_attribute_program::{instruction, program};
pub use anchor_derive_accounts::Accounts;
pub use anchor_derive_serde::{AnchorDeserialize, AnchorSerialize};
pub use anchor_derive_space::InitSpace;
pub use borsh::de::BorshDeserialize as AnchorDeserialize;
pub use borsh::ser::BorshSerialize as AnchorSerialize;
pub mod solana_program {
    pub use {
        solana_account_info as account_info, solana_clock as clock, solana_msg::msg,
        solana_program_entrypoint as entrypoint, solana_program_entrypoint::entrypoint,
        solana_program_error as program_error, solana_pubkey as pubkey,
        solana_sdk_ids::system_program, solana_system_interface::instruction as system_instruction,
    };
    pub mod instruction {
        pub use solana_instruction::*;
    }
    pub mod rent {
        pub use solana_sysvar::rent::*;
    }
    pub mod program {
        pub use solana_cpi::*;
        pub use solana_invoke::{invoke, invoke_signed, invoke_signed_unchecked, invoke_unchecked};
    }
    pub mod log {
        pub use solana_msg::msg;
    }
    pub mod sysvar {
        pub use solana_sysvar::{clock, rent, Sysvar};
    }
}

use crate::solana_program::{account_info::AccountInfo, instruction::AccountMeta, pubkey::Pubkey};

pub type Result<T> = std::result::Result<T, error::Error>;

pub trait Accounts<'info, B>: Sized {}

pub trait AccountsExit<'info> {
    fn exit(&self, _program_id: &Pubkey) -> Result<()> {
        unimplemented!()
    }
}

pub trait AccountsClose<'info> {
    fn close(&self, sol_destination: AccountInfo<'info>) -> Result<()>;
}

pub trait Bumps {
    type Bumps: Sized;
}

pub trait ToAccountMetas {
    fn to_account_metas(&self, is_signer: Option<bool>) -> Vec<AccountMeta>;
}

pub trait ToAccountInfos<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>>;
}

pub trait ToAccountInfo<'info> {
    fn to_account_info(&self) -> AccountInfo<'info>;
}

impl<'info, T> ToAccountInfo<'info> for T
where
    T: AsRef<AccountInfo<'info>>,
{
    fn to_account_info(&self) -> AccountInfo<'info> {
        unimplemented!()
    }
}

pub trait Lamports<'info>: AsRef<AccountInfo<'info>> {
    fn get_lamports(&self) -> u64 {
        unimplemented!()
    }

    fn add_lamports(&self, _amount: u64) -> Result<&Self> {
        unimplemented!()
    }

    fn sub_lamports(&self, _amount: u64) -> Result<&Self> {
        unimplemented!()
    }
}

impl<'info, T: AsRef<AccountInfo<'info>>> Lamports<'info> for T {}

pub trait Id {
    fn id() -> Pubkey;
}

pub trait Ids {
    fn ids() -> &'static [Pubkey];
}

pub trait Key {
    fn key(&self) -> Pubkey;
}

impl Key for Pubkey {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}

pub trait AccountSerialize {}

pub trait AccountDeserialize: Sized {}

pub trait Owner {
    fn owner() -> Pubkey;
}

pub trait Owners {
    fn owners() -> &'static [Pubkey];
}

pub trait Discriminator {
    const DISCRIMINATOR: &'static [u8];
}

pub trait ZeroCopy: Discriminator + Copy + Clone {}

pub trait InstructionData: Discriminator {}

pub trait Space {
    const INIT_SPACE: usize;
}

pub mod __private {
    pub use bytemuck;

    pub const fn max(a: usize, b: usize) -> usize {
        [a, b][(a < b) as usize]
    }
}

/// Returns with the error if the invariant does not hold.
#[macro_export]
macro_rules! require {
    ($invariant:expr, $error:tt $(,)?) => {
        if !($invariant) {
            return Err($crate::error!($crate::error::ErrorCode::$error));
        }
    };
    ($invariant:expr, $error:expr $(,)?) => {
        if !($invariant) {
            return Err($crate::error!($error));
        }
    };
}

/// Returns with the error if the values are not equal.
#[macro_export]
macro_rules! require_eq {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 != $value2 {
            return Err($crate::error!($error_code).with_values(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 != $value2 {
            return Err($crate::error!($crate::error::ErrorCode::RequireEqViolated)
                .with_values(($value1, $value2)));
        }
    };
}

/// Returns with the error if the values are equal.
#[macro_export]
macro_rules! require_neq {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 == $value2 {
            return Err($crate::error!($error_code).with_values(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 == $value2 {
            return Err($crate::error!($crate::error::ErrorCode::RequireNeqViolated)
                .with_values(($value1, $value2)));
        }
    };
}

/// Returns with the error if the pubkeys are not equal.
#[macro_export]
macro_rules! require_keys_eq {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 != $value2 {
            return Err($crate::error!($error_code).with_pubkeys(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 != $value2 {
            return Err(
                $crate::error!($crate::error::ErrorCode::RequireKeysEqViolated)
                    .with_pubkeys(($value1, $value2)),
            );
        }
    };
}

/// Returns with the error if the pubkeys are equal.
#[macro_export]
macro_rules! require_keys_neq {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 == $value2 {
            return Err($crate::error!($error_code).with_pubkeys(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 == $value2 {
            return Err(
                $crate::error!($crate::error::ErrorCode::RequireKeysNeqViolated)
                    .with_pubkeys(($value1, $value2)),
            );
        }
    };
}

/// Returns with the error if the first value is not greater than the second.
#[macro_export]
macro_rules! require_gt {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 <= $value2 {
            return Err($crate::error!($error_code).with_values(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 <= $value2 {
            return Err($crate::error!($crate::error::ErrorCode::RequireGtViolated)
                .with_values(($value1, $value2)));
        }
    };
}

/// Returns with the error if the first value is less than the second.
#[macro_export]
macro_rules! require_gte {
    ($value1:expr, $value2:expr, $error_code:expr $(,)?) => {
        if $value1 < $value2 {
            return Err($crate::error!($error_code).with_values(($value1, $value2)));
        }
    };
    ($value1:expr, $value2:expr $(,)?) => {
        if $value1 < $value2 {
            return Err($crate::error!($crate::error::ErrorCode::RequireGteViolated)
                .with_values(($value1, $value2)));
        }
    };
}

/// `Err` of the error, as `error!` builds it.
#[macro_export]
macro_rules! err {
    ($error:tt $(,)?) => {
        Err($crate::error!($crate::error::ErrorCode::$error))
    };
    ($error:expr $(,)?) => {
        Err($crate::error!($error))
    };
}

/// An `error::Error` from an error enum variant.
#[macro_export]
macro_rules! error {
    ($error:expr $(,)?) => {
        $crate::error::Error::from($error)
    };
}

/// The `error::Source` of the call site.
#[macro_export]
macro_rules! source {
    () => {
        $crate::error::Source {
            filename: file!(),
            line: line!(),
        }
    };
}

pub mod prelude {
    pub use super::{
        access_control, account, accounts::account::Account,
        accounts::account_loader::AccountLoader, accounts::interface::Interface,
        accounts::interface_account::InterfaceAccount, accounts::program::Program,
        accounts::signer::Signer, accounts::system_account::SystemAccount,
        accounts::sysvar::Sysvar, accounts::unchecked_account::UncheckedAccount, constant, context::Context, context::CpiContext, declare_id,
        emit, emit_cpi, err, error, error::*, error_code, event, event_cpi, instruction, program,
        pubkey, require,
        require_eq, require_gt, require_gte, require_keys_eq, require_keys_neq, require_neq,
        source, system_program::System, zero_copy, AccountDeserialize, AccountSerialize,
        Accounts, AccountsClose, AccountsExit, AnchorDeserialize, AnchorSerialize, Bumps, Discriminator, Id, InitSpace, Key, Lamports, Owner, Result,
        Space, ToAccountInfo, ToAccountInfos, ToAccountMetas,
    };
    pub use crate::solana_program::{
        account_info::{next_account_info, AccountInfo},
        instruction::AccountMeta,
        program_error::ProgramError,
        pubkey::Pubkey,
        sysvar::{clock::Clock, rent::Rent, Sysvar as SolanaSysvar},
        *,
    };
    pub use borsh;
}
