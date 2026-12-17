module
public import LusternaLib.SolanaInstruction
public import LusternaLib.SolanaProgram.SystemInstruction

/-!
# `solana_system_interface::instruction`

The functions of `solana_system_interface::instruction`, with the names
Aeneas gives them. Each one is the function of
`solana_program::system_instruction` in
`LusternaLib.SolanaProgram.SystemInstruction` under the name of
`solana_system_interface`.
-/

@[expose] public section

namespace solana_system_interface.instruction

/- `solana_system_interface::instruction::{create_account, assign, transfer, allocate}`. -/
export solana_program.system_instruction (create_account assign transfer allocate)

end solana_system_interface.instruction
