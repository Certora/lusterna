//! An Anchor program with one instruction that does nothing.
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
}

#[derive(Accounts)]
pub struct Initialize {}
