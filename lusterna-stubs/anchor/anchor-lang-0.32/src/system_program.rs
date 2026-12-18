//! The System program and the CPIs into it.

use crate::solana_program::{account_info::AccountInfo, instruction::AccountMeta, pubkey::Pubkey};

pub use crate::solana_program::system_program::ID;

use crate::{context::CpiContext, Accounts, Id, Result, ToAccountInfos, ToAccountMetas};

/// The System program.
#[derive(Debug, Clone)]
pub struct System;

impl Id for System {
    fn id() -> Pubkey {
        unimplemented!()
    }
}

/// The CPI of the `Allocate` instruction of the System program.
pub fn allocate<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, Allocate<'info>>,
    _space: u64,
) -> Result<()> {
    unimplemented!()
}

/// The accounts of `allocate`.
#[derive(Accounts)]
pub struct Allocate<'info> {
    pub account_to_allocate: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for Allocate<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for Allocate<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

/// The CPI of the `Assign` instruction of the System program.
pub fn assign<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, Assign<'info>>,
    _owner: &Pubkey,
) -> Result<()> {
    unimplemented!()
}

/// The accounts of `assign`.
#[derive(Accounts)]
pub struct Assign<'info> {
    pub account_to_assign: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for Assign<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for Assign<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

/// The CPI of the `CreateAccount` instruction of the System program.
pub fn create_account<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, CreateAccount<'info>>,
    _lamports: u64,
    _space: u64,
    _owner: &Pubkey,
) -> Result<()> {
    unimplemented!()
}

/// The accounts of `create_account`.
#[derive(Accounts)]
pub struct CreateAccount<'info> {
    pub from: AccountInfo<'info>,
    pub to: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for CreateAccount<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for CreateAccount<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

/// The CPI of the `Transfer` instruction of the System program.
pub fn transfer<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, Transfer<'info>>,
    _lamports: u64,
) -> Result<()> {
    unimplemented!()
}

/// The accounts of `transfer`.
#[derive(Accounts)]
pub struct Transfer<'info> {
    pub from: AccountInfo<'info>,
    pub to: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for Transfer<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for Transfer<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}
