use std::{marker::PhantomData, ops::Deref};

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountDeserialize, AccountsExit, Key};

/// The account of one of the programs `T`.
#[derive(Clone)]
pub struct Interface<'info, T> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
    _phantom: PhantomData<T>,
}

impl<'info, T> AsRef<AccountInfo<'info>> for Interface<'info, T> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info, T> Deref for Interface<'info, T> {
    type Target = AccountInfo<'info>;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'info, T: AccountDeserialize> AccountsExit<'info> for Interface<'info, T> {}

impl<'info, T: AccountDeserialize> Key for Interface<'info, T> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
