use anchor_lang::prelude::*;

pub mod error;
pub mod math;
pub mod operations;
pub mod state;

use error::VaultError;
use state::{Position, Vault};

declare_id!("Fg6PaFpoGXkYsidMpWTK6W2BeZ7FEfcYkg476zPFsLnS");

#[program]
pub mod toyvault {
    use super::*;

    /// Creates an empty vault whose admin is the signer.
    pub fn initialize(ctx: Context<Initialize>) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_init()?;
        *vault = Vault::new(ctx.accounts.admin.key());
        Ok(())
    }

    /// Creates a position of the signer in a vault.
    pub fn open_position(ctx: Context<OpenPosition>) -> Result<()> {
        let mut position = ctx.accounts.position.load_init()?;
        *position = Position::new(ctx.accounts.vault.key(), ctx.accounts.owner.key());
        Ok(())
    }

    /// Deposits `assets` and credits the issued shares to the signer's
    /// position.
    pub fn deposit(ctx: Context<UpdatePosition>, assets: u64) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_mut()?;
        let mut position = ctx.accounts.position.load_mut()?;
        require_keys_eq!(position.vault, ctx.accounts.vault.key(), VaultError::WrongVault);
        require_keys_eq!(position.owner, ctx.accounts.owner.key(), VaultError::NotOwner);
        let shares = vault.deposit(ctx.accounts.owner.key(), assets)?;
        position.shares = position
            .shares
            .checked_add(shares)
            .ok_or(VaultError::MathOverflow)?;
        Ok(())
    }

    /// Redeems `shares` of the signer's position.
    pub fn redeem(ctx: Context<UpdatePosition>, shares: u64) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_mut()?;
        let mut position = ctx.accounts.position.load_mut()?;
        require_keys_eq!(position.vault, ctx.accounts.vault.key(), VaultError::WrongVault);
        require_keys_eq!(position.owner, ctx.accounts.owner.key(), VaultError::NotOwner);
        position.shares = position
            .shares
            .checked_sub(shares)
            .ok_or(VaultError::InsufficientShares)?;
        vault.redeem(shares)?;
        Ok(())
    }

    /// Adds rewards to the vault. Only the admin may call it.
    pub fn add_rewards(ctx: Context<Admin>, assets: u64) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_mut()?;
        require_keys_eq!(vault.admin, ctx.accounts.admin.key(), VaultError::NotAdmin);
        vault.add_rewards(assets)
    }

    /// Slashes the vault. Only the admin may call it.
    pub fn slash(ctx: Context<Admin>, assets: u64) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_mut()?;
        require_keys_eq!(vault.admin, ctx.accounts.admin.key(), VaultError::NotAdmin);
        vault.slash(assets)
    }

    /// Blocks `address` from depositing. Only the admin may call it.
    pub fn block(ctx: Context<Admin>, address: Pubkey) -> Result<()> {
        let mut vault = ctx.accounts.vault.load_mut()?;
        require_keys_eq!(vault.admin, ctx.accounts.admin.key(), VaultError::NotAdmin);
        vault.block(address)
    }
}

#[derive(Accounts)]
pub struct Initialize<'info> {
    #[account(init, payer = admin, space = 8 + std::mem::size_of::<Vault>())]
    pub vault: AccountLoader<'info, Vault>,
    #[account(mut)]
    pub admin: Signer<'info>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct OpenPosition<'info> {
    pub vault: AccountLoader<'info, Vault>,
    #[account(
        init,
        payer = owner,
        space = 8 + std::mem::size_of::<Position>(),
        seeds = [b"position", vault.key().as_ref(), owner.key().as_ref()],
        bump,
    )]
    pub position: AccountLoader<'info, Position>,
    #[account(mut)]
    pub owner: Signer<'info>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct UpdatePosition<'info> {
    #[account(mut)]
    pub vault: AccountLoader<'info, Vault>,
    #[account(mut)]
    pub position: AccountLoader<'info, Position>,
    pub owner: Signer<'info>,
}

#[derive(Accounts)]
pub struct Admin<'info> {
    #[account(mut)]
    pub vault: AccountLoader<'info, Vault>,
    pub admin: Signer<'info>,
}
