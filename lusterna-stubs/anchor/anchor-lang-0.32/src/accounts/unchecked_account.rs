use std::ops::Deref;

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsExit, Key};

/// An account that Anchor does not check.
#[derive(Debug, Clone)]
pub struct UncheckedAccount<'info> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
}

impl<'info> AsRef<AccountInfo<'info>> for UncheckedAccount<'info> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info> Deref for UncheckedAccount<'info> {
    type Target = AccountInfo<'info>;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'info> AccountsExit<'info> for UncheckedAccount<'info> {}

impl<'info> Key for UncheckedAccount<'info> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
