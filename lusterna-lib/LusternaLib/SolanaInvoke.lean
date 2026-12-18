module
public import LusternaLib.SolanaCpi

/-!
# `solana_invoke`

The functions of the `solana-invoke` stub of `lusterna-stubs`, with the names
Aeneas gives them. Each one is the function of `solana_cpi` in
`LusternaLib.SolanaCpi` under the name of `solana_invoke`.
-/

@[expose] public section

namespace solana_invoke

/- `solana_invoke::{invoke, invoke_unchecked, invoke_signed, invoke_signed_unchecked}`. -/
export solana_cpi (invoke invoke_unchecked invoke_signed invoke_signed_unchecked)

end solana_invoke
