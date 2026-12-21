use anchor_lang::solana_program::account_info::AccountInfo;
use anchor_lang::solana_program::instruction::AccountMeta;
use anchor_lang::solana_program::pubkey::Pubkey;
use anchor_lang::Result;
use anchor_lang::{context::CpiContext, Accounts, ToAccountInfos, ToAccountMetas};

pub use spl_token_2022;
pub use spl_token_2022::ID;

#[deprecated(
    since = "0.28.0",
    note = "please use `transfer_checked` or `transfer_checked_with_fee` instead"
)]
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

#[derive(Clone)]
pub struct Token2022;

impl anchor_lang::Id for Token2022 {
    fn id() -> Pubkey {
        unimplemented!()
    }
}
