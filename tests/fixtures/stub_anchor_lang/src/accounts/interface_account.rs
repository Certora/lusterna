use anchor_lang::prelude::*;

/// An account of one of the token programs.
#[account]
pub struct TokenBalance {
    pub holder: Pubkey,
    pub amount: u64,
}

impl anchor_lang::Owners for TokenBalance {
    fn owners() -> &'static [Pubkey] {
        &[]
    }
}

#[derive(Accounts)]
pub struct Burn<'info> {
    #[account(mut)]
    pub balance: InterfaceAccount<'info, TokenBalance>,
}

/// Subtracts the amount from the balance. Fails if the key of the balance
/// differs from the key of its `AccountInfo`.
pub fn burn_handler(ctx: Context<Burn>, amount: u64) -> Result<()> {
    let info = ctx.accounts.balance.to_account_info();
    let balance = &mut ctx.accounts.balance;
    require_keys_eq!(balance.key(), *info.key);
    balance.amount -= amount;
    Ok(())
}

/// Returns the holder of the balance, through `Deref`.
pub fn balance_holder(account: &InterfaceAccount<TokenBalance>) -> Pubkey {
    account.holder
}

/// Returns the amount of the balance, through `AsRef<TokenBalance>`.
pub fn balance_amount(account: &InterfaceAccount<TokenBalance>) -> u64 {
    let balance: &TokenBalance = account.as_ref();
    balance.amount
}

/// Sets the data of the account to `balance` and returns the data.
pub fn replace_balance(
    mut account: InterfaceAccount<TokenBalance>,
    balance: TokenBalance,
) -> TokenBalance {
    account.set_inner(balance);
    account.into_inner()
}

/// Writes the data of the account, then closes the account.
pub fn exit_and_close_interface_account<'info>(
    account: &InterfaceAccount<'info, TokenBalance>,
    destination: AccountInfo<'info>,
) -> Result<()> {
    account.exit(&crate::ID)?;
    account.close(destination)
}

/// Clones the account.
pub fn clone_interface_account<'info>(
    account: &InterfaceAccount<'info, TokenBalance>,
) -> InterfaceAccount<'info, TokenBalance> {
    account.clone()
}
