module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_anchor_lang_032
noncomputable section

@[trait_default, rust_fun "core::io::write::Write::write_all"]
axiom core.io.write.Write.write_all.default
  {Self : Type _} (WriteInst : core.io.write.Write Self) :
  Self → Slice Std.U8 → Result ((core.result.Result Unit
    core.io.error.Error) × Self)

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

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u8>}::deserialize_reader"]
axiom U8.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U8 core.io.error.Error) × R)

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u16>}::deserialize_reader"]
axiom U16.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U16 core.io.error.Error) × R)

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u32>}::deserialize_reader"]
axiom U32.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U32 core.io.error.Error) × R)

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u64>}::deserialize_reader"]
axiom U64.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U64 core.io.error.Error) × R)

@[rust_fun
  "borsh::de::{borsh::de::BorshDeserialize<core::option::Option<@T>>}::deserialize_reader"]
axiom core.option.Option.Insts.BorshDeBorshDeserialize.deserialize_reader
  {T : Type _} {R : Type _} (BorshDeserializeInst : borsh.de.BorshDeserialize
  T) (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result (Option T) core.io.error.Error) × R)

@[rust_fun
  "borsh::de::{borsh::de::BorshDeserialize<alloc::vec::Vec<@T>>}::deserialize_reader"]
axiom alloc.vec.Vec.Insts.BorshDeBorshDeserialize.deserialize_reader
  {T : Type _} {R : Type _} (BorshDeserializeInst : borsh.de.BorshDeserialize
  T) (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result (alloc.vec.Vec T) core.io.error.Error) ×
    R)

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

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u8>}::serialize"]
axiom U8.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U8 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u16>}::serialize"]
axiom U16.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U16 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u32>}::serialize"]
axiom U32.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U32 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u64>}::serialize"]
axiom U64.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U64 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun
  "borsh::ser::{borsh::ser::BorshSerialize<core::option::Option<@T>>}::serialize"]
axiom core.option.Option.Insts.BorshSerBorshSerialize.serialize
  {T : Type _} {W : Type _} (BorshSerializeInst : borsh.ser.BorshSerialize T)
  (coreiowriteWriteInst : core.io.write.Write W) :
  Option T → W → Result ((core.result.Result Unit core.io.error.Error) ×
    W)

@[rust_fun
  "borsh::ser::{borsh::ser::BorshSerialize<alloc::vec::Vec<@T>>}::serialize"]
axiom alloc.vec.Vec.Insts.BorshSerBorshSerialize.serialize
  {T : Type _} {W : Type _} (BorshSerializeInst : borsh.ser.BorshSerialize T)
  (coreiowriteWriteInst : core.io.write.Write W) :
  alloc.vec.Vec T → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)

@[rust_fun
  "borsh::de::{borsh::de::BorshDeserialize<bool>}::deserialize_reader"]
axiom Bool.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Bool core.io.error.Error) × R)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<bool>}::serialize"]
axiom Bool.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Bool → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun
  "anchor_lang::error::{core::convert::From<anchor_lang::error::Error, core::io::error::Error>}::from"]
axiom anchor_lang.error.Error.Insts.CoreConvertFromError.from
  : core.io.error.Error → Result anchor_lang.error.Error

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

axiom Shape.Insts.BorshDeEnumExt.deserialize_variant
  {R : Type _} (borshdeBorshDeserializeU64Inst : borsh.de.BorshDeserialize
  Std.U64) (borshdeBorshDeserializeU32Inst : borsh.de.BorshDeserialize Std.U32)
  (allocioreadReadInst : alloc.io.read.Read R) :
  R → Std.U8 → Result ((core.result.Result Shape core.io.error.Error) × R)

@[rust_fun "bytemuck::from_bytes"]
axiom bytemuck.from_bytes
  {T : Type _} (anybitpatternAnyBitPatternInst :
  bytemuck.anybitpattern.AnyBitPattern T) :
  Slice Std.U8 → Result T
