use anchor_lang::prelude::*;

/// Returns the key of the account, through `Key`.
pub fn key_of_info(info: &AccountInfo) -> Pubkey {
    info.key()
}
