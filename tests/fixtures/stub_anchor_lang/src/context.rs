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

/// Builds a `CpiContext` from its fields.
pub fn cpi_context_fields<'a, 'b, 'c, 'info, T>(
    accounts: T,
    remaining_accounts: Vec<AccountInfo<'info>>,
    program: AccountInfo<'info>,
    signer_seeds: &'a [&'b [&'c [u8]]],
) -> CpiContext<'a, 'b, 'c, 'info, T>
where
    T: ToAccountMetas + ToAccountInfos<'info>,
{
    CpiContext {
        accounts,
        remaining_accounts,
        program,
        signer_seeds,
    }
}

/// Builds a `CpiContext` without signer seeds, then sets its remaining
/// accounts.
pub fn cpi_context<'a, 'b, 'c, 'info, T>(
    program: AccountInfo<'info>,
    accounts: T,
    remaining_accounts: Vec<AccountInfo<'info>>,
) -> CpiContext<'a, 'b, 'c, 'info, T>
where
    T: ToAccountMetas + ToAccountInfos<'info>,
{
    CpiContext::new(program, accounts).with_remaining_accounts(remaining_accounts)
}

/// Builds a `CpiContext` with the first signer seeds, then sets the second.
pub fn cpi_context_with_signer<'a, 'b, 'c, 'info, T>(
    program: AccountInfo<'info>,
    accounts: T,
    first: &'a [&'b [&'c [u8]]],
    second: &'a [&'b [&'c [u8]]],
) -> CpiContext<'a, 'b, 'c, 'info, T>
where
    T: ToAccountMetas + ToAccountInfos<'info>,
{
    CpiContext::new_with_signer(program, accounts, first).with_signer(second)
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
