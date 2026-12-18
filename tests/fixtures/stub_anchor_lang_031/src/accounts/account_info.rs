use anchor_lang::prelude::*;

/// Returns the key of the account, through `Key`.
pub fn key_of_info(info: &AccountInfo) -> Pubkey {
    info.key()
}

/// Calls `exit` on the account.
pub fn exit_info(info: &AccountInfo) -> Result<()> {
    info.exit(&crate::ID)
}

/// Moves the amount from the first account to the second, through
/// `Lamports`.
pub fn move_info_lamports(from: &AccountInfo, to: &AccountInfo, amount: u64) -> Result<()> {
    match from.sub_lamports(amount) {
        Ok(_) => {}
        Err(e) => return Err(e),
    }
    match to.add_lamports(amount) {
        Ok(_) => {}
        Err(e) => return Err(e),
    }
    Ok(())
}
