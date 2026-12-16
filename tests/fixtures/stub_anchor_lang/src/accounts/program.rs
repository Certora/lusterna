use anchor_lang::prelude::*;

use crate::error::GuardError;

#[derive(Accounts)]
pub struct WithSystemProgram<'info> {
    pub system_program: Program<'info, System>,
}

/// Returns the key of the System program account. Fails unless it has the
/// id of the System program and is executable.
pub fn system_program_key_handler(ctx: Context<WithSystemProgram>) -> Result<Pubkey> {
    let system_program = &ctx.accounts.system_program;
    let info = system_program.to_account_info();
    require_keys_eq!(*info.key, System::id());
    require!(system_program.executable, GuardError::Unauthorized);
    Ok(*info.key)
}

/// Returns the key of the program account, through `Key`.
pub fn program_key<T: AccountDeserialize>(program: &Program<T>) -> Pubkey {
    program.key()
}

/// Calls `exit` on the account.
pub fn exit_program(program: &Program<System>) -> Result<()> {
    program.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_program<'info>(program: &Program<'info, System>) -> Program<'info, System> {
    program.clone()
}
