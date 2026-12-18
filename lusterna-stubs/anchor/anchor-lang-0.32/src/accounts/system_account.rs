use std::ops::Deref;

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsExit, Key};

/// An account that the System program owns.
#[derive(Debug, Clone)]
pub struct SystemAccount<'info> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
}

impl<'info> AsRef<AccountInfo<'info>> for SystemAccount<'info> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info> Deref for SystemAccount<'info> {
    type Target = AccountInfo<'info>;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'info> AccountsExit<'info> for SystemAccount<'info> {}

impl<'info> Key for SystemAccount<'info> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
