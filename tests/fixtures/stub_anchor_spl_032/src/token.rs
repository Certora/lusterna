use anchor_lang::prelude::*;
use anchor_spl::token::{self, Mint, Token, TokenAccount};

#[derive(Accounts)]
pub struct TokenBalance<'info> {
    pub mint: Account<'info, Mint>,
    #[account(token::mint = mint, token::authority = authority)]
    pub account: Account<'info, TokenAccount>,
    pub authority: Signer<'info>,
    pub token_program: Program<'info, Token>,
}

/// Returns the amount of the token account in the smallest unit of the mint
/// and the decimals of the mint. Fails if the token account is frozen.
pub fn token_balance_handler(ctx: Context<TokenBalance>) -> Result<(u64, u8)> {
    let account = &ctx.accounts.account;
    require!(!account.is_frozen(), ErrorCode::ConstraintRaw);
    Ok((account.amount, ctx.accounts.mint.decimals))
}

/// Returns the key of the token program account.
pub fn token_key(ctx: Context<TokenBalance>) -> Pubkey {
    ctx.accounts.token_program.key()
}

/// Returns the mint and the owner of the token account, through `Deref`.
pub fn mint_and_owner(account: &TokenAccount) -> (Pubkey, Pubkey) {
    (account.mint, account.owner)
}

/// Returns the supply of the mint, through `Deref`.
pub fn supply(mint: &Mint) -> u64 {
    mint.supply
}

/// Returns the program that owns a token account and a mint.
pub fn owners() -> (Pubkey, Pubkey) {
    (TokenAccount::owner(), Mint::owner())
}

/// Returns the sizes of the data of a token account and of a mint.
pub fn lens() -> (usize, usize) {
    (TokenAccount::LEN, Mint::LEN)
}

/// Returns the id of the Token program, through `Id`.
pub fn token_id() -> Pubkey {
    Token::id()
}

/// Compares the key with `token::ID`.
pub fn is_token(key: &Pubkey) -> bool {
    *key == token::ID
}

/// Compares the key with the id of `token::spl_token`.
pub fn is_spl_token(key: &Pubkey) -> bool {
    token::spl_token::check_id(key)
}

/// Transfers the tokens from `from` to `to` with a CPI.
pub fn transfer_tokens<'info>(
    program: AccountInfo<'info>,
    from: AccountInfo<'info>,
    to: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token::Transfer {
        from,
        to,
        authority,
    };
    token::transfer(CpiContext::new(program, accounts), amount)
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
    let accounts = token::TransferChecked {
        from,
        mint,
        to,
        authority,
    };
    let ctx = CpiContext::new_with_signer(program, accounts, signer_seeds);
    token::transfer_checked(ctx, amount, decimals)
}

/// Mints the tokens to `to` with a CPI.
pub fn mint_tokens<'info>(
    program: AccountInfo<'info>,
    mint: AccountInfo<'info>,
    to: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token::MintTo {
        mint,
        to,
        authority,
    };
    token::mint_to(CpiContext::new(program, accounts), amount)
}

/// Burns the tokens of `from` with a CPI.
pub fn burn_tokens<'info>(
    program: AccountInfo<'info>,
    mint: AccountInfo<'info>,
    from: AccountInfo<'info>,
    authority: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token::Burn {
        mint,
        from,
        authority,
    };
    token::burn(CpiContext::new(program, accounts), amount)
}

/// Returns the account metas and the accounts of a `Transfer`.
pub fn transfer_accounts<'info>(
    accounts: &token::Transfer<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `TransferChecked`.
pub fn transfer_checked_accounts<'info>(
    accounts: &token::TransferChecked<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `MintTo`.
pub fn mint_to_accounts<'info>(
    accounts: &token::MintTo<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

/// Returns the account metas and the accounts of a `Burn`.
pub fn burn_accounts<'info>(
    accounts: &token::Burn<'info>,
) -> (Vec<AccountMeta>, Vec<AccountInfo<'info>>) {
    (accounts.to_account_metas(None), accounts.to_account_infos())
}

pub fn clone_token_account(account: &TokenAccount) -> TokenAccount {
    account.clone()
}

pub fn copy_token_account(account: &TokenAccount) -> TokenAccount {
    *account
}

pub fn same_token_account(a: &TokenAccount, b: &TokenAccount) -> bool {
    a == b
}

pub fn default_token_account() -> TokenAccount {
    TokenAccount::default()
}

pub fn clone_mint(mint: &Mint) -> Mint {
    mint.clone()
}

pub fn copy_mint(mint: &Mint) -> Mint {
    *mint
}

pub fn same_mint(a: &Mint, b: &Mint) -> bool {
    a == b
}

pub fn default_mint() -> Mint {
    Mint::default()
}

pub fn clone_token(program: &Token) -> Token {
    program.clone()
}
