use anchor_lang::prelude::*;

/// An account of this program that is read without a copy.
#[account(zero_copy)]
pub struct Pool {
    pub authority: Pubkey,
    pub total: u64,
}

#[derive(Accounts)]
pub struct ReadPool<'info> {
    pub pool: AccountLoader<'info, Pool>,
}

/// Returns the key of the pool. Fails if it differs from the key of its
/// `AccountInfo`.
pub fn pool_key_handler(ctx: Context<ReadPool>) -> Result<Pubkey> {
    let pool = &ctx.accounts.pool;
    let info = pool.to_account_info();
    require_keys_eq!(pool.key(), *info.key);
    Ok(pool.key())
}

/// Returns the discriminator of `T`.
pub fn zero_copy_discriminator<T: anchor_lang::ZeroCopy>() -> [u8; 8] {
    T::DISCRIMINATOR
}

/// Returns the discriminator of `Pool`.
pub fn pool_discriminator() -> [u8; 8] {
    zero_copy_discriminator::<Pool>()
}

/// Clones the loader.
pub fn clone_account_loader<'info>(
    loader: &AccountLoader<'info, Pool>,
) -> AccountLoader<'info, Pool> {
    loader.clone()
}
