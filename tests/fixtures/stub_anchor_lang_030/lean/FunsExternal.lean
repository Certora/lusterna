module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_anchor_lang_030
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

@[rust_fun
  "anchor_lang::error::{core::convert::From<anchor_lang::error::Error, core::io::error::Error>}::from"]
axiom anchor_lang.error.Error.Insts.CoreConvertFromError.from
  : core.io.error.Error → Result anchor_lang.error.Error

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u8>}::deserialize_reader"]
axiom U8.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U8 core.io.error.Error) × R)

@[rust_fun "borsh::de::{borsh::de::BorshDeserialize<u64>}::deserialize_reader"]
axiom U64.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Std.U64 core.io.error.Error) × R)

@[rust_fun
  "borsh::de::{borsh::de::BorshDeserialize<bool>}::deserialize_reader"]
axiom Bool.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result Bool core.io.error.Error) × R)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u32>}::serialize"]
axiom U32.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U32 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<u64>}::serialize"]
axiom U64.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Std.U64 → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun "borsh::ser::{borsh::ser::BorshSerialize<bool>}::serialize"]
axiom Bool.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  Bool → W → Result ((core.result.Result Unit core.io.error.Error) × W)

@[rust_fun
  "solana_program::pubkey::{borsh::de::BorshDeserialize<solana_program::pubkey::Pubkey>}::deserialize_reader"]
axiom
  solana_program.pubkey.Pubkey.Insts.BorshDeBorshDeserialize.deserialize_reader
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Result ((core.result.Result solana_program.pubkey.Pubkey
    core.io.error.Error) × R)

@[rust_fun
  "solana_program::pubkey::{borsh::ser::BorshSerialize<solana_program::pubkey::Pubkey>}::serialize"]
axiom solana_program.pubkey.Pubkey.Insts.BorshSerBorshSerialize.serialize
  {W : Type _} (coreiowriteWriteInst : core.io.write.Write W) :
  solana_program.pubkey.Pubkey → W → Result ((core.result.Result Unit
    core.io.error.Error) × W)

axiom Kind.Insts.BorshDeEnumExt.deserialize_variant
  {R : Type _} (allocioreadReadInst : alloc.io.read.Read R) :
  R → Std.U8 → Result ((core.result.Result Kind core.io.error.Error) × R)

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
