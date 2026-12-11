//! Stub of the `anchor-attribute-constant` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[constant]` returns its input. The constant itself is the program's
//!   code, so the stub emits nothing.
//!
//! # Changes
//!
//! The real macro also registers the constant for the IDL. The stub builds
//! no IDL.

use proc_macro::TokenStream;

#[proc_macro_attribute]
pub fn constant(_attr: TokenStream, item: TokenStream) -> TokenStream {
    item
}
