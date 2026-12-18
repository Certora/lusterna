//! Stub of the `anchor-attribute-program` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[program]` returns its input. Nothing it could emit is observable by the
//!   program itself, so the stub emits nothing.
//! - `#[instruction]` returns its input, like the real macro. The real crate
//!   has it from 0.31.0.
//!
//! # Changes
//!
//! The real macro also generates the program entrypoint, the instruction
//! dispatch and the `instruction` and `accounts` modules. The stub drops
//! them: the handlers become the entrypoints of the extraction, and a program
//! that uses the generated modules does not compile.
//!
//! The real dispatch checks the constraints of the accounts struct before it
//! calls a handler. The stub handlers run without these checks.
//! TODO: insert, at the start of each handler, a call of a check
//! function that the `#[derive(Accounts)]` stub emits for its accounts
//! struct.

use proc_macro::TokenStream;

#[proc_macro_attribute]
pub fn program(_attr: TokenStream, item: TokenStream) -> TokenStream {
    item
}

#[proc_macro_attribute]
pub fn instruction(_attr: TokenStream, item: TokenStream) -> TokenStream {
    item
}
