#!/usr/bin/env bash
set -eo pipefail
unset RUST_LOG

ENTRYPOINTS=('crate::state::Vault::new' 'crate::state::Vault::deposit' 'crate::state::Vault::redeem' 'crate::state::Vault::add_rewards' 'crate::state::Vault::slash')
OPAQUE=('{impl core::fmt::Debug for _}' '{impl core::fmt::Display for _}' '{impl core::fmt::LowerHex for _}' '{impl core::fmt::UpperHex for _}' '{impl core::fmt::Binary for _}' '{impl core::fmt::Octal for _}' '{impl core::fmt::LowerExp for _}' '{impl core::fmt::UpperExp for _}' '{impl core::fmt::Pointer for _}' '{impl core::error::Error for _}' '{impl alloc::string::ToString for _}' 'core::mem::size_of' 'core::any::type_name' 'alloc::fmt::format' 'solana_program::pubkey::_::create_program_address' 'solana_program::pubkey::_::find_program_address' 'solana_program::pubkey::_::try_find_program_address' 'solana_pubkey::_::create_program_address' 'solana_pubkey::_::find_program_address' 'solana_pubkey::_::try_find_program_address' 'solana_address::syscalls::_::create_program_address' 'solana_address::syscalls::_::find_program_address' 'solana_address::syscalls::_::try_find_program_address' 'spl_associated_token_account::get_associated_token_address' 'spl_associated_token_account::get_associated_token_address_with_program_id' 'spl_associated_token_account_interface::address::get_associated_token_address' 'spl_associated_token_account_interface::address::get_associated_token_address_with_program_id' 'solana_program::pubkey::Pubkey' 'anchor_lang::accounts::account_loader::AccountLoader' 'anchor_lang::accounts::account_loader::_::load' 'anchor_lang::accounts::account_loader::_::load_mut' 'anchor_lang::accounts::account_loader::_::try_from' '{impl anchor_lang::Key for anchor_lang::accounts::account_loader::AccountLoader<_, _>}' 'fixed' 'uint')
CHARON_ARGS=('--sysroot' 'default')
CARGO_ARGS=('-Zlockfile-path' '--config' 'resolver.lockfile-path="lusterna/charon/Cargo.lock"' '--config' 'patch.crates-io.fixed.path="/Users/kel/src/lusterna/lusterna.worktrees/kel-rust-rewrite/lusterna-stubs/fixed"' '--config' 'patch.crates-io.fixed-macro-impl.path="/Users/kel/src/lusterna/lusterna.worktrees/kel-rust-rewrite/lusterna-stubs/fixed-macro-impl"' '--config' 'patch.crates-io.uint.path="/Users/kel/src/lusterna/lusterna.worktrees/kel-rust-rewrite/lusterna-stubs/uint"')

cd "$(dirname "$0")/.."
source lusterna/extract-args.sh

args=()
for p in "${ENTRYPOINTS[@]}"; do args+=(--start-from "$p"); done
for p in "${OPAQUE[@]}"; do args+=(--opaque "$p"); done
mkdir -p 'lusterna/charon' && cp 'Cargo.lock' 'lusterna/charon/Cargo.lock'

export RUSTC="$PWD/lusterna/rustc"
charon cargo --preset=aeneas "${CHARON_ARGS[@]}" "${EXTRA_CHARON_ARGS[@]}" "${args[@]}" --dest-file "$PWD/lusterna/extraction.llbc" -- --release --features lusterna "${CARGO_ARGS[@]}" "${EXTRA_CARGO_ARGS[@]}"
aeneas -backend lean -split-files -subdir Extraction "${EXTRA_AENEAS_ARGS[@]}" -dest lusterna/lean lusterna/extraction.llbc