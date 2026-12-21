//! Fixture of `tests/stubbing.rs` for the `solana-pubkey` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-pubkey`
//! and deletes the types of the stub from `Types.lean`, so the Lean code builds
//! only if `LusternaLib` defines every `solana_pubkey` item that this crate
//! uses, with the type that Aeneas expects. `lean/FunsExternal.lean` and
//! `lean/TypesExternal.lean` declare the borsh impls of `Pubkey` and the
//! items of the real `borsh` crates, of `bytemuck` and of `std::io` that this
//! crate uses.
//!
//! `Cargo.toml` turns on the feature `serde` of `solana-pubkey`, so the stub
//! is built with its `serde` impls. No function here uses them: the Lean
//! code that Aeneas writes for the traits of `serde` does not build.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it matches each enum that is in `transparent` of
//! `lusterna-stubs/stubs.toml` on all variants without a wildcard arm. A
//! variant that `LusternaLib` lacks or has in addition then fails the Lean
//! build. A new type in `transparent` needs such a function here.
//!
//! Note: This needs to be kept in sync with the solana_pubkey stub and the
//! corresponding Lean models in LusternaLib.

use std::str::FromStr;

use solana_pubkey::{ParsePubkeyError, Pubkey, PubkeyError};

solana_pubkey::declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

pub fn program_id() -> Pubkey {
    id()
}

pub fn is_program_id(key: &Pubkey) -> bool {
    check_id(key)
}

pub fn from_bytes(bytes: [u8; 32]) -> Pubkey {
    Pubkey::new_from_array(bytes)
}

pub fn from_array(bytes: [u8; 32]) -> Pubkey {
    Pubkey::from(bytes)
}

pub fn from_const_str() -> Pubkey {
    Pubkey::from_str_const("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx")
}

pub fn key_bytes(key: &Pubkey) -> [u8; 32] {
    key.to_bytes()
}

pub fn parse(s: &str) -> Result<Pubkey, ParsePubkeyError> {
    Pubkey::from_str(s)
}

/// Matches every variant of `ParsePubkeyError`.
pub fn parse_error_index(error: &ParsePubkeyError) -> u32 {
    match error {
        ParsePubkeyError::WrongSize => 0,
        ParsePubkeyError::Invalid => 1,
    }
}

/// Matches every variant of `PubkeyError`.
pub fn variant_index(error: &PubkeyError) -> u32 {
    match error {
        PubkeyError::MaxSeedLengthExceeded => 0,
        PubkeyError::InvalidSeeds => 1,
        PubkeyError::IllegalOwner => 2,
    }
}

pub const TREASURY: Pubkey = solana_pubkey::pubkey!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

pub const TREASURY_BYTES: [u8; 32] = TREASURY.to_bytes();

pub fn treasury_bytes() -> [u8; 32] {
    TREASURY_BYTES
}

pub fn is_treasury(key: &Pubkey) -> bool {
    *key == TREASURY
}

pub fn is_owner(owner: &Pubkey, signer: &Pubkey) -> bool {
    owner == signer
}

pub fn default_key() -> Pubkey {
    Pubkey::default()
}

pub fn copy_key(key: &Pubkey) -> Pubkey {
    key.clone()
}

pub fn vault_address(owner: &Pubkey, program_id: &Pubkey) -> (Pubkey, u8) {
    Pubkey::find_program_address(&[b"vault", owner.as_ref()], program_id)
}

pub fn try_vault_address(owner: &Pubkey, program_id: &Pubkey) -> Option<(Pubkey, u8)> {
    Pubkey::try_find_program_address(&[b"vault", owner.as_ref()], program_id)
}

pub fn vault_address_with_bump(
    owner: &Pubkey,
    bump: u8,
    program_id: &Pubkey,
) -> Result<Pubkey, PubkeyError> {
    Pubkey::create_program_address(&[b"vault", owner.as_ref(), &[bump]], program_id)
}

/// Writes the borsh 0.10 bytes of `key` to `out`.
pub fn write_borsh0_10(key: &Pubkey, out: &mut Vec<u8>) -> bool {
    borsh0_10::BorshSerialize::serialize(key, out).is_ok()
}

/// Reads a key from its borsh 0.10 bytes.
pub fn read_borsh0_10(mut data: &[u8]) -> Option<Pubkey> {
    borsh0_10::BorshDeserialize::deserialize(&mut data).ok()
}

/// Writes the borsh 1 bytes of `key` to `out`.
pub fn write_borsh(key: &Pubkey, out: &mut Vec<u8>) -> bool {
    borsh::BorshSerialize::serialize(key, out).is_ok()
}

/// Reads a key from its borsh 1 bytes.
pub fn read_borsh(mut data: &[u8]) -> Option<Pubkey> {
    borsh::BorshDeserialize::deserialize(&mut data).ok()
}

/// The bytes of `key`, read through its `Pod` impl.
pub fn pod_bytes(key: &Pubkey) -> &[u8] {
    bytemuck::bytes_of(key)
}

/// The all-zero key of the `Zeroable` impl.
pub fn zeroed_key() -> Pubkey {
    bytemuck::Zeroable::zeroed()
}
