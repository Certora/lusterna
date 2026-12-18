use anchor_lang::prelude::*;
use anchor_spl::token_2022::{self, Token2022};

#[derive(Accounts)]
pub struct WithToken2022<'info> {
    pub token_program: Program<'info, Token2022>,
}

/// Returns the key of the token program account.
pub fn token_2022_key_handler(ctx: Context<WithToken2022>) -> Result<Pubkey> {
    Ok(ctx.accounts.token_program.key())
}

/// Returns the id of the Token-2022 program, through `Id`.
pub fn token_2022_id() -> Pubkey {
    Token2022::id()
}

/// Compares the key with `token_2022::ID`.
pub fn is_token_2022(key: &Pubkey) -> bool {
    *key == token_2022::ID
}

/// Compares the key with the id of `token_2022::spl_token_2022`.
pub fn is_spl_token_2022(key: &Pubkey) -> bool {
    token_2022::spl_token_2022::check_id(key)
}

pub fn clone_token_2022(program: &Token2022) -> Token2022 {
    program.clone()
}
