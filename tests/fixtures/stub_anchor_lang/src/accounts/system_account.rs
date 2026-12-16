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

/// Moves the amount from the first account to the second and returns the
/// lamports of the second.
pub fn move_lamports<'info>(
    from: &SystemAccount<'info>,
    to: &SystemAccount<'info>,
    amount: u64,
) -> Result<u64> {
    match from.sub_lamports(amount) {
        Ok(_) => {}
        Err(e) => return Err(e),
    }
    match to.add_lamports(amount) {
        Ok(_) => {}
        Err(e) => return Err(e),
    }
    Ok(to.get_lamports())
}

/// Calls `exit` on the account.
pub fn exit_system_account(account: &SystemAccount) -> Result<()> {
    account.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_system_account<'info>(account: &SystemAccount<'info>) -> SystemAccount<'info> {
    account.clone()
}
