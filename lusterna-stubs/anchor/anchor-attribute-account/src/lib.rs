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
//!   `AccountDeserialize`. If the version of this crate is not 0.29 or 0.30,
//!   `DISCRIMINATOR` is a `&'static [u8]`, and the argument
//!   `discriminator = <expr>` sets it. It also adds the functions
//!   `try_serialize`, `try_deserialize` and `try_deserialize_unchecked` to
//!   the struct.
//! - `#[account(zero_copy)]` adds `Copy`, `ZeroCopy` and the unsafe `Pod` and
//!   `Zeroable` impls in place of the serde derives, and the functions
//!   `try_deserialize` and `try_deserialize_unchecked`.
//! - `#[zero_copy]` adds `Copy`, `Clone` and the unsafe `Pod` and `Zeroable`
//!   impls.
//! - `declare_id!` decodes the base58 id and emits `ID`, `id` and `check_id`.
//!   If the version of this crate is not 0.29, it also emits `ID_CONST` and
//!   `id_const`, which the real macro emits from 0.30.1. lusterna writes the
//!   version of the crate in the `Cargo.lock` of the target crate into the
//!   `Cargo.toml` of its copy of this crate.
//! - `pubkey!` decodes the base58 public key into a `Pubkey` expression. The
//!   real crate has it from 0.30.1.
//!
//! # Changes
//!
//! - `try_serialize`, `try_deserialize` and `try_deserialize_unchecked` are
//!   functions of the struct, where the real macro writes them as methods of
//!   `AccountSerialize` and `AccountDeserialize`. These traits have no
//!   methods in the `anchor-lang` stubs, and their impls are empty. A call
//!   through a type parameter does not compile against the stub.
//! - `try_deserialize` compares the discriminator as a `&[u8]` in every
//!   version, where the real macro of 0.29 and 0.30 compares a `&[u8; 8]`
//!   with a `&[u8]`.
//! - The `Pod` impls are unsafe, like those of the real `zero_copy(unsafe)`:
//!   the padding check of the `Pod` derive does not run.

use proc_macro::TokenStream;
use quote::quote;
use sha2::{Digest, Sha256};
use syn::parse::{Parse, ParseStream};
use syn::parse_macro_input;

/// The `discriminator` argument of `#[account]`, as the expression that the
/// real macro puts into `DISCRIMINATOR`.
struct DiscriminatorArg(Option<proc_macro2::TokenStream>);

impl Parse for DiscriminatorArg {
    fn parse(input: ParseStream) -> syn::Result<Self> {
        let mut discriminator = None;
        while !input.is_empty() {
            if input.peek(syn::LitStr) {
                // The namespace.
                input.parse::<syn::LitStr>()?;
            } else {
                let name: syn::Ident = input.parse()?;
                if input.peek(syn::token::Paren) {
                    // `zero_copy(unsafe)`.
                    let content;
                    syn::parenthesized!(content in input);
                    content.parse::<proc_macro2::TokenStream>()?;
                } else if input.peek(syn::Token![=]) {
                    input.parse::<syn::Token![=]>()?;
                    let value: syn::Expr = input.parse()?;
                    if name == "discriminator" {
                        discriminator = Some(match &value {
                            syn::Expr::Lit(lit) if matches!(lit.lit, syn::Lit::Int(_)) => {
                                quote!(&[#lit])
                            }
                            syn::Expr::Array(array) => quote!(&#array),
                            expr => quote!(#expr),
                        });
                    }
                }
            }
            if !input.is_empty() {
                input.parse::<syn::Token![,]>()?;
            }
        }
        Ok(Self(discriminator))
    }
}

/// The impls of `#[account]` and `#[account(zero_copy)]` for the struct `s`.
/// `discriminator` is the `discriminator` argument, which the real macro has
/// from 0.31.0.
fn account_impls(
    s: &syn::ItemStruct,
    zero_copy: bool,
    discriminator: Option<proc_macro2::TokenStream>,
) -> proc_macro2::TokenStream {
    let name = &s.ident;
    let (impl_g, ty_g, wh) = s.generics.split_for_impl();
    let hash = Sha256::digest(format!("account:{name}"))[..8].to_vec();
    let version = env!("CARGO_PKG_VERSION");
    let discriminator_const = if !version.starts_with("0.29.") && !version.starts_with("0.30.") {
        let discriminator = discriminator.unwrap_or(quote!(&[#(#hash),*]));
        quote!(const DISCRIMINATOR: &'static [u8] = #discriminator;)
    } else {
        quote!(const DISCRIMINATOR: [u8; 8] = [#(#hash),*];)
    };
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
    let fns = account_fns(s, zero_copy);
    quote! {
        #derive
        #s
        impl #impl_g anchor_lang::Owner for #name #ty_g #wh {
            fn owner() -> anchor_lang::prelude::Pubkey {
                crate::ID
            }
        }
        impl #impl_g anchor_lang::Discriminator for #name #ty_g #wh {
            #discriminator_const
        }
        impl #impl_g anchor_lang::AccountSerialize for #name #ty_g #wh {}
        impl #impl_g anchor_lang::AccountDeserialize for #name #ty_g #wh {}
        #zc
        #fns
    }
}

/// The functions `try_serialize`, `try_deserialize` and
/// `try_deserialize_unchecked` of the struct `s`, with the bodies that the
/// real macro gives the methods of `AccountSerialize` and
/// `AccountDeserialize`. A zero copy struct has no `try_serialize`.
fn account_fns(s: &syn::ItemStruct, zero_copy: bool) -> proc_macro2::TokenStream {
    let name = &s.ident;
    let name_str = name.to_string();
    let (impl_g, ty_g, wh) = s.generics.split_for_impl();
    let version = env!("CARGO_PKG_VERSION");
    // `DISCRIMINATOR` as a `&[u8]`.
    let disc = if !version.starts_with("0.29.") && !version.starts_with("0.30.") {
        quote!(<Self as anchor_lang::Discriminator>::DISCRIMINATOR)
    } else {
        quote!(&<Self as anchor_lang::Discriminator>::DISCRIMINATOR)
    };
    let try_deserialize = quote! {
        pub fn try_deserialize(buf: &mut &[u8]) -> anchor_lang::Result<Self> {
            let disc: &[u8] = #disc;
            if buf.len() < disc.len() {
                return Err(anchor_lang::error::ErrorCode::AccountDiscriminatorNotFound.into());
            }
            let given_disc = &buf[..disc.len()];
            if disc != given_disc {
                return Err(anchor_lang::error!(anchor_lang::error::ErrorCode::AccountDiscriminatorMismatch).with_account_name(#name_str));
            }
            Self::try_deserialize_unchecked(buf)
        }
    };
    if zero_copy {
        quote! {
            impl #impl_g #name #ty_g #wh {
                #try_deserialize

                pub fn try_deserialize_unchecked(buf: &mut &[u8]) -> anchor_lang::Result<Self> {
                    let disc: &[u8] = #disc;
                    let data: &[u8] = &buf[disc.len()..];
                    let account = anchor_lang::__private::bytemuck::from_bytes(data);
                    Ok(*account)
                }
            }
        }
    } else {
        quote! {
            impl #impl_g #name #ty_g #wh {
                pub fn try_serialize<W: std::io::Write>(&self, writer: &mut W) -> anchor_lang::Result<()> {
                    if writer.write_all(#disc).is_err() {
                        return Err(anchor_lang::error::ErrorCode::AccountDidNotSerialize.into());
                    }
                    if anchor_lang::AnchorSerialize::serialize(self, writer).is_err() {
                        return Err(anchor_lang::error::ErrorCode::AccountDidNotSerialize.into());
                    }
                    Ok(())
                }

                #try_deserialize

                pub fn try_deserialize_unchecked(buf: &mut &[u8]) -> anchor_lang::Result<Self> {
                    let disc: &[u8] = #disc;
                    let mut data: &[u8] = &buf[disc.len()..];
                    anchor_lang::AnchorDeserialize::deserialize(&mut data)
                        .map_err(|_| anchor_lang::error::ErrorCode::AccountDidNotDeserialize.into())
                }
            }
        }
    }
}

#[proc_macro_attribute]
pub fn account(attr: TokenStream, item: TokenStream) -> TokenStream {
    let zero_copy = attr.to_string().contains("zero_copy");
    let version = env!("CARGO_PKG_VERSION");
    let discriminator = if !version.starts_with("0.29.") && !version.starts_with("0.30.") {
        parse_macro_input!(attr as DiscriminatorArg).0
    } else {
        None
    };
    let s = parse_macro_input!(item as syn::ItemStruct);
    account_impls(&s, zero_copy, discriminator).into()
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
    let id_const = if !env!("CARGO_PKG_VERSION").starts_with("0.29.") {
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
