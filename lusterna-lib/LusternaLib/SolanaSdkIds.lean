module
public import LusternaLib.SolanaProgram.SystemProgram
public import LusternaLib.SolanaPubkey
public import Solanalib.Runtime.Ids

/-!
# `solana_sdk_ids`

`ID`, `id` and `check_id` of every module of the `solana-sdk-ids` stub of
`lusterna-stubs`, with the names Aeneas gives them. The key of a module is
its address in `Solanalib.Runtime.Ids`. The items of
`solana_sdk_ids::system_program` are those of `solana_program::system_program`
in `LusternaLib.SolanaProgram.SystemProgram` under the name of
`solana_sdk_ids`.
-/

@[expose] public section

open Aeneas Aeneas.Std
open Solanalib.Runtime

namespace solana_sdk_ids.system_program

/- `solana_sdk_ids::system_program::{ID, id, check_id}`. -/
export solana_program.system_program (ID id check_id)

end solana_sdk_ids.system_program

/-- `solana_sdk_ids::address_lookup_table::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.address_lookup_table.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.addressLookupTable⟩

/-- `solana_sdk_ids::address_lookup_table::id`. -/
@[simp, step_simps]
def solana_sdk_ids.address_lookup_table.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.addressLookupTable⟩

/-- `solana_sdk_ids::address_lookup_table::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.address_lookup_table.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.addressLookupTable))

/-- `solana_sdk_ids::bpf_loader::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoader⟩

/-- `solana_sdk_ids::bpf_loader::id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoader⟩

/-- `solana_sdk_ids::bpf_loader::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.bpfLoader))

/-- `solana_sdk_ids::bpf_loader_deprecated::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_deprecated.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoaderDeprecated⟩

/-- `solana_sdk_ids::bpf_loader_deprecated::id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_deprecated.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoaderDeprecated⟩

/-- `solana_sdk_ids::bpf_loader_deprecated::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_deprecated.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.bpfLoaderDeprecated))

/-- `solana_sdk_ids::bpf_loader_upgradeable::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_upgradeable.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoaderUpgradeable⟩

/-- `solana_sdk_ids::bpf_loader_upgradeable::id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_upgradeable.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.bpfLoaderUpgradeable⟩

/-- `solana_sdk_ids::bpf_loader_upgradeable::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.bpf_loader_upgradeable.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.bpfLoaderUpgradeable))

/-- `solana_sdk_ids::compute_budget::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.compute_budget.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.computeBudget⟩

/-- `solana_sdk_ids::compute_budget::id`. -/
@[simp, step_simps]
def solana_sdk_ids.compute_budget.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.computeBudget⟩

/-- `solana_sdk_ids::compute_budget::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.compute_budget.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.computeBudget))

/-- `solana_sdk_ids::config::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.config.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.config⟩

/-- `solana_sdk_ids::config::id`. -/
@[simp, step_simps]
def solana_sdk_ids.config.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.config⟩

/-- `solana_sdk_ids::config::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.config.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.config))

/-- `solana_sdk_ids::ed25519_program::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.ed25519_program.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.ed25519Program⟩

/-- `solana_sdk_ids::ed25519_program::id`. -/
@[simp, step_simps]
def solana_sdk_ids.ed25519_program.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.ed25519Program⟩

/-- `solana_sdk_ids::ed25519_program::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.ed25519_program.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.ed25519Program))

/-- `solana_sdk_ids::feature::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.feature.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.feature⟩

/-- `solana_sdk_ids::feature::id`. -/
@[simp, step_simps]
def solana_sdk_ids.feature.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.feature⟩

/-- `solana_sdk_ids::feature::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.feature.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.feature))

/-- `solana_sdk_ids::incinerator::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.incinerator.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.incinerator⟩

/-- `solana_sdk_ids::incinerator::id`. -/
@[simp, step_simps]
def solana_sdk_ids.incinerator.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.incinerator⟩

/-- `solana_sdk_ids::incinerator::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.incinerator.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.incinerator))

/-- `solana_sdk_ids::loader_v4::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.loader_v4.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.loaderV4⟩

/-- `solana_sdk_ids::loader_v4::id`. -/
@[simp, step_simps]
def solana_sdk_ids.loader_v4.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.loaderV4⟩

/-- `solana_sdk_ids::loader_v4::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.loader_v4.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.loaderV4))

/-- `solana_sdk_ids::native_loader::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.native_loader.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.nativeLoader⟩

/-- `solana_sdk_ids::native_loader::id`. -/
@[simp, step_simps]
def solana_sdk_ids.native_loader.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.nativeLoader⟩

/-- `solana_sdk_ids::native_loader::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.native_loader.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.nativeLoader))

/-- `solana_sdk_ids::secp256k1_program::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256k1_program.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.secp256k1Program⟩

/-- `solana_sdk_ids::secp256k1_program::id`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256k1_program.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.secp256k1Program⟩

/-- `solana_sdk_ids::secp256k1_program::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256k1_program.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.secp256k1Program))

/-- `solana_sdk_ids::secp256r1_program::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256r1_program.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.secp256r1Program⟩

/-- `solana_sdk_ids::secp256r1_program::id`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256r1_program.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.secp256r1Program⟩

/-- `solana_sdk_ids::secp256r1_program::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.secp256r1_program.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.secp256r1Program))

/-- `solana_sdk_ids::stake::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.stakeProgram⟩

/-- `solana_sdk_ids::stake::id`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.stakeProgram⟩

/-- `solana_sdk_ids::stake::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.stakeProgram))

/-- `solana_sdk_ids::stake::config::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.config.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.stakeConfig⟩

/-- `solana_sdk_ids::stake::config::id`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.config.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.stakeConfig⟩

/-- `solana_sdk_ids::stake::config::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.stake.config.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.stakeConfig))

/-- `solana_sdk_ids::vote::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.vote.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.voteProgram⟩

/-- `solana_sdk_ids::vote::id`. -/
@[simp, step_simps]
def solana_sdk_ids.vote.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.voteProgram⟩

/-- `solana_sdk_ids::vote::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.vote.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.voteProgram))

/-- `solana_sdk_ids::sysvar::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarOwner⟩

/-- `solana_sdk_ids::sysvar::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarOwner⟩

/-- `solana_sdk_ids::sysvar::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarOwner))

/-- `solana_sdk_ids::sysvar::clock::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.clock.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarClock⟩

/-- `solana_sdk_ids::sysvar::clock::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.clock.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarClock⟩

/-- `solana_sdk_ids::sysvar::clock::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.clock.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarClock))

/-- `solana_sdk_ids::sysvar::epoch_rewards::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_rewards.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarEpochRewards⟩

/-- `solana_sdk_ids::sysvar::epoch_rewards::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_rewards.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarEpochRewards⟩

/-- `solana_sdk_ids::sysvar::epoch_rewards::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_rewards.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarEpochRewards))

/-- `solana_sdk_ids::sysvar::epoch_schedule::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_schedule.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarEpochSchedule⟩

/-- `solana_sdk_ids::sysvar::epoch_schedule::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_schedule.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarEpochSchedule⟩

/-- `solana_sdk_ids::sysvar::epoch_schedule::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.epoch_schedule.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarEpochSchedule))

/-- `solana_sdk_ids::sysvar::fees::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.fees.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarFees⟩

/-- `solana_sdk_ids::sysvar::fees::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.fees.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarFees⟩

/-- `solana_sdk_ids::sysvar::fees::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.fees.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarFees))

/-- `solana_sdk_ids::sysvar::instructions::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.instructions.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarInstructions⟩

/-- `solana_sdk_ids::sysvar::instructions::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.instructions.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarInstructions⟩

/-- `solana_sdk_ids::sysvar::instructions::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.instructions.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarInstructions))

/-- `solana_sdk_ids::sysvar::last_restart_slot::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.last_restart_slot.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarLastRestartSlot⟩

/-- `solana_sdk_ids::sysvar::last_restart_slot::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.last_restart_slot.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarLastRestartSlot⟩

/-- `solana_sdk_ids::sysvar::last_restart_slot::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.last_restart_slot.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarLastRestartSlot))

/-- `solana_sdk_ids::sysvar::recent_blockhashes::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.recent_blockhashes.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRecentBlockhashes⟩

/-- `solana_sdk_ids::sysvar::recent_blockhashes::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.recent_blockhashes.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRecentBlockhashes⟩

/-- `solana_sdk_ids::sysvar::recent_blockhashes::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.recent_blockhashes.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarRecentBlockhashes))

/-- `solana_sdk_ids::sysvar::rent::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rent.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRent⟩

/-- `solana_sdk_ids::sysvar::rent::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rent.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRent⟩

/-- `solana_sdk_ids::sysvar::rent::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rent.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarRent))

/-- `solana_sdk_ids::sysvar::rewards::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rewards.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRewards⟩

/-- `solana_sdk_ids::sysvar::rewards::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rewards.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarRewards⟩

/-- `solana_sdk_ids::sysvar::rewards::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.rewards.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarRewards))

/-- `solana_sdk_ids::sysvar::slot_hashes::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_hashes.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarSlotHashes⟩

/-- `solana_sdk_ids::sysvar::slot_hashes::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_hashes.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarSlotHashes⟩

/-- `solana_sdk_ids::sysvar::slot_hashes::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_hashes.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarSlotHashes))

/-- `solana_sdk_ids::sysvar::slot_history::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_history.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarSlotHistory⟩

/-- `solana_sdk_ids::sysvar::slot_history::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_history.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarSlotHistory⟩

/-- `solana_sdk_ids::sysvar::slot_history::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.slot_history.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarSlotHistory))

/-- `solana_sdk_ids::sysvar::stake_history::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.stake_history.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarStakeHistory⟩

/-- `solana_sdk_ids::sysvar::stake_history::id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.stake_history.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.sysvarStakeHistory⟩

/-- `solana_sdk_ids::sysvar::stake_history::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.sysvar.stake_history.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.sysvarStakeHistory))

/-- `solana_sdk_ids::zk_token_proof_program::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_token_proof_program.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.zkTokenProofProgram⟩

/-- `solana_sdk_ids::zk_token_proof_program::id`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_token_proof_program.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.zkTokenProofProgram⟩

/-- `solana_sdk_ids::zk_token_proof_program::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_token_proof_program.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.zkTokenProofProgram))

/-- `solana_sdk_ids::zk_elgamal_proof_program::ID`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_elgamal_proof_program.ID : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.zkElGamalProofProgram⟩

/-- `solana_sdk_ids::zk_elgamal_proof_program::id`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_elgamal_proof_program.id : Result solana_pubkey.Pubkey :=
  .ok ⟨Ids.zkElGamalProofProgram⟩

/-- `solana_sdk_ids::zk_elgamal_proof_program::check_id`. -/
@[simp, step_simps]
def solana_sdk_ids.zk_elgamal_proof_program.check_id (p : solana_pubkey.Pubkey) : Result Bool :=
  .ok (decide (p.key = Ids.zkElGamalProofProgram))
