module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_solana_pubkey
noncomputable section

@[rust_fun
  "alloc::io::impls::{core::io::write::Write<alloc::vec::Vec<u8>>}::flush"]
axiom alloc.vec.VecU8.Insts.CoreIoWriteWrite.flush
  (A : Type _) :
  alloc.vec.Vec Std.U8 → Result ((core.result.Result Unit
    core.io.error.Error) × (alloc.vec.Vec Std.U8))

@[rust_fun
  "alloc::io::impls::{core::io::write::Write<alloc::vec::Vec<u8>>}::write"]
axiom alloc.vec.VecU8.Insts.CoreIoWriteWrite.write
  (A : Type _) :
  alloc.vec.Vec Std.U8 → Slice Std.U8 → Result ((core.result.Result
    Std.Usize core.io.error.Error) × (alloc.vec.Vec Std.U8))

axiom borsh.de.BorshDeserialize.deserializeDefault
  (Self : Type _) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8))

@[trait_default, rust_fun "borsh::de::BorshDeserialize::deserialize"]
def borsh.de.BorshDeserialize.deserialize.default
  {Self : Type _} (_BorshDeserializeInst : borsh.de.BorshDeserialize Self) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8)) :=
  borsh.de.BorshDeserialize.deserializeDefault Self

axiom borsh_1.de.BorshDeserialize.deserializeDefault
  (Self : Type _) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8))

@[trait_default, rust_fun "borsh#1::de::BorshDeserialize::deserialize"]
def borsh_1.de.BorshDeserialize.deserialize.default
  {Self : Type _} (_BorshDeserializeInst : borsh_1.de.BorshDeserialize Self) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8)) :=
  borsh_1.de.BorshDeserialize.deserializeDefault Self

@[trait_default, rust_const
  "borsh#1::de::BorshDeserialize::ENCODES_TO_ZERO_BYTES"]
axiom borsh_1.de.BorshDeserialize.ENCODES_TO_ZERO_BYTES.default {Self : Type _}
  (BorshDeserializeInst : borsh_1.de.BorshDeserialize Self) : Result Bool

@[rust_fun "bytemuck::bytes_of"]
axiom bytemuck.bytes_of
  {T : Type _} (no_uninitNoUninitInst : bytemuck.no_uninit.NoUninit T) :
  T → Result (Slice Std.U8)

axiom bytemuck.zeroable.Zeroable.zeroedDefault (Self : Type _) : Result Self

@[trait_default, rust_fun "bytemuck::zeroable::Zeroable::zeroed"]
def bytemuck.zeroable.Zeroable.zeroed.default
  {Self : Type _} (_ZeroableInst : bytemuck.zeroable.Zeroable Self) :
  Result Self :=
  bytemuck.zeroable.Zeroable.zeroedDefault Self

@[rust_fun
  "solana_pubkey::{borsh#1::ser::BorshSerialize<solana_pubkey::Pubkey>}::serialize"]
axiom solana_pubkey.Pubkey.Insts.Borsh_1SerBorshSerialize.serialize
  {__W : Type _} (coreiowriteWriteInst : core.io.write.Write __W) :
  solana_pubkey.Pubkey → __W → Result ((core.result.Result Unit
    core.io.error.Error) × __W)

@[rust_fun
  "solana_pubkey::{borsh#1::de::BorshDeserialize<solana_pubkey::Pubkey>}::deserialize_reader"]
axiom solana_pubkey.Pubkey.Insts.Borsh_1DeBorshDeserialize.deserialize_reader
  {__R : Type _} (allocioreadReadInst : alloc.io.read.Read __R) :
  __R → Result ((core.result.Result solana_pubkey.Pubkey core.io.error.Error)
    × __R)

@[rust_const
  "solana_pubkey::{borsh#1::de::BorshDeserialize<solana_pubkey::Pubkey>}::ENCODES_TO_ZERO_BYTES"]
axiom
  solana_pubkey.Pubkey.Insts.Borsh_1DeBorshDeserialize.ENCODES_TO_ZERO_BYTES
  : Result Bool

@[rust_fun
  "solana_pubkey::{borsh::de::BorshDeserialize<solana_pubkey::Pubkey>}::deserialize_reader"]
axiom solana_pubkey.Pubkey.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result solana_pubkey.Pubkey core.io.error.Error)
    × R)

@[rust_fun
  "solana_pubkey::{borsh::ser::BorshSerialize<solana_pubkey::Pubkey>}::serialize"]
axiom solana_pubkey.Pubkey.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  solana_pubkey.Pubkey → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)
