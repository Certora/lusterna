module
public import Aeneas
public import Solanalib.Runtime.Basic

/-!
# `solana_program::pubkey::Pubkey`

`solana_program::pubkey::Pubkey` with the name Aeneas gives it, as a
`Solanalib.Runtime.Pubkey`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP




/-- `solana_program::pubkey::Pubkey`. -/
structure solana_program.pubkey.Pubkey where
  /-- The key. -/
  key : Solanalib.Runtime.Pubkey


namespace solana_program.pubkey.Pubkey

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

end solana_program.pubkey.Pubkey
