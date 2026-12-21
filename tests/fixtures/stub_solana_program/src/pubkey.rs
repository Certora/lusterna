use std::str::FromStr;

use solana_program::pubkey::{ParsePubkeyError, Pubkey, PubkeyError};

pub fn from_bytes(bytes: [u8; 32]) -> Pubkey {
    Pubkey::new_from_array(bytes)
}

pub fn from_array(bytes: [u8; 32]) -> Pubkey {
    Pubkey::from(bytes)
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

pub const TREASURY: Pubkey = solana_program::pubkey!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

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

/// Writes the borsh 0.9 bytes of `key` to `out`.
pub fn write_borsh0_9(key: &Pubkey, out: &mut Vec<u8>) -> bool {
    borsh0_9::BorshSerialize::serialize(key, out).is_ok()
}

/// Reads a key from its borsh 0.9 bytes.
pub fn read_borsh0_9(mut data: &[u8]) -> Option<Pubkey> {
    borsh0_9::BorshDeserialize::deserialize(&mut data).ok()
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
