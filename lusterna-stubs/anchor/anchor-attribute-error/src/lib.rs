//! Stub of the `anchor-attribute-error` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[error_code]` emits the enum, with `#[msg]` stripped, and its
//!   conversion into `anchor_lang::error::Error`. The conversion is kept as
//!   implementation with the real codes
//!   (`anchor_lang::error::ERROR_CODE_OFFSET + <index>`, or `offset = <expr>`
//!   in its place), because `err!` and `require!` call it: the codes reach
//!   the extraction, and a theorem about an error result sees them.
//!
//! # Changes
//!
//! The conversion leaves the error name and message empty. The real macro
//! also emits a `Display` impl, a `name` method and a conversion into `u32`.
//! The stub drops them. The enum derives `Clone` and `Copy`, not `Debug`.

use proc_macro::TokenStream;
use quote::quote;
use syn::parse_macro_input;

#[proc_macro_attribute]
pub fn error_code(attr: TokenStream, item: TokenStream) -> TokenStream {
    let offset = if attr.is_empty() {
        quote!(anchor_lang::error::ERROR_CODE_OFFSET)
    } else {
        let name_value = parse_macro_input!(attr as syn::MetaNameValue);
        let value = name_value.value;
        quote!(#value)
    };
    let mut e = parse_macro_input!(item as syn::ItemEnum);
    let name = e.ident.clone();
    let mut arms = Vec::new();
    for (i, variant) in e.variants.iter_mut().enumerate() {
        variant.attrs.retain(|a| !a.path().is_ident("msg"));
        let ident = &variant.ident;
        let i = i as u32;
        arms.push(quote!(#name::#ident => #offset + #i));
    }
    quote! {
        #[derive(Clone, Copy)]
        #e
        impl From<#name> for anchor_lang::error::Error {
            fn from(e: #name) -> Self {
                let error_code_number = match e { #(#arms,)* };
                anchor_lang::error::Error::AnchorError(Box::new(anchor_lang::error::AnchorError {
                    error_name: "",
                    error_code_number,
                    error_msg: "",
                    error_origin: None,
                    compared_values: None,
                }))
            }
        }
    }
    .into()
}
