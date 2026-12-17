module
public import LusternaLib.SolanaProgram.Rent

/-!
# `solana_rent::Rent`

`Rent` of the `solana-rent` stub of `lusterna-stubs`, with the names Aeneas
gives it, its `minimum_balance` and its trait impls. Each one is the item of
`solana_program::rent` in `LusternaLib.SolanaProgram.Rent` under the name of
`solana_rent`.
-/

@[expose] public section

namespace solana_rent

/- `solana_rent::Rent`. -/
export solana_program.rent (Rent)

namespace Rent

/- `Rent::minimum_balance` and the `Clone`, `Default` and `PartialEq` impls of
`solana_rent::Rent`. -/
export solana_program.rent.Rent (
  minimum_balance
  Insts.CoreCloneClone.clone
  Insts.CoreDefaultDefault.default
  Insts.CoreCmpPartialEqRent.eq)

end Rent

end solana_rent
