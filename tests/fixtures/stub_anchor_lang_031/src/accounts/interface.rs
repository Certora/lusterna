use anchor_lang::prelude::*;

use crate::error::GuardError;

/// The programs that `WithTokenProgram::token_program` accepts.
#[derive(Clone)]
pub struct TokenPrograms;

impl anchor_lang::Ids for TokenPrograms {
    fn ids() -> &'static [Pubkey] {
        &[]
    }
}

#[derive(Accounts)]
pub struct WithTokenProgram<'info> {
    pub token_program: Interface<'info, TokenPrograms>,
}

/// Returns the key of the token program. Fails unless it is executable.
pub fn token_program_key_handler(ctx: Context<WithTokenProgram>) -> Result<Pubkey> {
    let token_program = &ctx.accounts.token_program;
    require!(token_program.executable, GuardError::Unauthorized);
    let info = token_program.to_account_info();
    Ok(*info.key)
}

/// Returns the key of the program account, through `Key`.
pub fn interface_key<T: AccountDeserialize>(interface: &Interface<T>) -> Pubkey {
    interface.key()
}

/// Calls `exit` on the account.
pub fn exit_interface(interface: &Interface<TokenPrograms>) -> Result<()> {
    interface.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_interface<'info>(
    interface: &Interface<'info, TokenPrograms>,
) -> Interface<'info, TokenPrograms> {
    interface.clone()
}
