module
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_pubkey::{Pubkey, PubkeyError, ParsePubkeyError}`

The items of `solana_pubkey` with the names Aeneas gives them. Each one is
the item of `solana_program::pubkey` in `LusternaLib.SolanaProgram.Pubkey`
under the name of `solana_pubkey`, except `Pubkey::from_str_const`, which
`solana_program::pubkey` does not have. The borsh impls of `Pubkey` are not
here: their types have `std::io::Write`, `std::io::Read` and
`std::io::Error`, which Aeneas declares in the extraction of the crate that
uses them.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_pubkey

/- `solana_pubkey::{Pubkey, PubkeyError, ParsePubkeyError}`. -/
export solana_program.pubkey (Pubkey PubkeyError ParsePubkeyError)

namespace PubkeyError

/- The variants of `solana_pubkey::PubkeyError`. -/
export solana_program.pubkey.PubkeyError (MaxSeedLengthExceeded InvalidSeeds IllegalOwner)

end PubkeyError

namespace ParsePubkeyError

/- The variants of `solana_pubkey::ParsePubkeyError`. -/
export solana_program.pubkey.ParsePubkeyError (WrongSize Invalid)

end ParsePubkeyError

namespace Pubkey

/- The functions and trait impls of `solana_pubkey::Pubkey`. -/
export solana_program.pubkey.Pubkey (
  Insts.CoreCloneClone.clone
  Insts.CoreCmpPartialEqPubkey.eq
  Insts.CoreDefaultDefault.default
  Insts.CoreConvertFromArrayU832.from
  Insts.CoreConvertAsRefSliceU8.as_ref
  Insts.CoreStrTraitsFromStrParsePubkeyError.from_str
  new_from_array
  to_bytes
  find_program_address
  try_find_program_address
  create_program_address)

/-- `Pubkey::from_str_const`. The result is hidden, so a proof cannot know
whether the call returns a key or panics, or which key it returns, except
that calls with the same string return the same result. A property about the
key of a string needs a definition that decodes base58 in place of this one. -/
opaque from_str_const : Str → Result solana_program.pubkey.Pubkey

end Pubkey

end solana_pubkey
