use anchor_lang::prelude::*;

#[derive(Accounts)]
pub struct Payer<'info> {
    pub payer: SystemAccount<'info>,
}

/// Returns twice the lamports of the payer. Fails if the key of the payer
/// differs from the key of its `AccountInfo`.
pub fn payer_lamports_handler(ctx: Context<Payer>) -> Result<u64> {
    let payer = &ctx.accounts.payer;
    let info = payer.to_account_info();
    require_keys_eq!(payer.key(), *info.key);
    Ok(info.lamports() + payer.lamports())
}

/// Clones the account.
pub fn clone_system_account<'info>(account: &SystemAccount<'info>) -> SystemAccount<'info> {
    account.clone()
}
