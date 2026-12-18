use std::{
    cell::{Ref, RefMut},
    fmt,
};

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsClose, AccountsExit, Key, Owner, Result, ZeroCopy};

/// An account, with the value `T` that its data holds without a copy.
#[derive(Clone)]
pub struct AccountLoader<'info, T: ZeroCopy + Owner> {
    #[allow(dead_code)]
    account: T,
    #[allow(dead_code)]
    info: AccountInfo<'info>,
}

impl<'info, T: ZeroCopy + Owner + fmt::Debug> fmt::Debug for AccountLoader<'info, T> {
    fn fmt(&self, _f: &mut fmt::Formatter<'_>) -> fmt::Result {
        unimplemented!()
    }
}

impl<'info, T: ZeroCopy + Owner> AccountLoader<'info, T> {
    pub fn load(&self) -> Result<Ref<'_, T>> {
        unimplemented!()
    }

    pub fn load_mut(&self) -> Result<RefMut<'_, T>> {
        unimplemented!()
    }

    pub fn load_init(&self) -> Result<RefMut<'_, T>> {
        unimplemented!()
    }
}

impl<'info, T: ZeroCopy + Owner> AsRef<AccountInfo<'info>> for AccountLoader<'info, T> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info, T: ZeroCopy + Owner> AccountsExit<'info> for AccountLoader<'info, T> {}

impl<'info, T: ZeroCopy + Owner> AccountsClose<'info> for AccountLoader<'info, T> {
    fn close(&self, _sol_destination: AccountInfo<'info>) -> Result<()> {
        unimplemented!()
    }
}

impl<'info, T: ZeroCopy + Owner> Key for AccountLoader<'info, T> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
