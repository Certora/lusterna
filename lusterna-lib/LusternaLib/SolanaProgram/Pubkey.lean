module
public import Aeneas
public import Solanalib.Runtime.Basic
public import Solanalib.Runtime.Prims

/-!
# `solana_program::pubkey::{Pubkey, PubkeyError, ParsePubkeyError}`

`solana_program::pubkey::Pubkey` with the name Aeneas gives it, as a
`Solanalib.Runtime.Pubkey`. `PubkeyError` and `ParsePubkeyError` have the
names and the constructors Aeneas gives them. `find_program_address` and
`create_program_address` are the address search and the address derivation of
`Solanalib.Runtime` over `LusternaLib.SolanaProgram.crypto`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- The SHA-256 hash and the curve check of program addresses. The value is
hidden, so a proof cannot compute an address. -/
opaque LusternaLib.SolanaProgram.crypto : Solanalib.Runtime.CryptoPrimitives :=
  ⟨fun _ => [], fun _ => false⟩

/-- The address search returns a bump of at most `n`. -/
theorem LusternaLib.SolanaProgram.findProgramAddressBytes_go_bump_le
    (P : Solanalib.Runtime.CryptoPrimitives) (seeds : List Solanalib.Runtime.Bytes)
    (programId : Solanalib.Runtime.Bytes) :
    ∀ (n : Nat) (key : Solanalib.Runtime.Bytes) (bump : Nat),
      Solanalib.Runtime.findProgramAddressBytes.go P seeds programId n = some (key, bump) →
      bump ≤ n := by
  intro n
  induction n with
  | zero => simp [Solanalib.Runtime.findProgramAddressBytes.go]
  | succ n ih =>
    intro key bump hgo
    simp only [Solanalib.Runtime.findProgramAddressBytes.go] at hgo
    split at hgo
    · simp only [Option.some.injEq, Prod.mk.injEq] at hgo
      omega
    · have := ih key bump hgo
      omega


/-- `solana_program::pubkey::Pubkey`. -/
structure solana_program.pubkey.Pubkey where
  /-- The key. -/
  key : Solanalib.Runtime.Pubkey
deriving DecidableEq

/-- `solana_program::pubkey::PubkeyError`. -/
@[discriminant isize]
inductive solana_program.pubkey.PubkeyError where
| MaxSeedLengthExceeded : solana_program.pubkey.PubkeyError
| InvalidSeeds : solana_program.pubkey.PubkeyError
| IllegalOwner : solana_program.pubkey.PubkeyError

/-- `solana_program::pubkey::ParsePubkeyError`. -/
@[discriminant isize]
inductive solana_program.pubkey.ParsePubkeyError where
| WrongSize : solana_program.pubkey.ParsePubkeyError
| Invalid : solana_program.pubkey.ParsePubkeyError

/-- The address that `Pubkey::create_program_address` derives from `seeds` and
`program_id`: the address derivation of `Solanalib.Runtime` over
`LusternaLib.SolanaProgram.crypto`. -/
def LusternaLib.SolanaProgram.createProgramAddress (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    Except Solanalib.Runtime.PdaError solana_program.pubkey.Pubkey :=
  (Solanalib.Runtime.createProgramAddressBytes LusternaLib.SolanaProgram.crypto
      (seeds.val.map fun s => s.val.map fun b => UInt8.ofNat b.val) program_id.key.bytes).map
    fun key => ⟨Solanalib.Runtime.Pubkey.ofBytes key⟩


namespace solana_program.pubkey.Pubkey

/-- `<Pubkey as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone
    (self : solana_program.pubkey.Pubkey) : Result solana_program.pubkey.Pubkey :=
  .ok self

/-- `<Pubkey as PartialEq>::eq`. -/
def Insts.CoreCmpPartialEqPubkey.eq
    (a b : solana_program.pubkey.Pubkey) : Result Bool :=
  .ok (decide (a.key = b.key))

/-- `<Pubkey as Default>::default`. -/
def Insts.CoreDefaultDefault.default :
    Result solana_program.pubkey.Pubkey :=
  .ok ⟨Solanalib.Runtime.Pubkey.zero⟩

/-- `Pubkey::new_from_array`. -/
def new_from_array (bytes : Array U8 32#usize) :
    Result solana_program.pubkey.Pubkey :=
  .ok ⟨⟨bytes.val.map (fun u8 => UInt8.ofNat u8.val), by simp⟩⟩

/-- `Pubkey::to_bytes`. -/
def to_bytes (p : solana_program.pubkey.Pubkey) : Result (Array U8 32#usize) :=
  .ok (.from (p.key.bytes.map (fun b => ⟨b.toBitVec⟩)) (by simp [p.key.length_eq]))

/-- `<Pubkey as AsRef<[u8]>>::as_ref`. -/
def Insts.CoreConvertAsRefSliceU8.as_ref (p : solana_program.pubkey.Pubkey) :
    Result (Slice U8) :=
  .ok (Array.from (p.key.bytes.map (fun b => ⟨b.toBitVec⟩)) (by simp [p.key.length_eq]) :
    Array U8 32#usize).to_slice

/-- `Pubkey::find_program_address`. It panics if no bump from 255 down to 1
gives an address off the curve, as the Rust function does. -/
def find_program_address (seeds : Slice (Slice U8)) (program_id : solana_program.pubkey.Pubkey) :
    Result (solana_program.pubkey.Pubkey × U8) :=
  match Solanalib.Runtime.findProgramAddressBytes LusternaLib.SolanaProgram.crypto
      (seeds.val.map fun s => s.val.map fun b => UInt8.ofNat b.val) program_id.key.bytes with
  | some (key, bump) => .ok (⟨Solanalib.Runtime.Pubkey.ofBytes key⟩, ⟨BitVec.ofNat 8 bump⟩)
  | none => .fail .panic

/-- `Pubkey::try_find_program_address`. -/
@[simp, step_simps]
def try_find_program_address (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    Result (Option (solana_program.pubkey.Pubkey × U8)) :=
  .ok ((Solanalib.Runtime.findProgramAddressBytes LusternaLib.SolanaProgram.crypto
      (seeds.val.map fun s => s.val.map fun b => UInt8.ofNat b.val) program_id.key.bytes).map
    fun (key, bump) => (⟨Solanalib.Runtime.Pubkey.ofBytes key⟩, ⟨BitVec.ofNat 8 bump⟩))

/-- `<Pubkey as From<[u8; 32]>>::from`. -/
@[simp, step_simps]
def Insts.CoreConvertFromArrayU832.from (bytes : Array U8 32#usize) :
    Result solana_program.pubkey.Pubkey :=
  new_from_array bytes

/-- The result of `<Pubkey as FromStr>::from_str`. The value is hidden, so a
proof cannot know the key of a string, except that calls with the same string
return the same result. -/
opaque Insts.CoreStrTraitsFromStrParsePubkeyError.from_str.result : Str →
    core.result.Result solana_program.pubkey.Pubkey solana_program.pubkey.ParsePubkeyError :=
  fun _ => .Err .Invalid

/-- `<Pubkey as FromStr>::from_str`. -/
@[simp, step_simps]
def Insts.CoreStrTraitsFromStrParsePubkeyError.from_str (s : Str) :
    Result (core.result.Result solana_program.pubkey.Pubkey
      solana_program.pubkey.ParsePubkeyError) :=
  .ok (Insts.CoreStrTraitsFromStrParsePubkeyError.from_str.result s)

@[step] theorem Insts.CoreCmpPartialEqPubkey.eq_spec
    (a b : solana_program.pubkey.Pubkey) :
    Insts.CoreCmpPartialEqPubkey.eq a b
    ⦃ r => r = true ↔ a = b ⦄ := by
  cases a; cases b
  simp [Insts.CoreCmpPartialEqPubkey.eq]

@[step] theorem Insts.CoreDefaultDefault.default_spec :
    Insts.CoreDefaultDefault.default
    ⦃ p => p.to_bytes = .ok (Array.repeat 32#usize 0#u8) ⦄ := by
  simp only [Insts.CoreDefaultDefault.default, to_bytes, WP.spec_ok, Result.ok.injEq]
  ext : 1
  simp [Solanalib.Runtime.Pubkey.zero]
  rfl

@[step] theorem new_from_array_spec (bytes : Array U8 32#usize) :
    new_from_array bytes
    ⦃ p => p.to_bytes = .ok bytes ⦄ := by
  simp only [new_from_array, to_bytes, WP.spec_ok, Result.ok.injEq]
  ext : 1
  simp only [Array.from_val, List.map_map]
  conv => rhs; rw [← List.map_id bytes.val]
  apply List.map_congr_left
  intro u8 _
  simp only [Function.comp_apply, id]
  cases u8 with | mk bv =>
  congr 1
  apply BitVec.eq_of_toNat_eq
  simp [UScalar.val]

@[step] theorem Insts.CoreConvertAsRefSliceU8.as_ref_spec (p : solana_program.pubkey.Pubkey) :
    Insts.CoreConvertAsRefSliceU8.as_ref p
    ⦃ s => s.val.map (fun b => UInt8.ofNat b.val) = p.key.bytes ⦄ := by
  simp only [Insts.CoreConvertAsRefSliceU8.as_ref, WP.spec_ok, Array.to_slice,
    Array.from_val, Slice.from_val, List.map_map]
  conv => rhs; rw [← List.map_id p.key.bytes]
  apply List.map_congr_left
  intro b _
  show UInt8.ofNat b.toBitVec.toNat = b
  simp

@[step] theorem find_program_address_spec (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey)
    (h : (Solanalib.Runtime.findProgramAddressBytes LusternaLib.SolanaProgram.crypto
      (seeds.val.map fun s => s.val.map fun b => UInt8.ofNat b.val)
      program_id.key.bytes).isSome) :
    find_program_address seeds program_id
    ⦃ r => ∃ key, Solanalib.Runtime.findProgramAddressBytes LusternaLib.SolanaProgram.crypto
        (seeds.val.map fun s => s.val.map fun b => UInt8.ofNat b.val) program_id.key.bytes =
          some (key, r.2.val) ∧
        r.1.key = Solanalib.Runtime.Pubkey.ofBytes key ⦄ := by
  obtain ⟨⟨key, bump⟩, hs⟩ := Option.isSome_iff_exists.mp h
  have hle := LusternaLib.SolanaProgram.findProgramAddressBytes_go_bump_le
    LusternaLib.SolanaProgram.crypto _ _ 255 key bump hs
  simp only [find_program_address, hs, WP.spec_ok]
  refine ⟨key, ?_, rfl⟩
  have : bump % 256 = bump := Nat.mod_eq_of_lt (by omega)
  simp [UScalar.val, this]

/-- `Pubkey::create_program_address`. -/
def create_program_address (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    Result (core.result.Result solana_program.pubkey.Pubkey
      solana_program.pubkey.PubkeyError) :=
  match LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
  | .ok key => .ok (.Ok key)
  | .error .maxSeedLengthExceeded => .ok (.Err .MaxSeedLengthExceeded)
  | .error .invalidSeeds => .ok (.Err .InvalidSeeds)

@[step] theorem create_program_address_spec (seeds : Slice (Slice U8))
    (program_id : solana_program.pubkey.Pubkey) :
    create_program_address seeds program_id
    ⦃ r => match LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
      | .ok key => r = .Ok key
      | .error .maxSeedLengthExceeded => r = .Err .MaxSeedLengthExceeded
      | .error .invalidSeeds => r = .Err .InvalidSeeds ⦄ := by
  cases h : LusternaLib.SolanaProgram.createProgramAddress seeds program_id with
  | ok key => simp [create_program_address, h]
  | error e => cases e <;> simp [create_program_address, h]

end solana_program.pubkey.Pubkey
