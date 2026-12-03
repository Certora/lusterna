use anchor_lang::prelude::*;

/// The most addresses that a vault can block.
pub const MAX_BLOCKED: usize = 8;

/// The books of a vault: the assets it holds and the shares it has issued.
#[account(zero_copy)]
pub struct Vault {
    /// The key that may add rewards, slash and block addresses.
    pub admin: Pubkey,
    /// The total shares held by all positions.
    pub shares: u64,
    /// The total assets held by the vault.
    pub assets: u64,
    /// The addresses that may not deposit, in the first `num_blocked` entries.
    pub blocked: [Pubkey; MAX_BLOCKED],
    pub num_blocked: u64,
}

/// The shares of one owner in one vault.
#[account(zero_copy)]
pub struct Position {
    pub vault: Pubkey,
    pub owner: Pubkey,
    pub shares: u64,
}

impl Position {
    /// A position of `owner` in `vault` with no shares.
    pub fn new(vault: Pubkey, owner: Pubkey) -> Position {
        Position {
            vault,
            owner,
            shares: 0,
        }
    }
}
