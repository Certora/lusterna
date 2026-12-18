use anchor_lang::prelude::*;

use crate::Vault;

#[derive(Accounts)]
pub struct Deposit<'info> {
    #[account(mut)]
    pub vault: Account<'info, Vault>,
}

/// Adds the amount to the vault. Fails if the key of the vault differs from
/// the key of its `AccountInfo`.
pub fn deposit_handler(ctx: Context<Deposit>, amount: u64) -> Result<()> {
    let info = ctx.accounts.vault.to_account_info();
    let vault = &mut ctx.accounts.vault;
    require_keys_eq!(vault.key(), *info.key);
    vault.amount += amount;
    Ok(())
}

/// Returns the authority of the vault, through `Deref`.
pub fn vault_authority(account: &Account<Vault>) -> Pubkey {
    account.authority
}

/// Returns the amount of the vault, through `AsRef<Vault>`.
pub fn vault_amount(account: &Account<Vault>) -> u64 {
    let vault: &Vault = account.as_ref();
    vault.amount
}

/// Sets the data of the account to `vault` and returns the data.
pub fn replace_vault(mut account: Account<Vault>, vault: Vault) -> Vault {
    account.set_inner(vault);
    account.into_inner()
}

/// Reads the data of the account again and returns the amount.
pub fn reloaded_amount(account: &mut Account<Vault>) -> Result<u64> {
    account.reload()?;
    Ok(account.amount)
}

/// Returns the amount of the vault that the data of the account holds.
pub fn amount_of<'info>(info: &'info AccountInfo<'info>) -> Result<u64> {
    let account: Account<Vault> = Account::try_from(info)?;
    Ok(account.amount)
}

/// Writes the data of the account, then closes the account.
pub fn exit_and_close<'info>(
    account: &Account<'info, Vault>,
    destination: AccountInfo<'info>,
) -> Result<()> {
    account.exit(&crate::ID)?;
    account.close(destination)
}

/// Clones the account.
pub fn clone_account<'info>(account: &Account<'info, Vault>) -> Account<'info, Vault> {
    account.clone()
}
