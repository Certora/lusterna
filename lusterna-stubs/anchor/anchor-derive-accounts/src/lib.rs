//! Stub of the `anchor-derive-accounts` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate.
//!
//! # Macros
//!
//! - `#[derive(Accounts)]` declares the `account` and `instruction` helper
//!   attributes, so every constraint parses, and emits the bumps struct (`u8`
//!   per field with a `bump` constraint, `Option<u8>` for an `Option` field)
//!   and the `Bumps` impl. The bumps struct is kept as implementation because
//!   the handler reads it through `ctx.bumps`.
//!
//! # Changes
//!
//! The real derive also generates `try_accounts` and the `ToAccountInfos`,
//! `ToAccountMetas` and `AccountsExit` impls. The stub drops them: the
//! constraints parse but no constraint is checked. The bumps struct derives
//! `Default` and `Clone`, not `Debug`.
//!
//! TODO: emit a check function for each accounts struct, with the
//! check of each constraint and of each account type as code, and let the
//! `#[program]` stub call it at the start of each handler. The extraction of
//! a handler then fails where the real program fails, and no theorem has to
//! assume a constraint.

use proc_macro::TokenStream;
use proc_macro2::TokenTree;
use quote::{format_ident, quote};
use syn::{parse_macro_input, Data, DeriveInput, Fields};

/// Whether the token stream of an `#[account(...)]` attribute contains the
/// identifier `bump`, at any nesting depth.
fn has_bump(tokens: proc_macro2::TokenStream) -> bool {
    tokens.into_iter().any(|t| match t {
        TokenTree::Ident(ident) => ident == "bump",
        TokenTree::Group(group) => has_bump(group.stream()),
        _ => false,
    })
}

/// Whether the outermost type of `ty` is `Option`.
fn is_option(ty: &syn::Type) -> bool {
    match ty {
        syn::Type::Path(p) => p.path.segments.last().is_some_and(|s| s.ident == "Option"),
        _ => false,
    }
}

#[proc_macro_derive(Accounts, attributes(account, instruction))]
pub fn derive_accounts(item: TokenStream) -> TokenStream {
    let input = parse_macro_input!(item as DeriveInput);
    let name = &input.ident;
    let bumps = format_ident!("{}Bumps", name);
    let mut fields = Vec::new();
    if let Data::Struct(d) = &input.data {
        if let Fields::Named(f) = &d.fields {
            for field in &f.named {
                let bump = field.attrs.iter().any(|a| {
                    a.path().is_ident("account")
                        && a.meta
                            .require_list()
                            .is_ok_and(|l| has_bump(l.tokens.clone()))
                });
                if bump {
                    let ident = field.ident.clone().unwrap();
                    if is_option(&field.ty) {
                        fields.push(quote!(pub #ident: Option<u8>));
                    } else {
                        fields.push(quote!(pub #ident: u8));
                    }
                }
            }
        }
    }
    let (impl_g, ty_g, wh) = input.generics.split_for_impl();
    quote! {
        #[derive(Default, Clone)]
        pub struct #bumps { #(#fields,)* }
        impl #impl_g anchor_lang::Bumps for #name #ty_g #wh {
            type Bumps = #bumps;
        }
    }
    .into()
}
