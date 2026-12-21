module
public import Aeneas

/-!
# `solana_program_entrypoint`

The constants of the `solana-program-entrypoint` stub of `lusterna-stubs`,
with the names Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace solana_program_entrypoint

/-- `solana_program_entrypoint::HEAP_START_ADDRESS`. -/
@[simp, step_simps]
def HEAP_START_ADDRESS : Result U64 := .ok 0x300000000#u64

/-- `solana_program_entrypoint::HEAP_LENGTH`. -/
@[simp, step_simps]
def HEAP_LENGTH : Result Usize := .ok 32768#usize

end solana_program_entrypoint
