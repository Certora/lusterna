use anchor_lang::prelude::*;

/// An account of this program that is read without a copy.
#[account(zero_copy)]
pub struct Pool {
    pub authority: Pubkey,
    pub total: u64,
}

/// Reads a pool after checking the discriminator.
pub fn read_pool(mut data: &[u8]) -> Result<Pool> {
    Pool::try_deserialize(&mut data)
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

/// Returns the total of the pool.
pub fn pool_total_handler(ctx: Context<ReadPool>) -> Result<u64> {
    let pool = match ctx.accounts.pool.load() {
        Ok(pool) => pool,
        Err(e) => return Err(e),
    };
    Ok(pool.total)
}

#[derive(Accounts)]
pub struct WritePool<'info> {
    #[account(mut)]
    pub pool: AccountLoader<'info, Pool>,
}

/// Adds the amount to the total of the pool.
pub fn add_to_pool_handler(ctx: Context<WritePool>, amount: u64) -> Result<()> {
    let mut pool = match ctx.accounts.pool.load_mut() {
        Ok(pool) => pool,
        Err(e) => return Err(e),
    };
    pool.total += amount;
    Ok(())
}

/// Sets the authority of a new pool.
pub fn init_pool_handler(ctx: Context<WritePool>, authority: Pubkey) -> Result<()> {
    let mut pool = match ctx.accounts.pool.load_init() {
        Ok(pool) => pool,
        Err(e) => return Err(e),
    };
    pool.authority = authority;
    Ok(())
}

/// Returns the discriminator of `T`.
pub fn zero_copy_discriminator<T: anchor_lang::ZeroCopy>() -> &'static [u8] {
    T::DISCRIMINATOR
}

/// Returns the discriminator of `Pool`.
pub fn pool_discriminator() -> &'static [u8] {
    zero_copy_discriminator::<Pool>()
}

/// Writes the data of the account, then closes the account.
pub fn exit_and_close_loader<'info>(
    loader: &AccountLoader<'info, Pool>,
    destination: AccountInfo<'info>,
) -> Result<()> {
    loader.exit(&crate::ID)?;
    loader.close(destination)
}

/// Clones the loader.
pub fn clone_account_loader<'info>(
    loader: &AccountLoader<'info, Pool>,
) -> AccountLoader<'info, Pool> {
    loader.clone()
}
