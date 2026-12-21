//! Fixture of `tests/stubbing.rs` for the `anchor-lang` stub in
//! `lusterna-stubs` at version 0.30.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code. The Lean code builds only if
//! `LusternaLib.AnchorLang.V030` defines every `anchor_lang` item that this
//! crate uses, with the type that Aeneas expects. `lean/FunsExternal.lean`
//! and `lean/TypesExternal.lean` declare the items of the real `borsh` and of
//! `std::io` that this crate uses.
//!
//! `tests/fixtures/stub_anchor_lang` uses the items that the stub has in
//! every version. This crate uses the items that the stub has only at 0.30,
//! and the items whose type or Lean model differs at 0.30. Each module has
//! the path of a module of the stub and uses the items of that module.
//!
//! That crate calls every method of each trait of the stub. This crate
//! leaves default methods uncalled: Aeneas then leaves them out of the
//! instance, and the Lean code builds only if the field of the trait
//! structure in `LusternaLib` has a default.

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
/// `Lamports`. The crate does not call `get_lamports`, so the `Lamports`
/// instance in the Lean code does not set it.
pub fn move_lamports(from: &AccountInfo, to: &AccountInfo, amount: u64) -> Result<()> {
    from.sub_lamports(amount)?;
    to.add_lamports(amount)?;
    Ok(())
}

/// The crate does not call `discriminator`, so the `Discriminator` instance
/// of `Vault` in the Lean code does not set it.
#[account]
pub struct Vault {
    pub amount: u64,
}

/// Appends the vault with its discriminator to the vector.
pub fn write_vault(vault: &Vault, out: &mut Vec<u8>) -> Result<()> {
    vault.try_serialize(out)
}

/// Reads a vault after checking the discriminator.
pub fn read_vault(mut data: &[u8]) -> Result<Vault> {
    Vault::try_deserialize(&mut data)
}

/// Reads a vault without checking the discriminator.
pub fn read_vault_unchecked(mut data: &[u8]) -> Result<Vault> {
    Vault::try_deserialize_unchecked(&mut data)
}

pub fn vault_amount(vault: &Account<Vault>) -> u64 {
    vault.amount
}

/// Appends the encoded vault to the vector.
pub fn encode_vault(vault: &Vault, out: &mut Vec<u8>) -> Result<()> {
    AnchorSerialize::serialize(vault, out)?;
    Ok(())
}

/// Decodes a vault from the start of the bytes.
pub fn decode_vault(mut data: &[u8]) -> Result<Vault> {
    let vault: Vault = AnchorDeserialize::deserialize(&mut data)?;
    Ok(vault)
}

/// An account type whose `AnchorSerialize` and `AnchorDeserialize` impls no
/// function uses.
#[account]
pub struct Idle {
    pub flag: bool,
    pub owner: Pubkey,
}

/// An enum whose `AnchorSerialize` and `AnchorDeserialize` impls no function
/// uses.
#[derive(AnchorSerialize, AnchorDeserialize)]
pub enum Kind {
    Empty,
    Sized(u32),
}

/// A struct with the derive `InitSpace`.
#[derive(InitSpace)]
pub struct Profile {
    pub owner: Pubkey,
    pub level: u64,
    #[max_len(10)]
    pub name: String,
    #[max_len(4)]
    pub scores: Vec<u16>,
    pub flags: [bool; 3],
    pub referrer: Option<Pubkey>,
    pub tier: Tier,
}

/// An enum with the derive `InitSpace`.
#[derive(InitSpace)]
pub enum Tier {
    Free,
    Trial(u8),
    Paid { since: i64, months: u32 },
}

/// The size of a `Profile` account with its discriminator.
pub fn profile_space() -> usize {
    8 + Profile::INIT_SPACE
}

/// `INIT_SPACE` of a type parameter.
pub fn init_space<T: Space>() -> usize {
    T::INIT_SPACE
}

/// The larger of two sizes.
pub fn larger_space(a: usize, b: usize) -> usize {
    anchor_lang::__private::max(a, b)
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
