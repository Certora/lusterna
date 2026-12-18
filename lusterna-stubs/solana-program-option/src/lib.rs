//! Stub of the `solana-program-option` crate, versions 0.0.2 to 3.1.0, in the
//! Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program-option`. The type is written out. The functions have no
//! body, and the Lean model gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_program_option`:
//!
//! - `COption` with `Clone`, `Copy`, `Debug`, `Default`, `PartialEq` and `Eq`
//! - `COption::{is_some, is_none, contains, expect, unwrap, unwrap_or,
//!   unwrap_or_default, ok_or, and, or, xor, replace, transpose, flatten}`
//! - `From<T>` and `From<Option<T>>` for `COption<T>`, and `From<COption<T>>`
//!   for `Option<T>`
//!
//! # Changes
//!
//! These items differ from `solana_program_option` in more than their bodies:
//!
//! - The feature `nullable` exists in every version, where the real crate has
//!   it from 3.1.0 on.

#[repr(C)]
#[derive(Copy, PartialEq, Eq, Debug)]
pub enum COption<T> {
    None,
    Some(T),
}

impl<T> COption<T> {
    pub fn is_some(&self) -> bool {
        unimplemented!()
    }

    pub fn is_none(&self) -> bool {
        unimplemented!()
    }

    pub fn contains<U>(&self, _x: &U) -> bool
    where
        U: PartialEq<T>,
    {
        unimplemented!()
    }

    pub fn expect(self, _msg: &str) -> T {
        unimplemented!()
    }

    pub fn unwrap(self) -> T {
        unimplemented!()
    }

    pub fn unwrap_or(self, _def: T) -> T {
        unimplemented!()
    }

    pub fn ok_or<E>(self, _err: E) -> Result<T, E> {
        unimplemented!()
    }

    pub fn and<U>(self, _optb: COption<U>) -> COption<U> {
        unimplemented!()
    }

    pub fn or(self, _optb: COption<T>) -> COption<T> {
        unimplemented!()
    }

    pub fn xor(self, _optb: COption<T>) -> COption<T> {
        unimplemented!()
    }

    pub fn replace(&mut self, _value: T) -> COption<T> {
        unimplemented!()
    }
}

impl<T: Default> COption<T> {
    pub fn unwrap_or_default(self) -> T {
        unimplemented!()
    }
}

impl<T, E> COption<Result<T, E>> {
    pub fn transpose(self) -> Result<COption<T>, E> {
        unimplemented!()
    }
}

impl<T: Clone> Clone for COption<T> {
    fn clone(&self) -> Self {
        unimplemented!()
    }
}

impl<T> Default for COption<T> {
    fn default() -> COption<T> {
        unimplemented!()
    }
}

impl<T> From<T> for COption<T> {
    fn from(_val: T) -> COption<T> {
        unimplemented!()
    }
}

impl<T> COption<COption<T>> {
    pub fn flatten(self) -> COption<T> {
        unimplemented!()
    }
}

impl<T> From<Option<T>> for COption<T> {
    fn from(_option: Option<T>) -> Self {
        unimplemented!()
    }
}

impl<T> From<COption<T>> for Option<T> {
    fn from(_coption: COption<T>) -> Self {
        unimplemented!()
    }
}
