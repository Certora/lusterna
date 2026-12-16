//! Stub of the `anchor-attribute-event` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[event]` keeps the struct, with `#[index]` stripped from its fields,
//!   and adds the serde derives, so the program can build the event values.
//! - `#[event_cpi]` returns its input.
//! - `emit!` and `emit_cpi!` expand to nothing. Logging is not observable by
//!   the program, so nothing is kept.
//!
//! # Changes
//!
//! - `#[event]` emits no `Discriminator` impl.
//! - `#[event_cpi]` adds no event authority accounts to the accounts struct.
//! - `emit!` and `emit_cpi!` do not evaluate their arguments, like the `msg!`
//!   of the `solana-program` stub.

use proc_macro::TokenStream;
use quote::quote;
use syn::parse_macro_input;

#[proc_macro_attribute]
pub fn event(_attr: TokenStream, item: TokenStream) -> TokenStream {
    let mut s = parse_macro_input!(item as syn::ItemStruct);
    for field in s.fields.iter_mut() {
        field.attrs.retain(|a| !a.path().is_ident("index"));
    }
    quote! {
        #[derive(anchor_lang::AnchorSerialize, anchor_lang::AnchorDeserialize)]
        #s
    }
    .into()
}

#[proc_macro_attribute]
pub fn event_cpi(_attr: TokenStream, item: TokenStream) -> TokenStream {
    item
}

#[proc_macro]
pub fn emit(_input: TokenStream) -> TokenStream {
    TokenStream::new()
}

#[proc_macro]
pub fn emit_cpi(_input: TokenStream) -> TokenStream {
    TokenStream::new()
}
