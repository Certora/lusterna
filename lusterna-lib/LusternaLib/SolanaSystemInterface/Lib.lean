module
public import LusternaLib.SolanaProgram.SystemProgram
public import LusternaLib.SolanaPubkey

/-!
# `solana_system_interface`

The constants of `solana_system_interface` and the items of
`solana_system_interface::program`, with the names Aeneas gives them. The
items of `program` are those of `solana_program::system_program` in
`LusternaLib.SolanaProgram.SystemProgram` under the name of
`solana_system_interface`.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace solana_system_interface

/-- `solana_system_interface::MAX_PERMITTED_DATA_LENGTH`. -/
@[simp, step_simps]
def MAX_PERMITTED_DATA_LENGTH : Result U64 := .ok 10485760#u64

/-- `solana_system_interface::MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION`. -/
@[simp, step_simps]
def MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION : Result I64 := .ok 20971520#i64

namespace program

/- `solana_system_interface::program::{ID, id, check_id}`. -/
export solana_program.system_program (ID id check_id)

end program

end solana_system_interface
