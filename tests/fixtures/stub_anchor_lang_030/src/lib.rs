//! Fixture of `tests/stubbing.rs` for the `anchor-lang` stub in
//! `lusterna-stubs` at version 0.30.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code. The Lean code builds only if
//! `LusternaLib.AnchorLang.V030` defines every `anchor_lang` item that this
//! crate uses, with the type that Aeneas expects.
//!
//! `tests/fixtures/stub_anchor_lang` uses the items that the stub has in
//! every version. This crate uses the items that the stub has only at 0.30,
//! and the items whose type or Lean model differs at 0.30. Each module has
//! the path of a module of the stub and uses the items of that module.

use anchor_lang::prelude::*;

pub mod context;
pub mod error;

pub use context::*;
pub use error::*;

declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

pub const TREASURY: Pubkey = pubkey!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

/// The program id, from `ID_CONST` and from `id_const`.
pub fn program_ids() -> (Pubkey, Pubkey) {
    (ID_CONST, id_const())
}

pub fn is_treasury(key: &Pubkey) -> bool {
    *key == TREASURY
}

/// Moves the amount from the first account to the second, through
/// `Lamports`, and returns the lamports of the second.
pub fn move_lamports(from: &AccountInfo, to: &AccountInfo, amount: u64) -> Result<u64> {
    from.sub_lamports(amount)?;
    to.add_lamports(amount)?;
    Ok(to.get_lamports())
}

#[program]
pub mod stub_anchor_lang_030 {
    use super::*;

    pub fn optional_bump(ctx: Context<WithOptionalBump>) -> Result<u8> {
        context::optional_bump_handler(ctx)
    }

    pub fn index(_ctx: Context<WithOptionalBump>, n: u64) -> Result<u32> {
        error::to_u32(n)
    }
}
