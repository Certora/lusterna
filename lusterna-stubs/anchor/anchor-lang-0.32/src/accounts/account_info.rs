use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{AccountsExit, Key};

impl<'info> AccountsExit<'info> for AccountInfo<'info> {}

impl<'info> Key for AccountInfo<'info> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
