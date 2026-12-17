//! Fixture of `tests/stubbing.rs` for the `solana-sdk-ids` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-sdk-ids`,
//! so the Lean code builds only if `LusternaLib` defines every
//! `solana_sdk_ids` item that this crate uses, with the type that Aeneas
//! expects.
//!
//! Note: This needs to be kept in sync with the solana_sdk_ids stub and the
//! corresponding Lean models in LusternaLib.

/// Defines a module that uses `ID`, `id` and `check_id` of one module of
/// `solana_sdk_ids`.
macro_rules! use_ids {
    ($name:ident, $($path:ident)::+) => {
        #[allow(deprecated)]
        pub mod $name {
            use solana_pubkey::Pubkey;

            pub fn key() -> Pubkey {
                $($path)::+::ID
            }

            pub fn id() -> Pubkey {
                $($path)::+::id()
            }

            pub fn is_id(key: &Pubkey) -> bool {
                $($path)::+::check_id(key)
            }
        }
    };
}

use_ids!(address_lookup_table, solana_sdk_ids::address_lookup_table);
use_ids!(bpf_loader, solana_sdk_ids::bpf_loader);
use_ids!(bpf_loader_deprecated, solana_sdk_ids::bpf_loader_deprecated);
use_ids!(bpf_loader_upgradeable, solana_sdk_ids::bpf_loader_upgradeable);
use_ids!(compute_budget, solana_sdk_ids::compute_budget);
use_ids!(config, solana_sdk_ids::config);
use_ids!(ed25519_program, solana_sdk_ids::ed25519_program);
use_ids!(feature, solana_sdk_ids::feature);
use_ids!(incinerator, solana_sdk_ids::incinerator);
use_ids!(loader_v4, solana_sdk_ids::loader_v4);
use_ids!(native_loader, solana_sdk_ids::native_loader);
use_ids!(secp256k1_program, solana_sdk_ids::secp256k1_program);
use_ids!(secp256r1_program, solana_sdk_ids::secp256r1_program);
use_ids!(stake, solana_sdk_ids::stake);
use_ids!(stake_config, solana_sdk_ids::stake::config);
use_ids!(system_program, solana_sdk_ids::system_program);
use_ids!(vote, solana_sdk_ids::vote);
use_ids!(sysvar, solana_sdk_ids::sysvar);
use_ids!(sysvar_clock, solana_sdk_ids::sysvar::clock);
use_ids!(sysvar_epoch_rewards, solana_sdk_ids::sysvar::epoch_rewards);
use_ids!(sysvar_epoch_schedule, solana_sdk_ids::sysvar::epoch_schedule);
use_ids!(sysvar_fees, solana_sdk_ids::sysvar::fees);
use_ids!(sysvar_instructions, solana_sdk_ids::sysvar::instructions);
use_ids!(sysvar_last_restart_slot, solana_sdk_ids::sysvar::last_restart_slot);
use_ids!(sysvar_recent_blockhashes, solana_sdk_ids::sysvar::recent_blockhashes);
use_ids!(sysvar_rent, solana_sdk_ids::sysvar::rent);
use_ids!(sysvar_rewards, solana_sdk_ids::sysvar::rewards);
use_ids!(sysvar_slot_hashes, solana_sdk_ids::sysvar::slot_hashes);
use_ids!(sysvar_slot_history, solana_sdk_ids::sysvar::slot_history);
use_ids!(sysvar_stake_history, solana_sdk_ids::sysvar::stake_history);
use_ids!(zk_token_proof_program, solana_sdk_ids::zk_token_proof_program);
use_ids!(zk_elgamal_proof_program, solana_sdk_ids::zk_elgamal_proof_program);
