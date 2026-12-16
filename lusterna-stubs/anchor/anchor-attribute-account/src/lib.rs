//! Stub of the `anchor-attribute-account` crate in the Charon build of a
//! target crate.
//!
//! A proc macro runs in the build, before Charon, and leaves no item in the
//! extraction, so no Lean model can stand in for it. What a program can
//! observe of an expansion must be emitted as code, which is translated with
//! the crate. In particular the constants these macros bake in, the program
//! id and the discriminators, must carry the real values: the program and
//! every theorem about it can read them.
//!
//! # Macros
//!
//! - `#[account]` adds `Clone`, the serde derives and impls of `Owner`
//!   (returning `crate::ID`), `Discriminator` (the real value, the first 8
//!   bytes of the sha256 of `account:<Name>`), `AccountSerialize` and
//!   `AccountDeserialize`.
//! - `#[account(zero_copy)]` adds `Copy`, `ZeroCopy` and the unsafe `Pod` and
//!   `Zeroable` impls in place of the serde derives.
//! - `#[zero_copy]` adds `Copy`, `Clone` and the unsafe `Pod` and `Zeroable`
//!   impls.
//! - `declare_id!` decodes the base58 id and emits `ID`, `id` and `check_id`.
//!   If the version of this crate is 0.30, it also emits `ID_CONST` and
//!   `id_const`, which the real macro emits from 0.30.1. lusterna writes the
//!   version of the crate in the `Cargo.lock` of the target crate into the
//!   `Cargo.toml` of its copy of this crate.
//! - `pubkey!` decodes the base58 public key into a `Pubkey` expression. The
//!   real crate has it from 0.30.1.
//!
//! # Changes
//!
//! - The serialize and deserialize impls are the empty stub impls: nothing is
//!   serialized.
//! - The `Pod` impls are unsafe, like those of the real `zero_copy(unsafe)`:
//!   the padding check of the `Pod` derive does not run.

use proc_macro::TokenStream;
use quote::quote;
use sha2::{Digest, Sha256};
use syn::parse_macro_input;

/// The impls of `#[account]` and `#[account(zero_copy)]` for the struct `s`.
fn account_impls(s: &syn::ItemStruct, zero_copy: bool) -> proc_macro2::TokenStream {
    let name = &s.ident;
    let (impl_g, ty_g, wh) = s.generics.split_for_impl();
    let discriminator = Sha256::digest(format!("account:{name}"))[..8].to_vec();
    let derive = if zero_copy {
        quote!(#[derive(Clone, Copy)])
    } else {
        quote!(#[derive(Clone, anchor_lang::AnchorSerialize, anchor_lang::AnchorDeserialize)])
    };
    let zc = if zero_copy {
        quote! {
            unsafe impl #impl_g anchor_lang::__private::bytemuck::Pod for #name #ty_g #wh {}
            unsafe impl #impl_g anchor_lang::__private::bytemuck::Zeroable for #name #ty_g #wh {}
            impl #impl_g anchor_lang::ZeroCopy for #name #ty_g #wh {}
        }
    } else {
        quote!()
    };
    quote! {
        #derive
        #s
        impl #impl_g anchor_lang::Owner for #name #ty_g #wh {
            fn owner() -> anchor_lang::prelude::Pubkey {
                crate::ID
            }
        }
        impl #impl_g anchor_lang::Discriminator for #name #ty_g #wh {
            const DISCRIMINATOR: [u8; 8] = [#(#discriminator),*];
        }
        impl #impl_g anchor_lang::AccountSerialize for #name #ty_g #wh {}
        impl #impl_g anchor_lang::AccountDeserialize for #name #ty_g #wh {}
        #zc
    }
}

#[proc_macro_attribute]
pub fn account(attr: TokenStream, item: TokenStream) -> TokenStream {
    let zero_copy = attr.to_string().contains("zero_copy");
    let s = parse_macro_input!(item as syn::ItemStruct);
    account_impls(&s, zero_copy).into()
}

#[proc_macro_attribute]
pub fn zero_copy(_attr: TokenStream, item: TokenStream) -> TokenStream {
    let s = parse_macro_input!(item as syn::ItemStruct);
    let name = &s.ident;
    let (impl_g, ty_g, wh) = s.generics.split_for_impl();
    quote! {
        #[derive(Clone, Copy)]
        #s
        unsafe impl #impl_g anchor_lang::__private::bytemuck::Pod for #name #ty_g #wh {}
        unsafe impl #impl_g anchor_lang::__private::bytemuck::Zeroable for #name #ty_g #wh {}
    }
    .into()
}

#[proc_macro]
pub fn declare_id(item: TokenStream) -> TokenStream {
    let s = parse_macro_input!(item as syn::LitStr);
    let bytes = bs58::decode(s.value())
        .into_vec()
        .expect("`declare_id!` takes a base58 program id");
    let id_const = if env!("CARGO_PKG_VERSION").starts_with("0.30.") {
        quote! {
            pub const ID_CONST: anchor_lang::solana_program::pubkey::Pubkey =
                anchor_lang::solana_program::pubkey::Pubkey::new_from_array([#(#bytes),*]);
            pub const fn id_const() -> anchor_lang::solana_program::pubkey::Pubkey {
                ID_CONST
            }
        }
    } else {
        quote!()
    };
    quote! {
        pub static ID: anchor_lang::solana_program::pubkey::Pubkey =
            anchor_lang::solana_program::pubkey::Pubkey::new_from_array([#(#bytes),*]);
        pub fn check_id(id: &anchor_lang::solana_program::pubkey::Pubkey) -> bool {
            id == &ID
        }
        pub fn id() -> anchor_lang::solana_program::pubkey::Pubkey {
            ID
        }
        #id_const
    }
    .into()
}

#[proc_macro]
pub fn pubkey(item: TokenStream) -> TokenStream {
    let s = parse_macro_input!(item as syn::LitStr);
    let bytes = bs58::decode(s.value())
        .into_vec()
        .expect("`pubkey!` takes a base58 public key");
    quote! {
        anchor_lang::solana_program::pubkey::Pubkey::new_from_array([#(#bytes),*])
    }
    .into()
}
