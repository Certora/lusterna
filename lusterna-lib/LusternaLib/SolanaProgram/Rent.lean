module
public import Aeneas

/-!
# `solana_program::rent::Rent`

`Rent` of the `solana-program` stub of `lusterna-stubs`, with the name Aeneas
gives it. It holds the result of `minimum_balance` and no field of the Rust
struct.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `solana_program::rent::Rent`. -/
structure solana_program.rent.Rent where
  /-- The result of `minimum_balance` for each data length. -/
  minimumBalance : Std.Usize → Std.U64

namespace solana_program.rent.Rent

/-- `Rent::minimum_balance`. -/
@[simp, step_simps]
def minimum_balance (self : solana_program.rent.Rent) (data_len : Std.Usize) :
    Result Std.U64 :=
  .ok (self.minimumBalance data_len)

/-- `<Rent as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : solana_program.rent.Rent) :
    Result solana_program.rent.Rent :=
  .ok self

/-- The `Rent` that `<Rent as Default>::default` returns. The value is hidden. -/
opaque Insts.CoreDefaultDefault.default.value : solana_program.rent.Rent :=
  ⟨fun _ => 0#u64⟩

/-- `<Rent as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result solana_program.rent.Rent :=
  .ok Insts.CoreDefaultDefault.default.value

open Classical in
/-- `<Rent as PartialEq>::eq`. -/
@[simp, step_simps]
noncomputable def Insts.CoreCmpPartialEqRent.eq (a b : solana_program.rent.Rent) :
    Result Bool :=
  .ok (decide (a = b))

end solana_program.rent.Rent
