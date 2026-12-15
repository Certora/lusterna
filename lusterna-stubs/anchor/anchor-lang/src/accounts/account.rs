use std::{
    fmt,
    ops::{Deref, DerefMut},
};

use solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountDeserialize, AccountSerialize, Key};

/// An account, with the value `T` that its data holds.
#[derive(Clone)]
pub struct Account<'info, T: AccountSerialize + AccountDeserialize + Clone> {
    #[allow(dead_code)]
    account: T,
    #[allow(dead_code)]
    info: AccountInfo<'info>,
}

impl<'info, T: AccountSerialize + AccountDeserialize + Clone + fmt::Debug> fmt::Debug
    for Account<'info, T>
{
    fn fmt(&self, _f: &mut fmt::Formatter<'_>) -> fmt::Result {
        unimplemented!()
    }
}

impl<'a, T: AccountSerialize + AccountDeserialize + Clone> Account<'a, T> {
    pub fn into_inner(self) -> T {
        unimplemented!()
    }

    pub fn set_inner(&mut self, _inner: T) {
        unimplemented!()
    }
}

impl<'info, T: AccountSerialize + AccountDeserialize + Clone> AsRef<AccountInfo<'info>>
    for Account<'info, T>
{
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info, T: AccountSerialize + AccountDeserialize + Clone> AsRef<T> for Account<'info, T> {
    fn as_ref(&self) -> &T {
        unimplemented!()
    }
}

impl<'a, T: AccountSerialize + AccountDeserialize + Clone> Deref for Account<'a, T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'a, T: AccountSerialize + AccountDeserialize + Clone> DerefMut for Account<'a, T> {
    fn deref_mut(&mut self) -> &mut Self::Target {
        unimplemented!()
    }
}

impl<'info, T: AccountSerialize + AccountDeserialize + Clone> Key for Account<'info, T> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
