module
public import Aeneas
public import LusternaLib
public import Extraction.Types
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
open extract

@[rust_fun "core::array::{core::hash::Hash<[@T; @N]>}::hash"]
axiom Array.Insts.CoreHashHash.hash
  {T : Type _} {H : Type _} {N : Std.Usize} (hashHashInst : core.hash.Hash T)
  (hashHasherInst : core.hash.Hasher H) :
  Array T N → H → Result H

@[rust_fun "core::hash::impls::{core::hash::Hash<u64>}::hash"]
axiom U64.Insts.CoreHashHash.hash
  {H : Type _} (HasherInst : core.hash.Hasher H) : Std.U64 → H → Result H

axiom uint_stub.U256.Insts.CoreFmtDebug.fmt
  :
  uint_stub.U256 → core.fmt.Formatter → Result ((core.result.Result Unit
    core.fmt.Error) × core.fmt.Formatter)

axiom uint_stub.U256.Insts.CoreFmtDisplay.fmt
  :
  uint_stub.U256 → core.fmt.Formatter → Result ((core.result.Result Unit
    core.fmt.Error) × core.fmt.Formatter)
