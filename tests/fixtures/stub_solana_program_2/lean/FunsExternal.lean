module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open stub_solana_program_2
noncomputable section

@[rust_fun
  "alloc::borrow::{core::ops::deref::Deref<alloc::borrow::Cow<'0, @B, @Clause0_Owned>, @B>}::deref"]
axiom alloc.borrow.Cow.Insts.CoreOpsDerefDeref.deref
  {B : Type _} {Clause0_Owned : Type _} (ToOwnedInst : alloc.borrow.ToOwned B
  Clause0_Owned) :
  alloc.borrow.Cow B Clause0_Owned → Result B

@[rust_fun
  "alloc::slice::{core::borrow::Borrow<alloc::vec::Vec<@T>, [@T]>}::borrow"]
axiom alloc.vec.Vec.Insts.CoreBorrowBorrowSlice.borrow
  {T : Type _} (A : Type _) : alloc.vec.Vec T → Result (Slice T)

@[rust_fun
  "alloc::slice::{alloc::borrow::ToOwned<[@T], alloc::vec::Vec<@T>>}::to_owned"]
axiom Slice.Insts.AllocBorrowToOwnedVec.to_owned
  {T : Type _} (corecloneCloneInst : core.clone.Clone T) :
  Slice T → Result (alloc.vec.Vec T)

@[rust_fun
  "solana_address_lookup_table_interface::state::{solana_address_lookup_table_interface::state::AddressLookupTable<'a>}::deserialize"]
axiom
  solana_address_lookup_table_interface.state.AddressLookupTable.deserialize
  :
  Slice Std.U8 → Result (core.result.Result
    solana_address_lookup_table_interface.state.AddressLookupTable
    solana_instruction.error.InstructionError)

