use anchor_lang::solana_program::account_info::AccountInfo;
use anchor_lang::solana_program::instruction::AccountMeta;
use anchor_lang::solana_program::pubkey::Pubkey;
use anchor_lang::Result;
use anchor_lang::{context::CpiContext, Accounts, ToAccountInfos, ToAccountMetas};
use std::ops::Deref;

pub use spl_token;
pub use spl_token::ID;

pub fn transfer<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, Transfer<'info>>,
    _amount: u64,
) -> Result<()> {
    unimplemented!()
}

pub fn transfer_checked<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, TransferChecked<'info>>,
    _amount: u64,
    _decimals: u8,
) -> Result<()> {
    unimplemented!()
}

pub fn mint_to<'info>(
    _ctx: CpiContext<'_, '_, '_, 'info, MintTo<'info>>,
    _amount: u64,
) -> Result<()> {
    unimplemented!()
}

pub fn burn<'info>(_ctx: CpiContext<'_, '_, '_, 'info, Burn<'info>>, _amount: u64) -> Result<()> {
    unimplemented!()
}

#[derive(Accounts)]
pub struct Transfer<'info> {
    pub from: AccountInfo<'info>,
    pub to: AccountInfo<'info>,
    pub authority: AccountInfo<'info>,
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

#[derive(Accounts)]
pub struct TransferChecked<'info> {
    pub from: AccountInfo<'info>,
    pub mint: AccountInfo<'info>,
    pub to: AccountInfo<'info>,
    pub authority: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for TransferChecked<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for TransferChecked<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

#[derive(Accounts)]
pub struct MintTo<'info> {
    pub mint: AccountInfo<'info>,
    pub to: AccountInfo<'info>,
    pub authority: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for MintTo<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for MintTo<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

#[derive(Accounts)]
pub struct Burn<'info> {
    pub mint: AccountInfo<'info>,
    pub from: AccountInfo<'info>,
    pub authority: AccountInfo<'info>,
}

impl<'info> ToAccountMetas for Burn<'info> {
    fn to_account_metas(&self, _is_signer: Option<bool>) -> Vec<AccountMeta> {
        unimplemented!()
    }
}

impl<'info> ToAccountInfos<'info> for Burn<'info> {
    fn to_account_infos(&self) -> Vec<AccountInfo<'info>> {
        unimplemented!()
    }
}

#[derive(Clone, Debug, Default, PartialEq, Copy)]
pub struct TokenAccount(spl_token::state::Account);

impl TokenAccount {
    pub const LEN: usize = 165;
}

impl anchor_lang::AccountDeserialize for TokenAccount {}

impl anchor_lang::AccountSerialize for TokenAccount {}

impl anchor_lang::Owner for TokenAccount {
    fn owner() -> Pubkey {
        unimplemented!()
    }
}

impl Deref for TokenAccount {
    type Target = spl_token::state::Account;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

#[derive(Clone, Debug, Default, PartialEq, Copy)]
pub struct Mint(spl_token::state::Mint);

impl Mint {
    pub const LEN: usize = 82;
}

impl anchor_lang::AccountDeserialize for Mint {}

impl anchor_lang::AccountSerialize for Mint {}

impl anchor_lang::Owner for Mint {
    fn owner() -> Pubkey {
        unimplemented!()
    }
}

impl Deref for Mint {
    type Target = spl_token::state::Mint;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

#[derive(Clone)]
pub struct Token;

impl anchor_lang::Id for Token {
    fn id() -> Pubkey {
        unimplemented!()
    }
}
