//! Stub of the `solana-account-info` crate, versions 2.1 to 2.3, in the
//! Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-account-info`. The types are written out. The functions have no
//! body, and the Lean model gives them their meaning.
//!
//! # Versions
//!
//! `build.rs` sets the cfg `account_info_2_3` if the version of this crate
//! is 2.3 or later. An item with `#[cfg(account_info_2_3)]` exists only
//! then. This is `AccountInfo::resize`, which 2.3.0 has and 2.2.1 does not.
//!
//! # Items
//!
//! The stub has these items of `solana_account_info`:
//!
//! - `AccountInfo` with `lamports`, `data_len`, `data_is_empty`,
//!   `try_borrow_lamports`, `try_borrow_mut_lamports`, `try_borrow_data`,
//!   `try_borrow_mut_data`, `assign`, `realloc`, `resize`,
//!   `AsRef<AccountInfo>`, `Clone` and `Debug`
//! - `next_account_info`
//!
//! # Changes
//!
//! These items differ from `solana_account_info` in more than their bodies:
//!
//! - `AccountInfo` holds its lamports and its data as values, in the types
//!   `Lamports` and `Data` of this crate, not as `&mut u64` and `&mut [u8]`.
//!   So `AccountInfo<'a>` is covariant in `'a`, where the real one is
//!   invariant, and the stub accepts some programs that do not compile
//!   against `solana_account_info`.
//! - The `try_borrow_*` methods of `AccountInfo` return `Ref` and `RefMut`
//!   of this crate, not those of `std::cell`.
//! - `AccountInfo::realloc` is not deprecated in 2.3.

use std::{
    cell::RefCell,
    marker::PhantomData,
    ops::{Deref, DerefMut},
    rc::Rc,
};

use solana_program_error::ProgramError;
use solana_pubkey::Pubkey;

/// A shared borrow of the lamports or the data of an account.
pub struct Ref<'a, T>(PhantomData<&'a T>);

impl<'a, T> Deref for Ref<'a, T> {
    type Target = T;
    fn deref(&self) -> &T {
        unimplemented!()
    }
}

/// A mutable borrow of the lamports or the data of an account.
pub struct RefMut<'a, T>(PhantomData<&'a T>);

impl<'a, T> Deref for RefMut<'a, T> {
    type Target = T;
    fn deref(&self) -> &T {
        unimplemented!()
    }
}

impl<'a, T> DerefMut for RefMut<'a, T> {
    fn deref_mut(&mut self) -> &mut T {
        unimplemented!()
    }
}

/// The lamports of an account, held by value.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Lamports(pub u64);

impl Deref for Lamports {
    type Target = u64;
    fn deref(&self) -> &u64 {
        unimplemented!()
    }
}

impl DerefMut for Lamports {
    fn deref_mut(&mut self) -> &mut u64 {
        unimplemented!()
    }
}

/// The data of an account, held by value.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Data(pub Vec<u8>);

impl Deref for Data {
    type Target = [u8];
    fn deref(&self) -> &[u8] {
        unimplemented!()
    }
}

impl DerefMut for Data {
    fn deref_mut(&mut self) -> &mut [u8] {
        unimplemented!()
    }
}

#[derive(Clone)]
pub struct AccountInfo<'a> {
    pub key: &'a Pubkey,
    pub lamports: Rc<RefCell<Lamports>>,
    pub data: Rc<RefCell<Data>>,
    pub owner: &'a Pubkey,
    pub rent_epoch: u64,
    pub is_signer: bool,
    pub is_writable: bool,
    pub executable: bool,
}

impl std::fmt::Debug for AccountInfo<'_> {
    fn fmt(&self, _f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        unimplemented!()
    }
}

impl<'a> AccountInfo<'a> {
    pub fn lamports(&self) -> u64 {
        unimplemented!()
    }
    pub fn data_len(&self) -> usize {
        unimplemented!()
    }
    pub fn data_is_empty(&self) -> bool {
        unimplemented!()
    }
    pub fn try_borrow_lamports(&self) -> Result<Ref<'_, Lamports>, ProgramError> {
        unimplemented!()
    }
    pub fn try_borrow_mut_lamports(&self) -> Result<RefMut<'_, Lamports>, ProgramError> {
        unimplemented!()
    }
    pub fn try_borrow_data(&self) -> Result<Ref<'_, Data>, ProgramError> {
        unimplemented!()
    }
    pub fn try_borrow_mut_data(&self) -> Result<RefMut<'_, Data>, ProgramError> {
        unimplemented!()
    }
    pub fn realloc(&self, _new_len: usize, _zero_init: bool) -> Result<(), ProgramError> {
        unimplemented!()
    }
    #[cfg(account_info_2_3)]
    pub fn resize(&self, _new_len: usize) -> Result<(), ProgramError> {
        unimplemented!()
    }
    pub fn assign(&self, _new_owner: &Pubkey) {
        unimplemented!()
    }
}

pub fn next_account_info<'a, 'b, I: Iterator<Item = &'a AccountInfo<'b>>>(
    _iter: &mut I,
) -> Result<I::Item, ProgramError> {
    unimplemented!()
}

impl<'a> AsRef<AccountInfo<'a>> for AccountInfo<'a> {
    fn as_ref(&self) -> &AccountInfo<'a> {
        unimplemented!()
    }
}
