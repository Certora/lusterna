use solana_program_option::COption;
use solana_pubkey::Pubkey;
use spl_token_2022::state::{Account, AccountState, Mint};

/// Builds a `Mint` from a value for each field.
pub fn mint(
    mint_authority: COption<Pubkey>,
    supply: u64,
    decimals: u8,
    is_initialized: bool,
    freeze_authority: COption<Pubkey>,
) -> Mint {
    Mint {
        mint_authority,
        supply,
        decimals,
        is_initialized,
        freeze_authority,
    }
}

/// Reads every field of a `Mint`.
pub fn mint_fields(mint: &Mint) -> (COption<Pubkey>, u64, u8, bool, COption<Pubkey>) {
    (
        mint.mint_authority,
        mint.supply,
        mint.decimals,
        mint.is_initialized,
        mint.freeze_authority,
    )
}

pub fn clone_mint(mint: &Mint) -> Mint {
    mint.clone()
}

pub fn same_mint(a: &Mint, b: &Mint) -> bool {
    a == b
}

pub fn default_mint() -> Mint {
    Mint::default()
}

/// Builds an `Account` from a value for each field.
#[allow(clippy::too_many_arguments)]
pub fn account(
    mint: Pubkey,
    owner: Pubkey,
    amount: u64,
    delegate: COption<Pubkey>,
    state: AccountState,
    is_native: COption<u64>,
    delegated_amount: u64,
    close_authority: COption<Pubkey>,
) -> Account {
    Account {
        mint,
        owner,
        amount,
        delegate,
        state,
        is_native,
        delegated_amount,
        close_authority,
    }
}

/// Reads every field of an `Account`.
#[allow(clippy::type_complexity)]
pub fn account_fields(
    account: &Account,
) -> (
    Pubkey,
    Pubkey,
    u64,
    COption<Pubkey>,
    AccountState,
    COption<u64>,
    u64,
    COption<Pubkey>,
) {
    (
        account.mint,
        account.owner,
        account.amount,
        account.delegate,
        account.state,
        account.is_native,
        account.delegated_amount,
        account.close_authority,
    )
}

pub fn clone_account(account: &Account) -> Account {
    account.clone()
}

pub fn same_account(a: &Account, b: &Account) -> bool {
    a == b
}

pub fn default_account() -> Account {
    Account::default()
}

pub fn is_frozen(account: &Account) -> bool {
    account.is_frozen()
}

pub fn is_native(account: &Account) -> bool {
    account.is_native()
}

pub fn is_owned_by_system_program_or_incinerator(account: &Account) -> bool {
    account.is_owned_by_system_program_or_incinerator()
}

/// Returns a number for each state.
pub fn state_number(state: AccountState) -> u8 {
    match state {
        AccountState::Uninitialized => 0,
        AccountState::Initialized => 1,
        AccountState::Frozen => 2,
    }
}

pub fn clone_state(state: &AccountState) -> AccountState {
    state.clone()
}

pub fn same_state(a: &AccountState, b: &AccountState) -> bool {
    a == b
}

pub fn default_state() -> AccountState {
    AccountState::default()
}
