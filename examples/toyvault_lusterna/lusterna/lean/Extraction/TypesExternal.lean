-- [toyvault]: external types.
module
public import Aeneas
public import LusternaLib
public import Extraction.Lusterna
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
set_option linter.dupNamespace false
set_option linter.hashCommand false
set_option linter.unusedVariables false
set_option linter.style.whitespace false
set_option linter.style.setOption false
set_option linter.style.longLine false
set_option linter.internalConstructors false

set_option maxHeartbeats 1000000

set_option maxRecDepth 2048

-- `solana_program.pubkey.Pubkey` is defined in `LusternaLib.SolanaProgram.Pubkey`.
