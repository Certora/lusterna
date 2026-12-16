use anchor_lang::prelude::*;

use crate::error::GuardError;

#[derive(Accounts)]
pub struct Authorized<'info> {
    pub authority: Signer<'info>,
}

/// Returns the key of the authority. Fails unless the authority signed.
pub fn authority_handler(ctx: Context<Authorized>) -> Result<Pubkey> {
    let authority = &ctx.accounts.authority;
    require!(authority.is_signer, GuardError::Unauthorized);
    let info = authority.to_account_info();
    require_keys_eq!(authority.key(), *info.key);
    Ok(authority.key())
}

/// Calls `exit` on the account.
pub fn exit_signer(signer: &Signer) -> Result<()> {
    signer.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_signer<'info>(signer: &Signer<'info>) -> Signer<'info> {
    signer.clone()
}
