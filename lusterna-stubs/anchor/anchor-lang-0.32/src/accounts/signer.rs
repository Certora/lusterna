use std::ops::Deref;

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsExit, Key};

/// An account that signed the transaction.
#[derive(Debug, Clone)]
pub struct Signer<'info> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
}

impl<'info> AsRef<AccountInfo<'info>> for Signer<'info> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info> Deref for Signer<'info> {
    type Target = AccountInfo<'info>;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'info> AccountsExit<'info> for Signer<'info> {}

impl<'info> Key for Signer<'info> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
