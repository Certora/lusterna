module
public import LusternaLib.SolanaProgram.Clock

/-!
# `solana_clock::Clock`

`Clock` of the `solana-clock` stub of `lusterna-stubs`, with the names Aeneas
gives it and its trait impls. Each one is the item of `solana_program::clock`
in `LusternaLib.SolanaProgram.Clock` under the name of `solana_clock`.
-/

@[expose] public section

namespace solana_clock

/- `solana_clock::Clock`. -/
export solana_program.clock (Clock)

namespace Clock

/- The `Clone`, `Default` and `PartialEq` impls of `solana_clock::Clock`. -/
export solana_program.clock.Clock (
  Insts.CoreCloneClone.clone
  Insts.CoreDefaultDefault.default
  Insts.CoreCmpPartialEqClock.eq)

end Clock

end solana_clock
