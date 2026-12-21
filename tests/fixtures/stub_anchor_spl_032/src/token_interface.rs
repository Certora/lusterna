use anchor_lang::prelude::*;
use anchor_lang::{Ids, Owners};
use anchor_spl::token_interface::{self, Mint, TokenAccount, TokenInterface};

#[derive(Accounts)]
pub struct Balance<'info> {
    pub mint: InterfaceAccount<'info, Mint>,
    #[account(token::mint = mint, token::authority = authority)]
    pub account: InterfaceAccount<'info, TokenAccount>,
    pub authority: Signer<'info>,
    pub token_program: Interface<'info, TokenInterface>,
}

/// Returns the amount of the token account in the smallest unit of the mint
/// and the decimals of the mint. Fails if the token account is frozen.
pub fn balance_handler(ctx: Context<Balance>) -> Result<(u64, u8)> {
    let account = &ctx.accounts.account;
    require!(!account.is_frozen(), ErrorCode::ConstraintRaw);
    Ok((account.amount, ctx.accounts.mint.decimals))
}

/// Returns the key of the token program account.
pub fn token_program_key(ctx: Context<Balance>) -> Pubkey {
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

/// Returns the programs that can own a token account and a mint.
pub fn owners() -> (&'static [Pubkey], &'static [Pubkey]) {
    (TokenAccount::owners(), Mint::owners())
}

/// Returns the ids of the token programs, through `Ids`.
pub fn token_program_ids() -> &'static [Pubkey] {
    TokenInterface::ids()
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

pub fn clone_token_interface(program: &TokenInterface) -> TokenInterface {
    program.clone()
}

/// Transfers the tokens of the token account to `to` with the CPI that
/// `token_interface` re-exports from `token_2022`.
pub fn transfer_balance<'info>(
    ctx: Context<'_, '_, '_, 'info, Balance<'info>>,
    to: AccountInfo<'info>,
    amount: u64,
) -> Result<()> {
    let accounts = token_interface::TransferChecked {
        from: ctx.accounts.account.to_account_info(),
        mint: ctx.accounts.mint.to_account_info(),
        to,
        authority: ctx.accounts.authority.to_account_info(),
    };
    let program = ctx.accounts.token_program.to_account_info();
    token_interface::transfer_checked(
        CpiContext::new(program, accounts),
        amount,
        ctx.accounts.mint.decimals,
    )
}

/// Returns the id of the Token-2022 program, through the items that
/// `token_interface` re-exports from `token_2022`.
pub fn reexported_ids() -> (Pubkey, Pubkey) {
    (token_interface::ID, token_interface::Token2022::id())
}
