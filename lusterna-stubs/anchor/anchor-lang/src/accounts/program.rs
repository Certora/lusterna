use std::{marker::PhantomData, ops::Deref};

use solana_program::account_info::AccountInfo;

/// The account of the program `T`.
pub struct Program<'info, T> {
    #[allow(dead_code)]
    info: AccountInfo<'info>,
    _phantom: PhantomData<T>,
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
