module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_anchor_lang
noncomputable section

@[rust_fun
  "alloc::io::impls::{core::io::write::Write<alloc::vec::Vec<u8>>}::flush"]
axiom alloc.vec.VecU8.Insts.CoreIoWriteWrite.flush
  (A : Type _) :
  alloc.vec.Vec Std.U8 → Result ((core.result.Result Unit
    core.io.error.Error) × (alloc.vec.Vec Std.U8))

@[rust_fun
  "alloc::io::impls::{core::io::write::Write<alloc::vec::Vec<u8>>}::write_all"]
axiom alloc.vec.VecU8.Insts.CoreIoWriteWrite.write_all
  (A : Type _) :
  alloc.vec.Vec Std.U8 → Slice Std.U8 → Result ((core.result.Result Unit
    core.io.error.Error) × (alloc.vec.Vec Std.U8))

@[rust_fun
  "alloc::io::impls::{core::io::write::Write<alloc::vec::Vec<u8>>}::write"]
axiom alloc.vec.VecU8.Insts.CoreIoWriteWrite.write
  (A : Type _) :
  alloc.vec.Vec Std.U8 → Slice Std.U8 → Result ((core.result.Result
    Std.Usize core.io.error.Error) × (alloc.vec.Vec Std.U8))

@[rust_fun
  "anchor_lang::error::{core::convert::From<anchor_lang::error::Error, core::io::error::Error>}::from"]
axiom anchor_lang.error.Error.Insts.CoreConvertFromError.from
  : core.io.error.Error → Result anchor_lang.error.Error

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

axiom borsh.de.BorshDeserialize.try_from_sliceDefault
  (Self : Type _) :
  Slice Std.U8 → Result (core.result.Result Self core.io.error.Error)

@[trait_default, rust_fun "borsh::de::BorshDeserialize::try_from_slice"]
def borsh.de.BorshDeserialize.try_from_slice.default
  {Self : Type _} (_BorshDeserializeInst : borsh.de.BorshDeserialize Self) :
  Slice Std.U8 → Result (core.result.Result Self core.io.error.Error) :=
  borsh.de.BorshDeserialize.try_from_sliceDefault Self

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u16>}::deserialize_reader"]
axiom U16.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U16 core.io.error.Error) × R)

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u64>}::deserialize_reader"]
axiom U64.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U64 core.io.error.Error) × R)

axiom borsh.ser.BorshSerialize.try_to_vecDefault
  (Self : Type _) :
  Self → Result (core.result.Result (alloc.vec.Vec Std.U8)
    core.io.error.Error)

@[trait_default, rust_fun "borsh::ser::BorshSerialize::try_to_vec"]
def borsh.ser.BorshSerialize.try_to_vec.default
  {Self : Type _} (_BorshSerializeInst : borsh.ser.BorshSerialize Self) :
  Self → Result (core.result.Result (alloc.vec.Vec Std.U8)
    core.io.error.Error) :=
  borsh.ser.BorshSerialize.try_to_vecDefault Self

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u16>}::serialize"]
axiom U16.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U16 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u64>}::serialize"]
axiom U64.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U64 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun
  "solana_program::pubkey::{borsh::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::deserialize_reader"]
axiom solana_program.pubkey.Pubkey.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result solana_program.pubkey.Pubkey core.io.error.Error)
    × R)

@[rust_fun
  "solana_program::pubkey::{borsh::ser::BorshSerialize<solana_program::pubkey::Pubkey>}::serialize"]
axiom solana_program.pubkey.Pubkey.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  solana_program.pubkey.Pubkey → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)

@[rust_fun "bytemuck::from_bytes"]
axiom bytemuck.from_bytes
  {T : Type _} (anybitpatternAnyBitPatternInst :
  bytemuck.anybitpattern.AnyBitPattern T) :
  Slice Std.U8 → Result T
