use anchor_lang::prelude::*;

use crate::error::VaultError;
use crate::math::mul_div_floor;
use crate::state::{Vault, MAX_BLOCKED};

#[cfg(any(test, feature = "lusterna"))]
#[path = "lusterna/operations.rs"]
pub(crate) mod lusterna;

impl Vault {
    /// An empty vault.
    pub fn new(admin: Pubkey) -> Vault {
        Vault {
            admin,
            shares: 0,
            assets: 0,
            blocked: [Pubkey::default(); MAX_BLOCKED],
            num_blocked: 0,
        }
    }

    pub fn is_blocked(&self, address: Pubkey) -> bool {
        self.count_blocked(address) > 0
    }

    #[cfg(not(feature = "lusterna"))]
    fn count_blocked(&self, address: Pubkey) -> usize {
        self.blocked
            .iter()
            .take(self.num_blocked as usize)
            .filter(|blocked| **blocked == address)
            .count()
    }

    #[cfg(feature = "lusterna")]
    fn count_blocked(&self, address: Pubkey) -> usize {
        self.count_blocked_lusterna(address)
    }

    /// Adds `address` to the blocklist. Fails if the blocklist is full.
    pub fn block(&mut self, address: Pubkey) -> Result<()> {
        let index = self.num_blocked as usize;
        require!(index < MAX_BLOCKED, VaultError::BlocklistFull);
        self.blocked[index] = address;
        self.num_blocked += 1;
        Ok(())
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

    /// Adds `assets` deposited by `address` to the vault and issues the shares
    /// they buy. Fails if `address` is blocked. Returns the issued shares.
    pub fn deposit(&mut self, address: Pubkey, assets: u64) -> Result<u64> {
        require!(!self.is_blocked(address), VaultError::Blocked);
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
