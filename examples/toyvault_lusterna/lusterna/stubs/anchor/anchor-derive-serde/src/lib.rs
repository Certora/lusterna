//! Stub of the `anchor-derive-serde` crate in the Charon build of a target
//! crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[derive(AnchorSerialize)]` and `#[derive(AnchorDeserialize)]` emit
//!   empty impls of the traits of the `anchor-lang` stub, so the bounds of
//!   the account wrappers hold. `#[borsh]` attributes are accepted and
//!   ignored.
//!
//! # Changes
//!
//! The real derives are the borsh derives, and the real traits are the borsh
//! traits. The stub impls serialize nothing.

use proc_macro::TokenStream;
use quote::quote;
use syn::{parse_macro_input, DeriveInput};

#[proc_macro_derive(AnchorSerialize, attributes(borsh))]
pub fn derive_anchor_serialize(item: TokenStream) -> TokenStream {
    let input = parse_macro_input!(item as DeriveInput);
    let name = &input.ident;
    let (impl_g, ty_g, wh) = input.generics.split_for_impl();
    quote!(impl #impl_g anchor_lang::AnchorSerialize for #name #ty_g #wh {}).into()
}

#[proc_macro_derive(AnchorDeserialize, attributes(borsh))]
pub fn derive_anchor_deserialize(item: TokenStream) -> TokenStream {
    let input = parse_macro_input!(item as DeriveInput);
    let name = &input.ident;
    let (impl_g, ty_g, wh) = input.generics.split_for_impl();
    quote!(impl #impl_g anchor_lang::AnchorDeserialize for #name #ty_g #wh {}).into()
}
