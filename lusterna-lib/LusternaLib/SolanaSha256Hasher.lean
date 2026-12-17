module
public import LusternaLib.SolanaHash
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_sha256_hasher`

The items of the `solana-sha256-hasher` stub of `lusterna-stubs`, with the
names Aeneas gives them. The hash function is the SHA-256 of
`LusternaLib.SolanaProgram.crypto`, which program addresses use too. Its
value is hidden, so a proof cannot compute a hash.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- The SHA-256 hash of `bytes`: the first 32 bytes that
`LusternaLib.SolanaProgram.crypto` returns for them, padded with zeros. -/
def LusternaLib.SolanaSha256Hasher.sha256 (bytes : List U8) : solana_hash.Hash :=
  ⟨Array.from
    ((Solanalib.Runtime.Pubkey.ofBytes
      (LusternaLib.SolanaProgram.crypto.sha256 (bytes.map fun b => UInt8.ofNat b.val))).bytes.map
      (fun b => ⟨b.toBitVec⟩))
    (by simp [Solanalib.Runtime.Pubkey.length_eq])⟩

namespace solana_sha256_hasher

open LusternaLib.SolanaSha256Hasher

/-- `solana_sha256_hasher::Hasher`. -/
structure Hasher where
  /-- The bytes that `hash` and `hashv` added, in order. -/
  data : List U8

namespace Hasher

/-- `<Hasher as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Hasher) : Result Hasher :=
  .ok self

/-- `<Hasher as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Hasher :=
  .ok ⟨[]⟩

/-- `Hasher::hash`. -/
@[simp, step_simps]
def hash (self : Hasher) (val : Slice U8) : Result Hasher :=
  .ok ⟨self.data ++ val.val⟩

/-- `Hasher::hashv`. -/
@[simp, step_simps]
def hashv (self : Hasher) (vals : Slice (Slice U8)) : Result Hasher :=
  .ok ⟨self.data ++ (vals.val.map (·.val)).flatten⟩

/-- `Hasher::result`. -/
@[simp, step_simps]
def result (self : Hasher) : Result solana_hash.Hash :=
  .ok (sha256 self.data)

end Hasher

/-- `solana_sha256_hasher::hashv`: the hash of the slices of `vals` one after
the other. -/
@[simp, step_simps]
def hashv (vals : Slice (Slice U8)) : Result solana_hash.Hash :=
  .ok (sha256 (vals.val.map (·.val)).flatten)

/-- `solana_sha256_hasher::hash`. -/
@[simp, step_simps]
def hash (val : Slice U8) : Result solana_hash.Hash :=
  .ok (sha256 val.val)

/-- `solana_sha256_hasher::extend_and_hash`: the hash of the bytes of `id`
followed by `val`. -/
@[simp, step_simps]
def extend_and_hash (id : solana_hash.Hash) (val : Slice U8) : Result solana_hash.Hash :=
  .ok (sha256 (id.bytes.val ++ val.val))

end solana_sha256_hasher
