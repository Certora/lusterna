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
//!   attributes, so every constraint parses, and emits the bumps struct and
//!   the `Bumps` impl. The bumps struct has a `u8` per account with a `bump`
//!   constraint, and the bumps struct of the inner struct per
//!   field that is another accounts struct. It is kept as implementation
//!   because the handler reads it through `ctx.bumps`. If the version of
//!   this crate is not 0.29, the bump of an `Option` account is an `Option<u8>`,
//!   as in the real crate. lusterna writes the version of the crate in the
//!   `Cargo.lock` of the target crate into the `Cargo.toml` of its copy of
//!   this crate.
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

/// The name of the type of a field, if the field is another accounts struct
/// and not an account, as `Inner` in `pub inner: Inner<'info>`.
fn accounts_struct(ty: &syn::Type) -> Option<&syn::Ident> {
    let syn::Type::Path(p) = ty else { return None };
    let ident = &p.path.segments.last()?.ident;
    let account = matches!(
        ident.to_string().as_str(),
        "Option"
            | "Box"
            | "Sysvar"
            | "AccountInfo"
            | "UncheckedAccount"
            | "AccountLoader"
            | "Account"
            | "Program"
            | "Interface"
            | "InterfaceAccount"
            | "Signer"
            | "SystemAccount"
            | "ProgramData"
    );
    (!account).then_some(ident)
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
                let ident = field.ident.clone().unwrap();
                if let Some(inner) = accounts_struct(&field.ty) {
                    let inner_bumps = format_ident!("{}Bumps", inner);
                    fields.push(quote!(pub #ident: #inner_bumps));
                } else if bump {
                    let option = matches!(
                        &field.ty,
                        syn::Type::Path(p)
                            if p.path.segments.last().is_some_and(|s| s.ident == "Option")
                    );
                    if option && !env!("CARGO_PKG_VERSION").starts_with("0.29.") {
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
