#!/usr/bin/env bash
set -eo pipefail
unset RUST_LOG

ENTRYPOINTS=('crate::operations')
OPAQUE=('{impl core::fmt::Debug for _}' '{impl core::fmt::Display for _}' '{impl core::fmt::LowerHex for _}' '{impl core::fmt::UpperHex for _}' '{impl core::fmt::Binary for _}' '{impl core::fmt::Octal for _}' '{impl core::fmt::LowerExp for _}' '{impl core::fmt::UpperExp for _}' '{impl core::fmt::Pointer for _}' '{impl core::error::Error for _}' '{impl alloc::string::ToString for _}' 'core::mem::size_of' 'core::any::type_name' 'alloc::fmt::format' 'solana_program::pubkey::_::create_program_address' 'solana_program::pubkey::_::find_program_address' 'solana_program::pubkey::_::try_find_program_address' 'solana_pubkey::_::create_program_address' 'solana_pubkey::_::find_program_address' 'solana_pubkey::_::try_find_program_address' 'solana_address::syscalls::_::create_program_address' 'solana_address::syscalls::_::find_program_address' 'solana_address::syscalls::_::try_find_program_address' 'spl_associated_token_account::get_associated_token_address' 'spl_associated_token_account::get_associated_token_address_with_program_id' 'spl_associated_token_account_interface::address::get_associated_token_address' 'spl_associated_token_account_interface::address::get_associated_token_address_with_program_id' 'solana_program::pubkey::Pubkey' 'anchor_lang' 'solana_program')
CHARON_ARGS=('--sysroot' 'default' '--include' 'anchor_lang::context::Context' '--include' 'anchor_lang::context::CpiContext' '--include' 'anchor_lang::error::ErrorCode' '--include' 'anchor_lang::error::Error' '--include' 'anchor_lang::error::AnchorError' '--include' 'anchor_lang::error::ProgramErrorWithOrigin' '--include' 'anchor_lang::error::ErrorOrigin' '--include' 'anchor_lang::error::Source' '--include' 'anchor_lang::error::ComparedValues' '--include' 'anchor_lang::system_program::Allocate' '--include' 'anchor_lang::system_program::Assign' '--include' 'anchor_lang::system_program::CreateAccount' '--include' 'anchor_lang::system_program::Transfer' '--include' 'solana_program::account_info::AccountInfo' '--include' 'solana_program::account_info::Lamports' '--include' 'solana_program::account_info::Data' '--include' 'solana_program::clock::Clock' '--include' 'solana_program::program_error::ProgramError' '--include' 'solana_program::pubkey::PubkeyError' '--include' 'solana_program::pubkey::ParsePubkeyError' '--include' 'solana_program::instruction::Instruction' '--include' 'solana_program::instruction::AccountMeta')
CARGO_ARGS=('-Zlockfile-path' '--config' 'resolver.lockfile-path="lusterna/charon/Cargo.lock"' '--config' 'patch.crates-io.anchor-lang.path="lusterna/stubs/anchor/anchor-lang"' '--config' 'patch.crates-io.anchor-attribute-access-control.path="lusterna/stubs/anchor/anchor-attribute-access-control"' '--config' 'patch.crates-io.anchor-attribute-account.path="lusterna/stubs/anchor/anchor-attribute-account"' '--config' 'patch.crates-io.anchor-attribute-constant.path="lusterna/stubs/anchor/anchor-attribute-constant"' '--config' 'patch.crates-io.anchor-attribute-error.path="lusterna/stubs/anchor/anchor-attribute-error"' '--config' 'patch.crates-io.anchor-attribute-event.path="lusterna/stubs/anchor/anchor-attribute-event"' '--config' 'patch.crates-io.anchor-attribute-program.path="lusterna/stubs/anchor/anchor-attribute-program"' '--config' 'patch.crates-io.anchor-derive-accounts.path="lusterna/stubs/anchor/anchor-derive-accounts"' '--config' 'patch.crates-io.anchor-derive-serde.path="lusterna/stubs/anchor/anchor-derive-serde"' '--config' 'patch.crates-io.solana-program.path="lusterna/stubs/solana-program"')

cd "$(dirname "$0")/.."
source lusterna/extract-args.sh

args=()
for p in "${ENTRYPOINTS[@]}"; do args+=(--start-from "$p"); done
for p in "${OPAQUE[@]}"; do args+=(--opaque "$p"); done
mkdir -p 'lusterna/charon' && cp 'Cargo.lock' 'lusterna/charon/Cargo.lock'

export RUSTC="$PWD/lusterna/rustc"

# Run Charon
charon cargo --preset=aeneas "${CHARON_ARGS[@]}" "${EXTRA_CHARON_ARGS[@]}" "${args[@]}" --dest-file "$PWD/lusterna/extraction.llbc" -- --release --features lusterna "${CARGO_ARGS[@]}" "${EXTRA_CARGO_ARGS[@]}"

# Run Aeneas
aeneas -backend lean -split-files -subdir Extraction "${EXTRA_AENEAS_ARGS[@]}" -dest lusterna/lean lusterna/extraction.llbc

# Delete extraction for Lean types that Lusterna provides models for
lusterna/delete-stub-types lusterna/lean/Extraction/Types.lean 'anchor_lang' 'solana_program'