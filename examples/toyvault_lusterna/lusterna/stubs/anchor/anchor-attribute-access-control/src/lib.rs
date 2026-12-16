//! Stub of the `anchor-attribute-access-control` crate in the Charon build of
//! a target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[access_control(expr)]` inserts `expr?;` at the start of the function
//!   body, like the real macro. The insertion is kept as implementation
//!   because the check is program logic: without it, the extraction of the
//!   handler would lack a check that the program performs on chain.
//!
//! # Changes
//!
//! The attribute accepts one expression, not the space-separated list of the
//! real macro.

use proc_macro::TokenStream;
use quote::quote;
use syn::parse_macro_input;

#[proc_macro_attribute]
pub fn access_control(attr: TokenStream, item: TokenStream) -> TokenStream {
    let expr = parse_macro_input!(attr as syn::Expr);
    let mut f = parse_macro_input!(item as syn::ItemFn);
    let stmts = &f.block.stmts;
    f.block = syn::parse_quote!({ #expr?; #(#stmts)* });
    quote!(#f).into()
}
