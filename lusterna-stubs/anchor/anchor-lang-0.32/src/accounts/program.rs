use std::{fmt, marker::PhantomData, ops::Deref};

use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountDeserialize, AccountsExit, Key};

/// The account of the program `T`.
#[derive(Clone)]
pub struct Program<'info, T> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
    _phantom: PhantomData<T>,
}

impl<'info, T: fmt::Debug> fmt::Debug for Program<'info, T> {
    fn fmt(&self, _f: &mut fmt::Formatter<'_>) -> fmt::Result {
        unimplemented!()
    }
}

impl<'info, T> AsRef<AccountInfo<'info>> for Program<'info, T> {
    fn as_ref(&self) -> &AccountInfo<'info> {
        unimplemented!()
    }
}

impl<'info, T> Deref for Program<'info, T> {
    type Target = AccountInfo<'info>;

    fn deref(&self) -> &Self::Target {
        unimplemented!()
    }
}

impl<'info, T: AccountDeserialize> AccountsExit<'info> for Program<'info, T> {}

impl<'info, T: AccountDeserialize> Key for Program<'info, T> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
