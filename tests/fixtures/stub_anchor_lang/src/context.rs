use anchor_lang::prelude::*;

#[derive(Accounts)]
pub struct Initialize {}

/// Builds a `Context` from its fields.
pub fn context<'a, 'b, 'c, 'info>(
    program_id: &'a Pubkey,
    accounts: &'b mut Initialize,
    remaining_accounts: &'c [AccountInfo<'info>],
    bumps: InitializeBumps,
) -> Context<'a, 'b, 'c, 'info, Initialize> {
    Context {
        program_id,
        accounts,
        remaining_accounts,
        bumps,
    }
}

/// Does nothing.
pub fn initialize_handler(_ctx: Context<Initialize>) -> Result<()> {
    Ok(())
}

/// Returns the lamports of the first remaining account.
pub fn lamports_handler(ctx: Context<Initialize>) -> Result<u64> {
    let first = &ctx.remaining_accounts[0];
    let lamports = first.try_borrow_lamports()?;
    Ok(**lamports)
}
