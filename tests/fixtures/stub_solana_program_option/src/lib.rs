//! Fixture of `tests/stubbing.rs` for the `solana-program-option` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of
//! `solana-program-option` and deletes the types of the stub from
//! `Types.lean`, so the Lean code builds only if `LusternaLib` defines every
//! `solana_program_option` item that this crate uses, with the type that
//! Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each variant of an enum that is in
//! `transparent` of `lusterna-stubs/stubs.toml`, and matches the enum on all
//! variants without a wildcard arm. A new type in `transparent` needs such a
//! function here.
//!
//! Note: This needs to be kept in sync with the solana_program_option stub
//! and the corresponding Lean models in LusternaLib.

use solana_program_option::COption;

/// Builds `COption::Some`.
pub fn build_some(value: u64) -> COption<u64> {
    COption::Some(value)
}

/// Builds `COption::None`.
pub fn build_none() -> COption<u64> {
    COption::None
}

/// Returns the value, or the default if there is none.
pub fn value_or(option: COption<u64>, default: u64) -> u64 {
    match option {
        COption::None => default,
        COption::Some(value) => value,
    }
}

pub fn clone_option(option: &COption<Vec<u8>>) -> COption<Vec<u8>> {
    option.clone()
}

pub fn copy_option(option: &COption<u64>) -> COption<u64> {
    *option
}

pub fn same_option(a: &COption<u64>, b: &COption<u64>) -> bool {
    a == b
}

pub fn default_option() -> COption<u64> {
    COption::default()
}

pub fn is_some(option: &COption<u64>) -> bool {
    option.is_some()
}

pub fn is_none(option: &COption<u64>) -> bool {
    option.is_none()
}

pub fn contains(option: &COption<u64>, value: &u64) -> bool {
    option.contains(value)
}

pub fn expect(option: COption<u64>) -> u64 {
    option.expect("no value")
}

pub fn unwrap(option: COption<u64>) -> u64 {
    option.unwrap()
}

pub fn unwrap_or(option: COption<u64>, default: u64) -> u64 {
    option.unwrap_or(default)
}

pub fn unwrap_or_default(option: COption<u64>) -> u64 {
    option.unwrap_or_default()
}

pub fn ok_or(option: COption<u64>, error: u8) -> Result<u64, u8> {
    option.ok_or(error)
}

pub fn and(a: COption<u64>, b: COption<u8>) -> COption<u8> {
    a.and(b)
}

pub fn or(a: COption<u64>, b: COption<u64>) -> COption<u64> {
    a.or(b)
}

pub fn xor(a: COption<u64>, b: COption<u64>) -> COption<u64> {
    a.xor(b)
}

/// Puts the value into the option and returns the old option.
pub fn replace(option: &mut COption<u64>, value: u64) -> COption<u64> {
    option.replace(value)
}

pub fn transpose(option: COption<Result<u64, u8>>) -> Result<COption<u64>, u8> {
    option.transpose()
}

pub fn flatten(option: COption<COption<u64>>) -> COption<u64> {
    option.flatten()
}

pub fn from_value(value: u64) -> COption<u64> {
    COption::from(value)
}

pub fn from_option(option: Option<u64>) -> COption<u64> {
    COption::from(option)
}

pub fn into_option(option: COption<u64>) -> Option<u64> {
    option.into()
}
