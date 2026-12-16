use anchor_lang::prelude::*;

#[derive(Accounts)]
pub struct WithOptionalBump<'info> {
    /// CHECK: the seeds fix the address.
    #[account(seeds = [b"optional"], bump)]
    pub optional: Option<UncheckedAccount<'info>>,
}

/// Returns the bump of the optional account, or 0 without the account.
pub fn optional_bump_handler(ctx: Context<WithOptionalBump>) -> Result<u8> {
    match ctx.bumps.optional {
        Some(bump) => Ok(bump),
        None => Ok(0),
    }
}
