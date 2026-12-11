//! Stub of the `anchor-lang` crate, versions 0.29 and 0.30, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of `anchor-lang`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning, except the items in `transparent` of
//! `stubs.toml`, whose bodies Aeneas translates.
//!
//! # Items
//!
//! The stub has these items of `anchor_lang`:
//!
//! - `Result`, and the traits `Accounts`, `AccountsExit` and `Bumps`
//! - `context::Context`
//! - `error::Error`
//! - the macros of the `anchor-attribute-*` and `anchor-derive-*` stubs
//! - the re-export `solana_program`, of the `solana-program` stub
//! - `prelude`, with the items above
//!
//! # Changes
//!
//! These items differ from `anchor_lang` in more than their bodies:
//!
//! - `Accounts` and `AccountsExit` have no supertraits and no methods: the stub
//!   `#[derive(Accounts)]` does not implement them.
//! - `Bumps` does not bound the bumps type by `Debug`.
//! - `AnchorSerialize` and `AnchorDeserialize` are the derives of the
//!   `anchor-derive-serde` stub, not the borsh traits.
//! - `error::Error` has only a `ProgramError` variant, without an origin.
//! - `prelude` has only the items that the stubs have.

extern crate self as anchor_lang;

pub mod accounts;
pub mod context;
pub mod error;
pub mod system_program;

pub use anchor_attribute_access_control::access_control;
pub use anchor_attribute_account::{account, declare_id, zero_copy};
pub use anchor_attribute_constant::constant;
pub use anchor_attribute_error::error_code;
pub use anchor_attribute_event::{emit, emit_cpi, event, event_cpi};
pub use anchor_attribute_program::program;
pub use anchor_derive_accounts::Accounts;
pub use anchor_derive_serde::{AnchorDeserialize, AnchorSerialize};
pub use solana_program;

pub type Result<T> = std::result::Result<T, error::Error>;

pub trait Accounts<'info, B>: Sized {}

pub trait AccountsExit<'info> {}

pub trait Bumps {
    type Bumps: Sized;
}

pub mod prelude {
    pub use super::{
        access_control, account, constant, context::Context, declare_id, emit, emit_cpi,
        error_code, event, event_cpi, program, zero_copy, Accounts, AnchorDeserialize,
        AnchorSerialize, Bumps, Result,
    };
    pub use solana_program::{
        account_info::{next_account_info, AccountInfo},
        clock::Clock,
        instruction::AccountMeta,
        msg,
        program_error::ProgramError,
        pubkey::Pubkey,
        sysvar::Sysvar as SolanaSysvar,
    };
}
