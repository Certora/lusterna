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

/// Transfers the tokens from `from` to `to` with a CPI.
#[allow(deprecated)]
pub fn transfer_tokens<'info>(
    program: AccountInfo<'info>,
    from: AccountInfo<'info>,
    to: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token_2022::Transfer {
        from,
        to,
        authority,
    };
    token_2022::transfer(CpiContext::new(program, accounts), amount)
}

/// Transfers the tokens from `from` to `to` with a CPI that the program
/// addresses of `signer_seeds` sign and that checks the mint and its
/// decimals.
#[allow(clippy::too_many_arguments)]
pub fn transfer_tokens_checked<'info>(
    program: AccountInfo<'info>,
    from: AccountInfo<'info>,
    mint: AccountInfo<'info>,
    to: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    signer_seeds: &[&[&[u8]]],
    amount: u64,
    decimals: u8,
) -> Result<()> {
    let accounts = token_2022::TransferChecked {
        from,
        mint,
        to,
        authority,
    };
    let ctx = CpiContext::new_with_signer(program, accounts, signer_seeds);
    token_2022::transfer_checked(ctx, amount, decimals)
}

/// Mints the tokens to `to` with a CPI.
pub fn mint_tokens<'info>(
    program: AccountInfo<'info>,
    mint: AccountInfo<'info>,
    to: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token_2022::MintTo {
        mint,
        to,
        authority,
    };
    token_2022::mint_to(CpiContext::new(program, accounts), amount)
}

/// Burns the tokens of `from` with a CPI.
pub fn burn_tokens<'info>(
    program: AccountInfo<'info>,
    mint: AccountInfo<'info>,
    from: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token_2022::Burn {
        mint,
        from,
        authority,
    };
    token_2022::burn(CpiContext::new(program, accounts), amount)
}

/// Returns the account metas and the accounts of a `Transfer`.
pub fn transfer_accounts<'info>(
    accounts: &token_2022::Transfer<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `TransferChecked`.
pub fn transfer_checked_accounts<'info>(
    accounts: &token_2022::TransferChecked<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `MintTo`.
pub fn mint_to_accounts<'info>(
    accounts: &token_2022::MintTo<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `Burn`.
pub fn burn_accounts<'info>(
    accounts: &token_2022::Burn<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

pub fn clone_token_2022(program: &Token2022) -> Token2022 {
    program.clone()
}
