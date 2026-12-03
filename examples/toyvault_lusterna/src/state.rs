use anchor_lang::prelude::*;

use crate::error::VaultError;
use crate::math::mul_div_floor;

/// The books of a vault: the assets it holds and the shares it has issued.
#[account(zero_copy)]
pub struct Vault {
    /// The key that may add rewards and slash.
    pub admin: Pubkey,
    /// The total shares held by all positions.
    pub shares: u64,
    /// The total assets held by the vault.
    pub assets: u64,
}

/// The shares of one owner in one vault.
#[account(zero_copy)]
pub struct Position {
    pub vault: Pubkey,
    pub owner: Pubkey,
    pub shares: u64,
}

impl Vault {
    /// An empty vault.
    pub fn new(admin: Pubkey) -> Vault {
        Vault {
            admin,
            shares: 0,
            assets: 0,
        }
    }

    pub fn is_solvent(&self) -> bool {
        self.shares <= self.assets
    }

    /// The shares that `assets` buy, rounded down. One share per asset while
    /// shares and assets are equal.
    pub fn convert_assets_to_shares(&self, assets: u64) -> Result<u64> {
        if self.shares == self.assets {
            Ok(assets)
        } else {
            mul_div_floor(assets, self.shares, self.assets)
        }
    }

    /// The assets that `shares` redeem for, rounded down. One asset per share
    /// while shares and assets are equal.
    pub fn convert_shares_to_assets(&self, shares: u64) -> Result<u64> {
        if self.shares == self.assets {
            Ok(shares)
        } else {
            mul_div_floor(shares, self.assets, self.shares)
        }
    }

    /// Adds `assets` to the vault and issues the shares they buy. Returns the
    /// issued shares.
    pub fn deposit(&mut self, assets: u64) -> Result<u64> {
        require!(assets > 0, VaultError::ZeroAmount);
        let shares = self.convert_assets_to_shares(assets)?;
        require!(shares > 0, VaultError::ZeroAmount);
        self.shares = self
            .shares
            .checked_add(shares)
            .ok_or(VaultError::MathOverflow)?;
        self.assets = self
            .assets
            .checked_add(assets)
            .ok_or(VaultError::MathOverflow)?;
        Ok(shares)
    }

    /// Burns `shares` and removes the assets they redeem for. Returns the
    /// removed assets.
    pub fn redeem(&mut self, shares: u64) -> Result<u64> {
        let assets = self.convert_shares_to_assets(shares)?;
        self.shares = self
            .shares
            .checked_sub(shares)
            .ok_or(VaultError::MathOverflow)?;
        self.remove_assets(assets)?;
        Ok(assets)
    }

    /// Adds `assets` without issuing shares, which raises the value of every
    /// share.
    pub fn add_rewards(&mut self, assets: u64) -> Result<()> {
        require!(assets > 0, VaultError::ZeroAmount);
        self.assets = self
            .assets
            .checked_add(assets)
            .ok_or(VaultError::MathOverflow)?;
        Ok(())
    }

    /// Removes `assets` without burning shares, which lowers the value of
    /// every share.
    pub fn slash(&mut self, assets: u64) -> Result<()> {
        self.remove_assets(assets)
    }

    /// Removes `assets` and fails if the vault then has more shares than
    /// assets.
    fn remove_assets(&mut self, assets: u64) -> Result<()> {
        self.assets = self
            .assets
            .checked_sub(assets)
            .ok_or(VaultError::MathOverflow)?;
        require!(self.is_solvent(), VaultError::Insolvent);
        Ok(())
    }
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
