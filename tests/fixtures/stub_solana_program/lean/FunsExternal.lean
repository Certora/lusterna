module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_solana_program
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

axiom borsh_2.de.BorshDeserialize.deserializeDefault
  (Self : Type _) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8))

@[trait_default, rust_fun "borsh#2::de::BorshDeserialize::deserialize"]
def borsh_2.de.BorshDeserialize.deserialize.default
  {Self : Type _} (_BorshDeserializeInst : borsh_2.de.BorshDeserialize Self) :
  Slice Std.U8 → Result ((core.result.Result Self core.io.error.Error) ×
    (Slice Std.U8)) :=
  borsh_2.de.BorshDeserialize.deserializeDefault Self

@[trait_default, rust_const
  "borsh#2::de::BorshDeserialize::ENCODES_TO_ZERO_BYTES"]
axiom borsh_2.de.BorshDeserialize.ENCODES_TO_ZERO_BYTES.default {Self : Type _}
  (BorshDeserializeInst : borsh_2.de.BorshDeserialize Self) : Result Bool

@[rust_fun
  "solana_program::pubkey::{borsh#2::ser::BorshSerialize<solana_program::pubkey::Pubkey>}::serialize"]
axiom solana_program.pubkey.Pubkey.Insts.Borsh_2SerBorshSerialize.serialize
  {__W : Type _} (coreiowriteWriteInst : core.io.write.Write __W) :
  solana_program.pubkey.Pubkey → __W → Result ((core.result.Result Unit
    core.io.error.Error) × __W)

@[rust_fun
  "solana_program::pubkey::{borsh#2::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::deserialize_reader"]
axiom
  solana_program.pubkey.Pubkey.Insts.Borsh_2DeBorshDeserialize.deserialize_reader
  {__R : Type _} (allocioreadReadInst : alloc.io.read.Read __R) :
  __R → Result ((core.result.Result solana_program.pubkey.Pubkey
    core.io.error.Error) × __R)

@[rust_const
  "solana_program::pubkey::{borsh#2::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::ENCODES_TO_ZERO_BYTES"]
axiom
  solana_program.pubkey.Pubkey.Insts.Borsh_2DeBorshDeserialize.ENCODES_TO_ZERO_BYTES
  : Result Bool

@[rust_fun
  "solana_program::pubkey::{borsh::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::deserialize_reader"]
axiom solana_program.pubkey.Pubkey.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result solana_program.pubkey.Pubkey
    core.io.error.Error) × R)

@[rust_fun
  "solana_program::pubkey::{borsh::ser::BorshSerialize<solana_program::pubkey::Pubkey>}::serialize"]
axiom solana_program.pubkey.Pubkey.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  solana_program.pubkey.Pubkey → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)

@[rust_fun
  "solana_program::pubkey::{borsh#1::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::deserialize"]
axiom solana_program.pubkey.Pubkey.Insts.Borsh_1DeBorshDeserialize.deserialize
  :
  Slice Std.U8 → Result ((core.result.Result solana_program.pubkey.Pubkey
    core.io.error.Error) × (Slice Std.U8))

@[rust_fun
  "solana_program::pubkey::{borsh#1::ser::BorshSerialize<solana_program::pubkey::Pubkey>}::serialize"]
axiom solana_program.pubkey.Pubkey.Insts.Borsh_1SerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  solana_program.pubkey.Pubkey → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)
