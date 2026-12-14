//! An Anchor program that exercises the `anchor-lang` stub.
//!
//! `tests/stubbing.rs` checks that it translates against the `anchor-lang`
//! stub and that its Lean code builds with no definition written for an
//! `anchor_lang` item.

use anchor_lang::prelude::*;

declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

#[program]
pub mod stub_anchor_lang {
    use super::*;

    /// Does nothing.
    pub fn initialize(_ctx: Context<Initialize>) -> Result<()> {
        Ok(())
    }

    /// Fails unless the amount is 1 and the first remaining account is this
    /// program.
    pub fn guard(ctx: Context<Initialize>, amount: u64) -> Result<()> {
        require!(amount > 0, GuardError::AmountZero);
        require_eq!(amount, 1);
        let first = &ctx.remaining_accounts[0];
        require_keys_eq!(*first.key, crate::ID, GuardError::Unauthorized);
        if first.is_writable {
            return err!(GuardError::Unauthorized);
        }
        Ok(())
    }

    /// Returns the lamports of the first remaining account.
    pub fn lamports(ctx: Context<Initialize>) -> Result<u64> {
        let first = &ctx.remaining_accounts[0];
        let lamports = first.try_borrow_lamports()?;
        Ok(**lamports)
    }
}

#[derive(Accounts)]
pub struct Initialize {}

#[error_code]
pub enum GuardError {
    #[msg("the amount is zero")]
    AmountZero,
    Unauthorized,
}
