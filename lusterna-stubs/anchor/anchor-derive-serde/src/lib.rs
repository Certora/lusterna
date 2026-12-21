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
//! - `#[derive(AnchorSerialize)]` and `#[derive(AnchorDeserialize)]` emit the
//!   impls of `borsh::BorshSerialize` and `borsh::BorshDeserialize` that the
//!   real derives emit, written by the real `borsh-derive-internal` 0.10.
//!
//! # Changes
//!
//! - The impls have no `where` clause on a type without a type parameter of
//!   the item, such as `u64: borsh::ser::BorshSerialize`. Aeneas does not
//!   translate an impl with such a clause unless a function uses the impl.
//! - The impls are those of `borsh` 0.10 in every version. The real derives
//!   of 0.29.0 also work with `borsh` 0.9.
//! - There is no `#[derive(Lazy)]`.

use borsh_derive_internal::*;
use proc_macro::TokenStream;
use proc_macro2::{Span, TokenStream as TokenStream2, TokenTree};
use quote::ToTokens;
use syn::{Generics, Ident, Item, WherePredicate};

#[proc_macro_derive(AnchorSerialize, attributes(borsh_skip))]
pub fn anchor_serialize(input: TokenStream) -> TokenStream {
    let cratename = Ident::new("borsh", Span::call_site());
    let item: Item = syn::parse(input).unwrap();
    let (res, generics) = match &item {
        Item::Struct(item) => (struct_ser(item, cratename), &item.generics),
        Item::Enum(item) => (enum_ser(item, cratename), &item.generics),
        Item::Union(item) => (union_ser(item, cratename), &item.generics),
        // Derive macros can only be defined on structs, enums, and unions.
        _ => unreachable!(),
    };
    without_closed_clauses(res, generics)
}

#[proc_macro_derive(AnchorDeserialize, attributes(borsh_skip, borsh_init))]
pub fn borsh_deserialize(input: TokenStream) -> TokenStream {
    let cratename = Ident::new("borsh", Span::call_site());
    let item: Item = syn::parse(input).unwrap();
    let (res, generics) = match &item {
        Item::Struct(item) => (struct_de(item, cratename), &item.generics),
        Item::Enum(item) => (enum_de(item, cratename), &item.generics),
        Item::Union(item) => (union_de(item, cratename), &item.generics),
        // Derive macros can only be defined on structs, enums, and unions.
        _ => unreachable!(),
    };
    without_closed_clauses(res, generics)
}

/// The impls in `res`, without the `where` predicates whose bounded type
/// names no type parameter of `generics`.
fn without_closed_clauses(res: syn::Result<TokenStream2>, generics: &Generics) -> TokenStream {
    let tokens = match res {
        Ok(tokens) => tokens,
        Err(err) => return err.to_compile_error().into(),
    };
    let params: Vec<String> = generics
        .type_params()
        .map(|param| param.ident.to_string())
        .collect();
    let mut file: syn::File = syn::parse2(tokens).unwrap();
    for item in &mut file.items {
        let Item::Impl(item) = item else { continue };
        let Some(clause) = &mut item.generics.where_clause else {
            continue;
        };
        clause.predicates = std::mem::take(&mut clause.predicates)
            .into_iter()
            .filter(|predicate| match predicate {
                WherePredicate::Type(predicate) => {
                    names_param(predicate.bounded_ty.to_token_stream(), &params)
                }
                _ => true,
            })
            .collect();
    }
    file.into_token_stream().into()
}

/// Whether `tokens` has an identifier that is in `params`.
fn names_param(tokens: TokenStream2, params: &[String]) -> bool {
    tokens.into_iter().any(|tree| match tree {
        TokenTree::Ident(ident) => params.contains(&ident.to_string()),
        TokenTree::Group(group) => names_param(group.stream(), params),
        _ => false,
    })
}
