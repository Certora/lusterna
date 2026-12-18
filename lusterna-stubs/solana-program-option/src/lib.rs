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
