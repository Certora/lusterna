use anchor_lang::prelude::*;

use crate::error::GuardError;

#[derive(Accounts)]
pub struct Recipient<'info> {
    /// CHECK: the handler checks it.
    pub recipient: UncheckedAccount<'info>,
}

/// Returns the key of the recipient. Fails unless the recipient is writable.
pub fn recipient_key_handler(ctx: Context<Recipient>) -> Result<Pubkey> {
    let recipient = &ctx.accounts.recipient;
    require!(recipient.is_writable, GuardError::Unauthorized);
    let info = recipient.to_account_info();
    require_keys_eq!(*info.key, recipient.key());
    Ok(recipient.key())
}

/// Calls `exit` on the account.
pub fn exit_unchecked_account(account: &UncheckedAccount) -> Result<()> {
    account.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_unchecked_account<'info>(
    account: &UncheckedAccount<'info>,
) -> UncheckedAccount<'info> {
    account.clone()
}
