module
public import Aeneas

/-!
# `solana_native_token`

The items of the `solana-native-token` stub of `lusterna-stubs`, with the
names Aeneas gives them, except `lamports_to_sol` and `sol_to_lamports`:
their types have `f64`, for which Aeneas has no Lean type.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace solana_native_token

/-- `solana_native_token::Sol`. -/
@[reducible] def Sol := U64

/-- `solana_native_token::LAMPORTS_PER_SOL`. -/
@[simp, step_simps]
def LAMPORTS_PER_SOL : Result U64 := .ok 1000000000#u64

/-- `solana_native_token::sol_str_to_lamports`. The result is hidden, so a
proof cannot know whether the call returns or panics, or what it returns,
except that calls with the same string return the same result. -/
opaque sol_str_to_lamports : Str → Result (Option U64)

end solana_native_token
