//! Fixture of `tests/stubbing.rs` for the `anchor-lang` stub in
//! `lusterna-stubs` at version 0.32.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code. The Lean code builds only if
//! `LusternaLib.AnchorLang.V031` defines every `anchor_lang` item that this
//! crate uses, with the type that Aeneas expects. `lean/FunsExternal.lean`
//! and `lean/TypesExternal.lean` declare the items of the real `borsh` and of
//! `std::io` that this crate uses.
//!
//! Each module has the path of a module of the stub and uses the items of
//! that module. This file uses the items that the stub defines in its
//! `lib.rs`, and holds the `#[program]` module, whose handlers call the
//! functions of the modules.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each struct that is in `transparent` of
//! `lusterna-stubs/stubs.toml` with a struct literal, builds each variant of
//! an enum that holds a value, and matches each enum on all variants without
//! a wildcard arm. A new type in `transparent` needs such a function here.
//!
//! Setup first builds the crate against the real `anchor-lang`. Code that
//! compiles only against the stub is behind `#[cfg(feature = "lusterna")]`,
//! the feature that setup adds and that only `extract.sh` enables.

use anchor_lang::prelude::*;

pub mod context;
pub mod error;
pub mod system_program;
// `#[program]` of the real `anchor-lang` defines a module `accounts` in the
// crate root, so the module of `src/accounts` has another name.
#[path = "accounts/mod.rs"]
pub mod stub_accounts;

pub use context::*;
pub use error::*;
pub use stub_accounts::{
    account::*, account_loader::*, interface::*, interface_account::*, program::*, signer::*, system_account::*, sysvar::*, unchecked_account::*,
};

declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

#[program]
pub mod stub_anchor_lang_032 {
    use super::*;

    pub fn optional_bump(ctx: Context<WithOptionalBump>) -> Result<u8> {
        context::optional_bump_handler(ctx)
    }

    #[instruction(discriminator = [7])]
    pub fn index(_ctx: Context<WithOptionalBump>, n: u64) -> Result<u32> {
        error::to_u32(n)
    }

    pub fn initialize(ctx: Context<Initialize>) -> Result<()> {
        context::initialize_handler(ctx)
    }

    pub fn lamports(ctx: Context<Initialize>) -> Result<u64> {
        context::lamports_handler(ctx)
    }

    pub fn bump(ctx: Context<WithBump>) -> Result<u8> {
        context::bump_handler(ctx)
    }

    pub fn bumps(ctx: Context<WithBumps>) -> Result<(Option<u8>, u8)> {
        context::bumps_handler(ctx)
    }

    pub fn fund_first(ctx: Context<Initialize>, amount: u64) -> Result<()> {
        context::fund_first_handler(ctx, amount)
    }

    pub fn guard(ctx: Context<Initialize>, amount: u64) -> Result<()> {
        error::guard_handler(ctx, amount)
    }

    #[access_control(check_amount(amount))]
    pub fn limited(_ctx: Context<Initialize>, amount: u64) -> Result<()> {
        emit!(AmountChecked { amount });
        Ok(())
    }

    pub fn deposit(ctx: Context<Deposit>, amount: u64) -> Result<()> {
        stub_accounts::account::deposit_handler(ctx, amount)
    }

    pub fn burn(ctx: Context<Burn>, amount: u64) -> Result<()> {
        stub_accounts::interface_account::burn_handler(ctx, amount)
    }

    pub fn pool_key(ctx: Context<ReadPool>) -> Result<Pubkey> {
        stub_accounts::account_loader::pool_key_handler(ctx)
    }

    pub fn pool_total(ctx: Context<ReadPool>) -> Result<u64> {
        stub_accounts::account_loader::pool_total_handler(ctx)
    }

    pub fn add_to_pool(ctx: Context<WritePool>, amount: u64) -> Result<()> {
        stub_accounts::account_loader::add_to_pool_handler(ctx, amount)
    }

    pub fn init_pool(ctx: Context<WritePool>, authority: Pubkey) -> Result<()> {
        stub_accounts::account_loader::init_pool_handler(ctx, authority)
    }

    pub fn authority(ctx: Context<Authorized>) -> Result<Pubkey> {
        stub_accounts::signer::authority_handler(ctx)
    }

    pub fn payer_lamports(ctx: Context<Payer>) -> Result<u64> {
        stub_accounts::system_account::payer_lamports_handler(ctx)
    }

    pub fn recipient_key(ctx: Context<Recipient>) -> Result<Pubkey> {
        stub_accounts::unchecked_account::recipient_key_handler(ctx)
    }

    pub fn system_program_key(ctx: Context<WithSystemProgram>) -> Result<Pubkey> {
        stub_accounts::program::system_program_key_handler(ctx)
    }

    pub fn token_program_key(ctx: Context<WithTokenProgram>) -> Result<Pubkey> {
        stub_accounts::interface::token_program_key_handler(ctx)
    }

    pub fn slot(ctx: Context<ReadClock>) -> Result<u64> {
        stub_accounts::sysvar::slot_handler(ctx)
    }

    pub fn set_slot(ctx: Context<ReadClock>, slot: u64) -> Result<()> {
        stub_accounts::sysvar::set_slot_handler(ctx, slot)
    }
}

/// The largest amount that `limited` accepts.
#[constant]
pub const MAX_AMOUNT: u64 = 1000;

/// The event of `limited`.
#[event]
pub struct AmountChecked {
    pub amount: u64,
}

/// Fails if the amount is above `MAX_AMOUNT`.
pub fn check_amount(amount: u64) -> Result<()> {
    require_gte!(MAX_AMOUNT, amount);
    Ok(())
}

/// Builds the event.
pub fn amount_checked(amount: u64) -> AmountChecked {
    AmountChecked { amount }
}

/// Calls the method of each account trait.
pub fn account_traits<'info, T>(
    account: &T,
) -> (Pubkey, AccountInfo<'info>, Vec<AccountInfo<'info>>, Vec<AccountMeta>)
where
    T: Key + ToAccountInfo<'info> + ToAccountInfos<'info> + ToAccountMetas,
{
    (
        account.key(),
        account.to_account_info(),
        account.to_account_infos(),
        account.to_account_metas(None),
    )
}

/// Returns the id of the program `T` and the number of ids of `U`.
pub fn program_ids<T: Id, U: anchor_lang::Ids>() -> (Pubkey, usize) {
    (T::id(), U::ids().len())
}

/// Returns the key itself, through `Key`.
pub fn key_of_pubkey(key: &Pubkey) -> Pubkey {
    key.key()
}

/// An account of this program.
#[account]
pub struct Vault {
    pub authority: Pubkey,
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

/// Returns the owner of `T` and its discriminator.
pub fn owner_and_discriminator<T: Owner + Discriminator>() -> (Pubkey, &'static [u8]) {
    (T::owner(), T::DISCRIMINATOR)
}

/// Returns the owner and the discriminator of `Vault`.
pub fn vault_owner_and_discriminator() -> (Pubkey, &'static [u8]) {
    owner_and_discriminator::<Vault>()
}

impl anchor_lang::InstructionData for Vault {}

/// Returns the discriminator of the instruction data `T`.
pub fn instruction_discriminator<T: anchor_lang::InstructionData>() -> &'static [u8] {
    T::DISCRIMINATOR
}

/// Returns the discriminator of `Vault` as instruction data.
pub fn vault_instruction_discriminator() -> &'static [u8] {
    instruction_discriminator::<Vault>()
}

/// An account with the discriminator `[1, 2]`.
#[account(discriminator = [1, 2])]
pub struct Receipt {
    pub amount: u64,
}

/// Returns the discriminator of `Receipt`.
pub fn receipt_discriminator() -> &'static [u8] {
    Receipt::DISCRIMINATOR
}

pub const TREASURY: Pubkey = pubkey!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

/// The program id, from `ID_CONST` and from `id_const`.
pub fn const_program_ids() -> (Pubkey, Pubkey) {
    (ID_CONST, id_const())
}

pub fn is_treasury(key: &Pubkey) -> bool {
    *key == TREASURY
}

/// Moves the amount from the first account to the second, through
/// `Lamports`.
pub fn move_lamports(from: &AccountInfo, to: &AccountInfo, amount: u64) -> Result<()> {
    from.sub_lamports(amount)?;
    to.add_lamports(amount)?;
    Ok(())
}

/// Transfers the lamports with `invoke`, through the modules of
/// `anchor_lang::solana_program`.
pub fn transfer_with_invoke<'info>(
    from: &AccountInfo<'info>,
    to: &AccountInfo<'info>,
    lamports: u64,
) -> std::result::Result<(), ProgramError> {
    let ix = anchor_lang::solana_program::system_instruction::transfer(from.key, to.key, lamports);
    anchor_lang::solana_program::program::invoke(&ix, &[from.clone(), to.clone()])
}

/// Returns the rent-exempt minimum for the data length, through the module
/// `rent` that the prelude re-exports from `anchor_lang::solana_program`.
pub fn rent_exempt_minimum(data_len: usize) -> Result<u64> {
    Ok(rent::Rent::get()?.minimum_balance(data_len))
}

/// Returns the number of owners of `T`.
pub fn owners_len<T: anchor_lang::Owners>() -> usize {
    T::owners().len()
}

/// Returns the value. `T` has every serialization trait.
pub fn serializable<T>(value: T) -> T
where
    T: AccountSerialize + AccountDeserialize + AnchorSerialize + AnchorDeserialize,
{
    value
}

/// Returns the vault, through `serializable`.
pub fn serializable_vault(vault: Vault) -> Vault {
    serializable(vault)
}

/// A struct with the derives `AnchorSerialize` and `AnchorDeserialize`.
#[derive(AnchorSerialize, AnchorDeserialize)]
pub struct Settings {
    pub admin: Pubkey,
    pub fee: u64,
}

/// Appends the encoded settings to the vector.
pub fn encode_settings(settings: &Settings, out: &mut Vec<u8>) -> Result<()> {
    AnchorSerialize::serialize(settings, out)?;
    Ok(())
}

/// Decodes the settings from the start of the bytes.
pub fn decode_settings(mut data: &[u8]) -> Result<Settings> {
    let settings: Settings = AnchorDeserialize::deserialize(&mut data)?;
    Ok(settings)
}

/// An account type whose `AnchorSerialize` and `AnchorDeserialize` impls no
/// function uses.
#[account]
pub struct Idle {
    pub flag: bool,
    pub owner: Pubkey,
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

/// A struct with the derives of `prelude::borsh`.
#[derive(borsh::BorshSerialize, borsh::BorshDeserialize)]
pub struct Point {
    pub x: u64,
    pub tag: Option<u8>,
    pub items: Vec<u32>,
}

/// An enum with the derives of `prelude::borsh`.
#[derive(borsh::BorshSerialize, borsh::BorshDeserialize)]
pub enum Shape {
    Empty,
    Circle(u64),
    Rect { w: u32, h: u32 },
}

/// A type that implements the traits of `prelude::borsh` by hand.
pub struct Wide(pub u16);

impl borsh::BorshSerialize for Wide {
    fn serialize<W: borsh::maybestd::io::Write>(&self, writer: &mut W) -> borsh::maybestd::io::Result<()> {
        self.0.serialize(writer)
    }
}

impl borsh::BorshDeserialize for Wide {
    fn deserialize_reader<R: borsh::maybestd::io::Read>(reader: &mut R) -> borsh::maybestd::io::Result<Self> {
        Ok(Wide(u16::deserialize_reader(reader)?))
    }
}

/// Decodes a point from all of the bytes.
pub fn decode_point(data: &[u8]) -> Option<Point> {
    borsh::BorshDeserialize::try_from_slice(data).ok()
}

/// Decodes a shape from the start of the bytes.
pub fn decode_shape(mut data: &[u8]) -> Option<Shape> {
    borsh::BorshDeserialize::deserialize(&mut data).ok()
}

/// Decodes a `Wide` from the start of the bytes.
pub fn decode_wide(mut data: &[u8]) -> Option<Wide> {
    borsh::BorshDeserialize::deserialize(&mut data).ok()
}

/// Encodes the point into a new vector.
pub fn encode_point(point: &Point) -> Option<Vec<u8>> {
    borsh::BorshSerialize::try_to_vec(point).ok()
}

/// Appends the encoded shape to the vector.
pub fn encode_shape(shape: &Shape, out: &mut Vec<u8>) -> bool {
    borsh::BorshSerialize::serialize(shape, out).is_ok()
}

/// Appends the encoded `Wide` to the vector.
pub fn encode_wide(wide: &Wide, out: &mut Vec<u8>) -> bool {
    borsh::BorshSerialize::serialize(wide, out).is_ok()
}
