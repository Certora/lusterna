use solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::Key;

impl<'info> Key for AccountInfo<'info> {
    fn key(&self) -> Pubkey {
        unimplemented!()
    }
}
