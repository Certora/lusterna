use std::{
    fmt,
    ops::{Deref, DerefMut},
};

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsExit, Key};

/// A sysvar account, with the sysvar `T` that its data holds.
pub struct Sysvar<'info, T: crate::solana_program::sysvar::Sysvar> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
    #[allow(dead_code)]
    account: T,
}

impl<'info, T: crate::solana_program::sysvar::Sysvar + fmt::Debug> fmt::Debug for Sysvar<'info, T> {
    fn fmt(&self, _f: &mut fmt::Formatter<'_>) -> fmt::Result {
        unimplemented!()
    }
}

impl<'info, T: crate::solana_program::sysvar::Sysvar> Clone for Sysvar<'info, T> {
    fn clone(&self) -> Self {
        unimplemented!()
    }
}

impl<'info, T: crate::solana_program::sysvar::Sysvar> AsRef<AccountInfo<'info>> for Sysvar<'info, T> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'a, T: crate::solana_program::sysvar::Sysvar> Deref for Sysvar<'a, T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'a, T: crate::solana_program::sysvar::Sysvar> DerefMut for Sysvar<'a, T> {
    fn deref_mut(&mut self) -> &mut Self::Target {
        unimplemented!()
    }
}

impl<'info, T: crate::solana_program::sysvar::Sysvar> AccountsExit<'info> for Sysvar<'info, T> {}

impl<'info, T: crate::solana_program::sysvar::Sysvar> Key for Sysvar<'info, T> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
