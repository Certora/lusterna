module
public import Aeneas

/-!
# `solana_hash::{Hash, ParseHashError}`

The items of the `solana-hash` stub of `lusterna-stubs`, with the names
Aeneas gives them, except `Hash::new_unique`: two calls of it return
different hashes, which a Lean function cannot do. A `Hash` is its 32 bytes.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_hash

/-- `solana_hash::HASH_BYTES`. -/
@[simp, step_simps]
def HASH_BYTES : Result Usize := .ok 32#usize

/-- `solana_hash::MAX_BASE58_LEN`. -/
@[simp, step_simps]
def MAX_BASE58_LEN : Result Usize := .ok 44#usize

/-- `solana_hash::Hash`. -/
structure Hash where
  /-- The bytes of the hash. -/
  bytes : Array U8 32#usize

/-- `solana_hash::ParseHashError`. -/
@[discriminant isize]
inductive ParseHashError where
| WrongSize : ParseHashError
| Invalid : ParseHashError

namespace ParseHashError

/-- `<ParseHashError as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : ParseHashError) : Result ParseHashError :=
  .ok self

/-- `<ParseHashError as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqParseHashError.eq (a b : ParseHashError) : Result Bool :=
  match a, b with
  | .WrongSize, .WrongSize => .ok true
  | .Invalid, .Invalid => .ok true
  | _, _ => .ok false

end ParseHashError

namespace Hash

/-- `<Hash as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Hash) : Result Hash :=
  .ok self

/-- `<Hash as PartialEq>::eq`. -/
def Insts.CoreCmpPartialEqHash.eq (a b : Hash) : Result Bool :=
  .ok (decide (a.bytes = b.bytes))

/-- `<Hash as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Hash :=
  .ok ⟨Array.repeat 32#usize 0#u8⟩

/-- `Hash::new`. It panics if the slice does not have 32 bytes, as the Rust
function does. -/
def new (hash_slice : Slice U8) : Result Hash :=
  if h : hash_slice.val.length = 32 then .ok ⟨Array.from hash_slice.val (by simp [h])⟩
  else .fail .panic

/-- `Hash::new_from_array`. -/
@[simp, step_simps]
def new_from_array (hash_array : Array U8 32#usize) : Result Hash :=
  .ok ⟨hash_array⟩

/-- `<Hash as From<[u8; 32]>>::from`. -/
@[simp, step_simps]
def Insts.CoreConvertFromArrayU832.from (bytes : Array U8 32#usize) : Result Hash :=
  .ok ⟨bytes⟩

/-- `Hash::to_bytes`. -/
@[simp, step_simps]
def to_bytes (self : Hash) : Result (Array U8 32#usize) :=
  .ok self.bytes

/-- `Hash::as_bytes`. -/
@[simp, step_simps]
def as_bytes (self : Hash) : Result (Array U8 32#usize) :=
  .ok self.bytes

/-- `<Hash as AsRef<[u8]>>::as_ref`. -/
@[simp, step_simps]
def Insts.CoreConvertAsRefSliceU8.as_ref (self : Hash) : Result (Slice U8) :=
  .ok self.bytes.to_slice

/-- The result of `<Hash as FromStr>::from_str`. The value is hidden, so a
proof cannot know the hash of a string, except that calls with the same string
return the same result. -/
opaque Insts.CoreStrTraitsFromStrParseHashError.from_str.result : Str →
    core.result.Result Hash ParseHashError :=
  fun _ => .Err .Invalid

/-- `<Hash as FromStr>::from_str`. -/
@[simp, step_simps]
def Insts.CoreStrTraitsFromStrParseHashError.from_str (s : Str) :
    Result (core.result.Result Hash ParseHashError) :=
  .ok (Insts.CoreStrTraitsFromStrParseHashError.from_str.result s)

@[step] theorem Insts.CoreCmpPartialEqHash.eq_spec (a b : Hash) :
    Insts.CoreCmpPartialEqHash.eq a b ⦃ r => r = true ↔ a = b ⦄ := by
  cases a; cases b
  simp [Insts.CoreCmpPartialEqHash.eq]

@[step] theorem new_spec (hash_slice : Slice U8) (h : hash_slice.val.length = 32) :
    new hash_slice ⦃ r => r.bytes.val = hash_slice.val ⦄ := by
  simp [new, h]

end Hash

end solana_hash
