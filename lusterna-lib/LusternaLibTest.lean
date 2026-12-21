module
import LusternaLib
import LusternaLib.AnchorLang.V029
meta import Aeneas.Extract.Extract

/-!
# LusternaLibTest

Regression tests for LusternaLib. Each `example` passes iff the file
type-checks.
-/

open Aeneas.Std

/-- `deref_mut` drops the write: the back function returns the old guard. -/
example (r : core.cell.RefMut Nat) :
    core.cell.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut r =
      .ok (r.val, fun _ => r, fun _ => r) := rfl

/-- `MAX + 1` on `U256` panics. -/
example :
    uint.add (LusternaLib.Uint.ofNat 4#usize (2 ^ 256 - 1)) (LusternaLib.Uint.ofNat 4#usize 1) =
      .fail .panic := rfl

/-- `0.overflowing_sub(1)` on `U256` wraps to `MAX` and reports the overflow. -/
example :
    uint.overflowing_sub (LusternaLib.Uint.ofNat 4#usize 0) (LusternaLib.Uint.ofNat 4#usize 1) =
      .ok (LusternaLib.Uint.ofNat 4#usize (2 ^ 256 - 1), true) := rfl

/-- `checked_mul` on `U256` returns `None` on overflow. -/
example :
    uint.checked_mul (LusternaLib.Uint.ofNat 4#usize (2 ^ 128)) (LusternaLib.Uint.ofNat 4#usize (2 ^ 128)) =
      .ok none := rfl

/-- Division by zero on `U256` panics. -/
example :
    uint.div (LusternaLib.Uint.ofNat 4#usize 1) (LusternaLib.Uint.ofNat 4#usize 0) = .fail .panic := by
  have h : LusternaLib.Uint.val (LusternaLib.Uint.ofNat 4#usize 0) = 0 := by decide +kernel
  simp [uint.div, LusternaLib.Uint.divMod, h]

/-- `as_u64` on `U256` panics on `2^64`. -/
example : uint.as_u64 (LusternaLib.Uint.ofNat 4#usize (2 ^ 64)) = .fail .panic := rfl

/-- `ofNat` keeps every value below `2^256`. -/
example : LusternaLib.Uint.val (LusternaLib.Uint.ofNat 4#usize (2 ^ 256 - 1)) = 2 ^ 256 - 1 := by
  decide +kernel

/-- `?` on `none` breaks with the residual `none`, which converts back to `none`. -/
example :
    core.option.Option.Insts.CoreOpsTry_traitTry.branch (none : Option Nat) = .ok (.Break none) ∧
    core.option.Option.Insts.CoreOpsTry_traitFromResidualOptionNever.from_residual Nat none =
      .ok none := ⟨rfl, rfl⟩

/-- `unwrap_or_default` on `none` returns the default value. -/
example :
    core.option.Option.unwrap_or_default { default := .ok false } (none : Option Bool) =
      .ok false := rfl

/-- `Result::ok` drops the error, and `is_err` sees it. -/
example :
    core.result.Result.ok (.Err 1 : core.result.Result Nat Nat) = .ok none ∧
    core.result.Result.is_err (.Err 1 : core.result.Result Nat Nat) = .ok true := ⟨rfl, rfl⟩

/-- `u64::try_from(u128)` fails above `u64::MAX`. -/
example : U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from 18446744073709551616#u128 =
    .ok (.Err ()) := by
  simp [U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from, core.num.tryFromUScalar,
    U64.max_eq]

/-- `u64::try_from(i64)` fails on a negative value. -/
example : U64.Insts.CoreConvertTryFromI64TryFromIntError.try_from (-1)#i64 = .ok (.Err ()) := by
  simp [U64.Insts.CoreConvertTryFromI64TryFromIntError.try_from, core.num.tryFromIScalarToUScalar]

/-- `saturating_mul` stops at `MAX` for unsigned and at `MIN` for signed types. -/
example : core.num.U8.saturating_mul 16#u8 16#u8 = .ok 255#u8 := by
  simp [core.num.U8.saturating_mul, UScalar.saturating_mul, U8.max_eq]
  decide
example : core.num.I8.saturating_mul (-16)#i8 16#i8 = .ok (-128)#i8 := by
  simp [core.num.I8.saturating_mul, IScalar.saturating_mul, I8.max_eq, I8.min_eq]
  decide

/-- `max_value` is `MAX`. -/
example : core.num.U64.max_value = .ok core.num.U64.MAX := rfl

/-- An exhausted `a..=b` no longer contains `b`. -/
example :
    core.ops.range.RangeInclusive.contains core.cmp.PartialOrdU64 core.cmp.PartialOrdU64
      core.cmp.PartialOrdU64 ⟨1#u64, 5#u64, true⟩ 5#u64 = .ok false ∧
    core.ops.range.RangeInclusive.contains core.cmp.PartialOrdU64 core.cmp.PartialOrdU64
      core.cmp.PartialOrdU64 ⟨1#u64, 5#u64, false⟩ 5#u64 = .ok true := by
  simp [core.ops.range.RangeInclusive.contains, core.cmp.impls.PartialOrdU64.le,
    core.cmp.impls.PartialOrdU64.lt]

section ResultMap
open Aeneas Result

/-- The closure of `r.map(|x| x + 1)`, in the shape that Aeneas generates. -/
@[reducible] def incr.closure := Unit

@[step_simps]
def incr.closure.call_once (_ : incr.closure) (x : U32) : Result U32 := x + 1#u32

@[reducible] def incr.closure.FnOnceInst :
    core.ops.function.FnOnce incr.closure U32 U32 := { call_once := incr.closure.call_once }

/-- `step* +inferPost` proves `Result::map` on an `Ok` value. -/
example (x : U32) (hx : x.val < U32.max) :
    core.result.Result.map incr.closure.FnOnceInst (.Ok x : core.result.Result U32 Bool) ()
      ⦃ r => ∃ y, r = .Ok y ∧ y.val = x.val + 1 ⦄ := by
  step* +inferPost

/-- `step*` proves `Result::map` on an `Err` value. -/
example (e : Bool) :
    core.result.Result.map incr.closure.FnOnceInst (.Err e : core.result.Result U32 Bool) ()
      ⦃ r => r = .Err e ⦄ := by
  step*

end ResultMap

section SolanaProgram
open Aeneas

/-- `step*` rewrites `lamports`, `Clock::get` and `invoke` inside a `do` block. -/
example (a : solana_program.account_info.AccountInfo)
    (i : solana_program.instruction.Instruction)
    (accounts : Slice solana_program.account_info.AccountInfo) :
    (do
      let lamports ← solana_program.account_info.AccountInfo.impl.lamports a
      let clock ← solana_program.clock.Clock.Insts.Solana_programSysvarSysvar.get
      let result ← solana_program.program.invoke i accounts
      Result.ok (lamports, clock, result))
      ⦃ r => r = (a.lamports.val.val,
        solana_program.clock.Clock.Insts.Solana_programSysvarSysvar.get.result,
        solana_program.program.invoke.result i accounts) ⦄ := by
  step*

end SolanaProgram

section SolanaPubkey
open Aeneas

/-- Two calls of `from_str_const` with the same string return equal keys, if
the call returns a key. -/
example (s : Str) (key : solana_pubkey.Pubkey)
    (h : solana_pubkey.Pubkey.from_str_const s = .ok key) :
    (do
      let a ← solana_pubkey.Pubkey.from_str_const s
      let b ← solana_pubkey.Pubkey.from_str_const s
      solana_pubkey.Pubkey.Insts.CoreCmpPartialEqPubkey.eq a b)
      ⦃ r => r = true ⦄ := by
  simp only [h]
  step*

/-- A match on the variants of `PubkeyError` under their `solana_pubkey`
names. -/
example (e : solana_pubkey.PubkeyError) :
    (match e with
      | solana_pubkey.PubkeyError.MaxSeedLengthExceeded => 0
      | solana_pubkey.PubkeyError.InvalidSeeds => 1
      | solana_pubkey.PubkeyError.IllegalOwner => 2) < 3 := by
  cases e <;> decide

end SolanaPubkey

section SolanaProgramError
open Aeneas

/-- `step*` rewrites the conversion from `PubkeyError` and `eq` inside a `do`
block. -/
example :
    (do
      let e ← solana_program_error.ProgramError.Insts.CoreConvertFromPubkeyError.from
        solana_pubkey.PubkeyError.InvalidSeeds
      solana_program_error.ProgramError.Insts.CoreCmpPartialEqProgramError.eq e
        solana_program_error.ProgramError.InvalidSeeds)
      ⦃ r => r = true ⦄ := by
  step*

end SolanaProgramError

section SolanaAccountInfo
open Aeneas

/-- `step*` rewrites `lamports`, `data_len`, `try_borrow_mut_lamports` and
`resize` inside a `do` block. -/
example (a : solana_account_info.AccountInfo) (n : Usize) :
    (do
      let lamports ← solana_account_info.AccountInfo.impl.lamports a
      let len ← solana_account_info.AccountInfo.data_len a
      let guard ← solana_account_info.AccountInfo.try_borrow_mut_lamports a
      let resized ← solana_account_info.AccountInfo.resize a n
      Result.ok (lamports, len.val, guard, resized))
      ⦃ r => r = (a.lamports.val.val, a.data.val.val.length,
        .Ok ⟨a.lamports.val.val⟩, solana_account_info.AccountInfo.resize.result a n) ⦄ := by
  step*

/-- `next_account_info` on an empty slice returns `NotEnoughAccountKeys`. -/
example (it : core.slice.iter.Iter solana_account_info.AccountInfo)
    (h : ¬ it.i < it.slice.len) :
    (do
      let (r, _) ← solana_account_info.next_account_info
        (core.iter.traits.iterator.IteratorSliceIter solana_account_info.AccountInfo) it
      Result.ok r)
      ⦃ r => r = .Err solana_program_error.ProgramError.NotEnoughAccountKeys ⦄ := by
  step*

end SolanaAccountInfo

section SolanaInstruction
open Aeneas

/-- `step*` proves that `AccountMeta::new` gives a writable account and
`AccountMeta::new_readonly` one that is not writable. -/
example (key : solana_pubkey.Pubkey) (is_signer : Bool) :
    (do
      let w ← solana_instruction.account_meta.AccountMeta.new key is_signer
      let r ← solana_instruction.account_meta.AccountMeta.new_readonly key is_signer
      Result.ok (w, r))
      ⦃ p => p = ({ pubkey := key, is_signer, is_writable := true },
        { pubkey := key, is_signer, is_writable := false }) ⦄ := by
  step*

/-- `step*` proves that two `InstructionError::Custom` errors are equal only
with the same code. -/
example (a b : Std.U32) :
    solana_instruction.error.InstructionError.Insts.CoreCmpPartialEqInstructionError.eq
      (.Custom a) (.Custom b)
      ⦃ r => r = true ↔ a = b ⦄ := by
  step*
  simp_all

end SolanaInstruction

section SolanaClock
open Aeneas

/-- `step*` proves that a clone of a `Clock` is equal to it. -/
example (c : solana_clock.Clock) :
    (do
      let c1 ← solana_clock.Clock.Insts.CoreCloneClone.clone c
      solana_clock.Clock.Insts.CoreCmpPartialEqClock.eq c c1)
      ⦃ b => b = true ⦄ := by
  step*

/-- The default `Clock` has the slot 0. -/
example : solana_clock.Clock.Insts.CoreDefaultDefault.default ⦃ c => c.slot = 0#u64 ⦄ := by
  step*

end SolanaClock

section SolanaProgramOption
open Aeneas

/-- A clone of `COption::Some` of a `u64` is equal to it. -/
example (x : U64) :
    (do
      let o ← solana_program_option.COption.Insts.CoreCloneClone.clone
        core.clone.CloneU64 (.Some x)
      solana_program_option.COption.Insts.CoreCmpPartialEqCOption.eq
        core.cmp.PartialEqU64 (.Some x) o)
      ⦃ b => b = true ⦄ := by
  simp

/-- `COption::Some` differs from the default, which is `COption::None`. -/
example (x : U64) :
    (do
      let o ← solana_program_option.COption.Insts.CoreDefaultDefault.default U64
      solana_program_option.COption.Insts.CoreCmpPartialEqCOption.eq
        core.cmp.PartialEqU64 (.Some x) o)
      ⦃ b => b = false ⦄ := by
  simp

/-- `unwrap` panics on `COption::None`. -/
example : solana_program_option.COption.unwrap (.None : solana_program_option.COption U64)
    = .fail .panic := by
  simp

/-- A `COption` built from an `Option` converts back to the same `Option`. -/
example (o : Option U64) :
    (do
      let c ← solana_program_option.COption.Insts.CoreConvertFromOption.from o
      core.option.Option.Insts.CoreConvertFromCOption.from c)
      ⦃ r => r = o ⦄ := by
  cases o <;> simp

/-- `replace` returns the old option and stores the new value. -/
example (c : solana_program_option.COption U64) (x : U64) :
    solana_program_option.COption.replace c x ⦃ r => r = (c, .Some x) ⦄ := by
  simp

end SolanaProgramOption

section SplToken2022
open Aeneas

/-- The program id passes `check_id`. -/
example :
    (do
      let id ← spl_token_2022.id
      spl_token_2022.check_id id)
      ⦃ b => b = true ⦄ := by
  simp

/-- The default token account is not frozen and not native. -/
example :
    (do
      let a ← spl_token_2022.state.Account.Insts.CoreDefaultDefault.default
      let frozen ← spl_token_2022.state.Account.is_frozen a
      let native ← spl_token_2022.state.Account.impl.is_native a
      .ok (frozen, native))
      ⦃ r => r = (false, false) ⦄ := by
  simp

/-- A token account owned by the System program passes
`is_owned_by_system_program_or_incinerator`. -/
example (a : spl_token_2022.state.Account)
    (h : a.owner.key = Solanalib.Runtime.Pubkey.zero) :
    spl_token_2022.state.Account.is_owned_by_system_program_or_incinerator a
      ⦃ b => b = true ⦄ := by
  simp [h, solana_program.system_program.check_id]

/-- A clone of a mint is equal to it. -/
example (m : spl_token_2022.state.Mint) :
    (do
      let m1 ← spl_token_2022.state.Mint.Insts.CoreCloneClone.clone m
      spl_token_2022.state.Mint.Insts.CoreCmpPartialEqMint.eq m m1)
      ⦃ b => b = true ⦄ := by
  simp

end SplToken2022

section SplToken
open Aeneas

/-- The id of the Token-2022 program does not pass `spl_token::check_id`. -/
example :
    (do
      let id ← spl_token_2022.id
      spl_token.check_id id)
      ⦃ b => b = false ⦄ := by
  simp
  decide

/-- A token account in the state `Frozen` passes `is_frozen`. -/
example (a : spl_token.state.Account) (h : a.state = .Frozen) :
    spl_token.state.Account.is_frozen a ⦃ b => b = true ⦄ := by
  simp [h]

end SplToken

section AnchorSpl
open Aeneas

/-- The owner of a `token::TokenAccount` passes `spl_token::check_id`. -/
example :
    (do
      let id ← anchor_spl.token.TokenAccount.Insts.Anchor_langOwner.owner
      spl_token.check_id id)
      ⦃ b => b = true ⦄ := by
  simp

/-- The id of `Token` is the owner of a `token::Mint`. -/
example :
    anchor_spl.token.Token.Insts.Anchor_langId.id =
      anchor_spl.token.Mint.Insts.Anchor_langOwner.owner := by
  simp

/-- `step*` reads the amount of a `token::TokenAccount` through `deref`. -/
example (a : anchor_spl.token.TokenAccount) :
    (do
      let account ← anchor_spl.token.TokenAccount.Insts.CoreOpsDerefDerefAccount.deref a
      Result.ok account.amount)
      ⦃ r => r = a.account.amount ⦄ := by
  step*

/-- A clone of a `token::Mint` is equal to it. -/
example (m : anchor_spl.token.Mint) :
    (do
      let n ← anchor_spl.token.Mint.Insts.CoreCloneClone.clone m
      anchor_spl.token.Mint.Insts.CoreCmpPartialEqMint.eq m n)
      ⦃ r => r = true ⦄ := by
  simp

/-- The id of `Token2022` passes `spl_token_2022::check_id`. -/
example :
    (do
      let id ← anchor_spl.token_2022.Token2022.Insts.Anchor_langId.id
      spl_token_2022.check_id id)
      ⦃ b => b = true ⦄ := by
  simp

/-- `step*` reads the amount of a `TokenAccount` through `deref`. -/
example (a : anchor_spl.token_interface.TokenAccount) :
    (do
      let account ←
        anchor_spl.token_interface.TokenAccount.Insts.CoreOpsDerefDerefAccount.deref a
      Result.ok account.amount)
      ⦃ r => r = a.account.amount ⦄ := by
  step*

/-- `step*` reads the decimals of a `Mint` through `deref`. -/
example (m : anchor_spl.token_interface.Mint) :
    (do
      let mint ← anchor_spl.token_interface.Mint.Insts.CoreOpsDerefDerefMint.deref m
      Result.ok mint.decimals)
      ⦃ r => r = m.mint.decimals ⦄ := by
  step*

/-- A clone of a `TokenAccount` is equal to it. -/
example (a : anchor_spl.token_interface.TokenAccount) :
    (do
      let b ← anchor_spl.token_interface.TokenAccount.Insts.CoreCloneClone.clone a
      anchor_spl.token_interface.TokenAccount.Insts.CoreCmpPartialEqTokenAccount.eq a b)
      ⦃ r => r = true ⦄ := by
  simp

/-- The ids of `TokenInterface` are the ids of the Token program and of the
Token-2022 program, in this order. -/
example :
    (do
      let ids ← anchor_spl.token_interface.TokenInterface.Insts.Anchor_langIds.ids
      let token ← spl_token.ID
      let token_2022 ← spl_token_2022.ID
      Result.ok (ids.val = [token, token_2022]))
      ⦃ r => r ⦄ := by
  simp [anchor_spl.token_interface.ids]

/-- The owners of a `Mint` are the ids of `TokenInterface`. -/
example :
    anchor_spl.token_interface.Mint.Insts.Anchor_langOwners.owners =
      anchor_spl.token_interface.TokenInterface.Insts.Anchor_langIds.ids := by
  simp

end AnchorSpl

section SolanaRent
open Aeneas

/-- `step*` proves that a clone of a `Rent` has the same minimum balance. -/
example (r : solana_rent.Rent) (n : Usize) :
    (do
      let r1 ← solana_rent.Rent.Insts.CoreCloneClone.clone r
      solana_rent.Rent.minimum_balance r1 n)
      ⦃ b => b = r.minimumBalance n ⦄ := by
  step*

end SolanaRent

section SolanaSysvar
open Aeneas

/-- `step*` rewrites `Clock::get` and `Rent::get` to their hidden results. -/
example :
    (do
      let clock ← solana_clock.Clock.Insts.Solana_sysvarSysvar.get
      let rent ← solana_rent.Rent.Insts.Solana_sysvarSysvar.get
      Result.ok (clock, rent))
      ⦃ r => r = (solana_clock.Clock.Insts.Solana_sysvarSysvar.get.result,
        solana_rent.Rent.Insts.Solana_sysvarSysvar.get.result) ⦄ := by
  step*

/-- Under the hypothesis that `Clock::get` succeeds, the slot it returns is
the slot of the hidden `Clock`. -/
example (c : solana_clock.Clock)
    (h : solana_clock.Clock.Insts.Solana_sysvarSysvar.get.result = .Ok c) :
    (do
      let r ← solana_clock.Clock.Insts.Solana_sysvarSysvar.get
      match r with
      | .Ok clock => Result.ok clock.slot
      | .Err _ => Result.ok 0#u64)
      ⦃ slot => slot = c.slot ⦄ := by
  simp [h]

end SolanaSysvar

section SolanaSdkIds
open Aeneas

/-- `step*` proves that `check_id` of a module accepts the `ID` and the `id`
of that module. -/
example :
    (do
      let k ← solana_sdk_ids.sysvar.clock.ID
      let k1 ← solana_sdk_ids.sysvar.clock.id
      let b ← solana_sdk_ids.sysvar.clock.check_id k
      let b1 ← solana_sdk_ids.sysvar.clock.check_id k1
      Result.ok (b, b1))
      ⦃ r => r = (true, true) ⦄ := by
  step*

/-- The key of `sysvar::rent::ID` is the address of
`Solanalib.Runtime.Ids`. -/
example :
    solana_sdk_ids.sysvar.rent.ID ⦃ k => k.key = Solanalib.Runtime.Ids.sysvarRent ⦄ := by
  step*

/-- `step*` proves that the id of the System program is the zero key. -/
example :
    (do
      let k ← solana_sdk_ids.system_program.id
      solana_sdk_ids.system_program.check_id k)
      ⦃ b => b = true ⦄ := by
  step*

/-- `sysvar::clock::check_id` rejects `sysvar::rent::ID`. -/
example :
    (do
      let k ← solana_sdk_ids.sysvar.rent.ID
      solana_sdk_ids.sysvar.clock.check_id k)
      ⦃ b => b = false ⦄ := by
  simp; decide

end SolanaSdkIds

section SolanaSystemInterface
open Aeneas Aeneas.Std

/-- `step*` proves that `instruction::transfer` builds an instruction to the
System program with the data of a transfer. -/
example (from_pubkey to_pubkey : solana_pubkey.Pubkey) (lamports : U64) :
    solana_system_interface.instruction.transfer from_pubkey to_pubkey lamports
    ⦃ i => i.program_id.key = Solanalib.Runtime.Pubkey.zero ∧
      i.data = LusternaLib.SolanaProgram.SystemInstruction.transferData lamports ⦄ := by
  step*

/-- `step*` proves that `program::check_id` accepts `program::ID`. -/
example :
    (do
      let k ← solana_system_interface.program.ID
      solana_system_interface.program.check_id k)
      ⦃ b => b = true ⦄ := by
  step*

/-- The allocation limit of a transaction is twice the data length limit. -/
example :
    (do
      let n ← solana_system_interface.MAX_PERMITTED_DATA_LENGTH
      let m ← solana_system_interface.MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION
      Result.ok (n, m))
      ⦃ r => r.2.val = 2 * r.1.val ⦄ := by
  simp

end SolanaSystemInterface

section SolanaNativeToken
open Aeneas Aeneas.Std

/-- `step*` proves that `LAMPORTS_PER_SOL` lamports are one `Sol` of
`LAMPORTS_PER_SOL`. -/
example :
    (do
      let n ← solana_native_token.LAMPORTS_PER_SOL
      let s : solana_native_token.Sol := n
      Result.ok s)
      ⦃ s => s.val = 1000000000 ⦄ := by
  step*

end SolanaNativeToken

section SolanaHash
open Aeneas Aeneas.Std

/-- `step*` proves that a `Hash` built from an array is equal to its clone
and has the bytes of the array. -/
example (a : Array U8 32#usize) :
    (do
      let h ← solana_hash.Hash.new_from_array a
      let h1 ← solana_hash.Hash.Insts.CoreCloneClone.clone h
      let b ← solana_hash.Hash.Insts.CoreCmpPartialEqHash.eq h h1
      let bytes ← solana_hash.Hash.to_bytes h
      Result.ok (b, bytes))
      ⦃ r => r = (true, a) ⦄ := by
  step*

/-- `step*` proves that `Hash::new` of a slice of 32 bytes has these bytes. -/
example (s : Slice U8) (h : s.val.length = 32) :
    (do
      let hash ← solana_hash.Hash.new s
      solana_hash.Hash.Insts.CoreConvertAsRefSliceU8.as_ref hash)
      ⦃ r => r.val = s.val ⦄ := by
  step*

/-- `Hash::new` panics on a slice of another length. -/
example (s : Slice U8) (h : s.val.length ≠ 32) :
    solana_hash.Hash.new s = .fail .panic := by
  simp [solana_hash.Hash.new, h]

/-- Under the hypothesis that `from_str` succeeds, the bytes it returns are
the bytes of the hidden `Hash`. -/
example (s : Str) (hash : solana_hash.Hash)
    (h : solana_hash.Hash.Insts.CoreStrTraitsFromStrParseHashError.from_str.result s
      = .Ok hash) :
    (do
      let r ← solana_hash.Hash.Insts.CoreStrTraitsFromStrParseHashError.from_str s
      match r with
      | .Ok x => solana_hash.Hash.to_bytes x
      | .Err _ => Result.fail .panic)
      ⦃ bytes => bytes = hash.bytes ⦄ := by
  simp [h]

/-- The two variants of `ParseHashError` are not equal. -/
example :
    solana_hash.ParseHashError.Insts.CoreCmpPartialEqParseHashError.eq .WrongSize .Invalid
      ⦃ b => b = false ⦄ := by
  simp

end SolanaHash

section SolanaSha256Hasher
open Aeneas Aeneas.Std

/-- `hashv` of two slices is `hash` of the first followed by the second, and
the `Hasher` that gets both slices returns the same hash. -/
example (a b ab : Slice U8) (h : ab.val = a.val ++ b.val) :
    (do
      let s ← lift (Array.to_slice (Array.make 2#usize [a, b]))
      let h1 ← solana_sha256_hasher.hashv s
      let h2 ← solana_sha256_hasher.hash ab
      let hasher ← solana_sha256_hasher.Hasher.Insts.CoreDefaultDefault.default
      let hasher ← solana_sha256_hasher.Hasher.hash hasher a
      let hasher ← solana_sha256_hasher.Hasher.hash hasher b
      let h3 ← solana_sha256_hasher.Hasher.result hasher
      Result.ok (h1, h2, h3))
      ⦃ r => r.1 = r.2.1 ∧ r.1 = r.2.2 ⦄ := by
  simp [h, Array.to_slice, Array.make, lift]

/-- `extend_and_hash` is `hashv` of the bytes of the hash and the slice. -/
example (id : solana_hash.Hash) (val : Slice U8) :
    (do
      let bytes ← solana_hash.Hash.Insts.CoreConvertAsRefSliceU8.as_ref id
      let s ← lift (Array.to_slice (Array.make 2#usize [bytes, val]))
      let h1 ← solana_sha256_hasher.hashv s
      let h2 ← solana_sha256_hasher.extend_and_hash id val
      Result.ok (h1, h2))
      ⦃ r => r.1 = r.2 ⦄ := by
  simp [Array.to_slice, Array.make, lift]

end SolanaSha256Hasher

section SolanaCpi
open Aeneas Aeneas.Std

/-- `step*` rewrites `invoke` and `invoke_signed` to their hidden results. -/
example (ix : solana_instruction.Instruction) (accounts : Slice solana_account_info.AccountInfo)
    (seeds : Slice (Slice (Slice U8))) :
    (do
      let r ← solana_cpi.invoke ix accounts
      let r1 ← solana_cpi.invoke_signed ix accounts seeds
      Result.ok (r, r1))
      ⦃ r => r = (solana_cpi.invoke.result ix accounts,
        solana_cpi.invoke_signed.result ix accounts seeds) ⦄ := by
  step*

/-- Under the hypothesis that the CPI of `invoke_unchecked` succeeds, code
after the call runs. -/
example (ix : solana_instruction.Instruction) (accounts : Slice solana_account_info.AccountInfo)
    (h : solana_cpi.invoke_unchecked.result ix accounts = .Ok ()) :
    (do
      let r ← solana_cpi.invoke_unchecked ix accounts
      match r with
      | .Ok () => solana_cpi.MAX_RETURN_DATA
      | .Err _ => Result.fail .panic)
      ⦃ n => n = 1024#usize ⦄ := by
  simp [h]

end SolanaCpi

section SolanaInvoke
open Aeneas Aeneas.Std

/-- `invoke_signed` of `solana_invoke` returns the result of `invoke_signed`
of `solana_cpi` on the same arguments. -/
example (ix : solana_instruction.Instruction) (accounts : Slice solana_account_info.AccountInfo)
    (seeds : Slice (Slice (Slice U8))) :
    solana_invoke.invoke_signed ix accounts seeds
      ⦃ r => r = solana_cpi.invoke_signed.result ix accounts seeds ⦄ := by
  step*

end SolanaInvoke

section SolanaProgramEntrypoint
open Aeneas Aeneas.Std

/-- `step*` proves that the default heap ends at `0x300008000`. -/
example :
    (do
      let start ← solana_program_entrypoint.HEAP_START_ADDRESS
      let len ← solana_program_entrypoint.HEAP_LENGTH
      Result.ok (start.val + len.val))
      ⦃ r => r = 0x300008000 ⦄ := by
  step*

end SolanaProgramEntrypoint

section AnchorLang
open Aeneas

/-- `step*` proves `to_account_info` of a `Signer` through its `AsRef` impl. -/
example (s : anchor_lang.accounts.signer.Signer) :
    anchor_lang.ToAccountInfo.Blanket.to_account_info
      ⟨anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref⟩ s
      ⦃ r => r = s.info ⦄ := by
  step*

/-- `step*` rewrites `deref` and `key` of a `Signer` inside a `do` block. -/
example (s : anchor_lang.accounts.signer.Signer) :
    (do
      let info ← anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref s
      let key ← anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key s
      Result.ok (info.is_signer, key))
      ⦃ r => r = (s.info.is_signer, s.info.key) ⦄ := by
  step*

/-- `step*` proves that a write through `deref_mut` of a `Sysvar<Clock>` changes
the sysvar and keeps the account. -/
example (s : anchor_lang.accounts.sysvar.Sysvar solana_program.clock.Clock) (slot : U64) :
    (do
      let (c, back) ←
        anchor_lang.accounts.sysvar.Sysvar.Insts.CoreOpsDerefDerefMut.deref_mut
          ⟨solana_program.clock.Clock.Insts.Solana_programSysvarSysvar.get⟩ s
      Result.ok (back { c with slot }))
      ⦃ r => r.account.slot = slot ∧ r.info = s.info ⦄ := by
  step*

/-- `step*` proves that `System::id` is the key of 32 zero bytes. -/
example :
    anchor_lang.system_program.System.Insts.Anchor_langId.id
      ⦃ p => p.key = Solanalib.Runtime.Pubkey.zero ⦄ := by
  step*

/-- `step*` rewrites the conversion of an `ErrorCode` and `with_values`. -/
example :
    (do
      let e ← anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .RequireEqViolated
      anchor_lang.error.Error.with_values e (1#u64, 2#u64))
      ⦃ r => ∃ ae, r = .AnchorError ae ∧ ae.compared_values.isSome ⦄ := by
  step*
  simp [anchor_lang.error.Error.withCompared]

/-- `Context::new` builds the context from its arguments, and its back function
returns the accounts of the context it is given. -/
example {T B : Type} (bumpsInst : anchor_lang.Bumps T B)
    (program_id : solana_program.pubkey.Pubkey) (accounts accounts' : T)
    (ra : Slice solana_program.account_info.AccountInfo) (bumps : B) :
    (do
      let (c, back) ← anchor_lang.context.Context.new bumpsInst program_id accounts ra bumps
      Result.ok (c, back { c with accounts := accounts' }))
      = .ok ({ program_id, accounts, remaining_accounts := ra, bumps }, accounts') := by
  simp

/-- `step*` proves that `CpiContext::new` sets no signer seeds and that
`with_signer` and `with_remaining_accounts` set their field only. -/
example {T : Type} (metas : anchor_lang.ToAccountMetas T) (infos : anchor_lang.ToAccountInfos T)
    (program : solana_program.account_info.AccountInfo) (accounts : T)
    (seeds : Slice (Slice (Slice U8)))
    (ra : alloc.vec.Vec solana_program.account_info.AccountInfo) :
    (do
      let c ← anchor_lang.context.CpiContext.new metas infos program accounts
      let c1 ← anchor_lang.context.CpiContext.with_signer metas infos c seeds
      let c2 ← anchor_lang.context.CpiContext.with_remaining_accounts metas infos c1 ra
      Result.ok (c.signer_seeds.length, c2))
      ⦃ r => r = (0, { accounts, remaining_accounts := ra, program, signer_seeds := seeds }) ⦄ := by
  step*

/-- `system_program::transfer` succeeds exactly when `invoke_signed` succeeds on
the instruction of `system_instruction::transfer`, the two accounts and the
signer seeds of the `CpiContext`. -/
example (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Transfer)
    (lamports : U64) :
    (do
      let ix ← solana_program.system_instruction.transfer ctx.accounts.from.key
        ctx.accounts.to.key lamports
      let native ← solana_program.program.invoke_signed ix
        (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds
      let r ← anchor_lang.system_program.transfer ctx lamports
      Result.ok (native, r))
      ⦃ p => p.1 = .Ok () ↔ p.2 = .Ok () ⦄ := by
  simp [anchor_lang.system_program.cpi, solana_program.system_instruction.transfer,
    solana_program.system_instruction.instruction, solana_program.system_program.id]
  split <;> simp_all

/-- `step*` proves that the default `sub_lamports` of a `Signer` returns the
signer when the amount is at most its lamports. -/
example (s : anchor_lang.accounts.signer.Signer) (amount : U64)
    (lamports : anchor_lang.Lamports anchor_lang.accounts.signer.Signer)
    (hinst : lamports.coreconvertAsRefSelfAccountInfoInst =
      ⟨anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref⟩)
    (h : amount.val ≤ s.info.lamports.val.val.val) :
    anchor_lang.Lamports.sub_lamports.default lamports s amount ⦃ r => r = .Ok s ⦄ := by
  simp only [anchor_lang.Lamports.sub_lamports.default,
    anchor_lang.Lamports.subLamportsDefault, hinst]
  step*

/-- `step*` rewrites `key` of a `Program` and the default `discriminator`. -/
example {T : Type} (p : anchor_lang.accounts.program.Program T) (d : Array U8 8#usize) :
    (do
      let key ← anchor_lang.accounts.program.Program.Insts.Anchor_langKey.key ⟨⟩ p
      let a ← anchor_lang.Discriminator.discriminator.default (Self := T) ⟨.ok d, .ok d⟩
      Result.ok (key, a))
      ⦃ r => r = (p.info.key, d) ⦄ := by
  step*

/-- `step*` proves that a write through `deref_mut` of an `Account` changes the
value and keeps the account, and that `into_inner` returns the value. -/
example {T : Type} (a : anchor_lang.accounts.account.Account T) (v : T)
    (clone : core.clone.Clone T) :
    (do
      let (_, back) ←
        anchor_lang.accounts.account.Account.Insts.CoreOpsDerefDerefMut.deref_mut ⟨⟩ ⟨⟩ clone a
      let a1 := back v
      let inner ← anchor_lang.accounts.account.Account.into_inner ⟨⟩ ⟨⟩ clone a1
      Result.ok (a1.info, inner))
      ⦃ r => r = (a.info, v) ⦄ := by
  step*

/-- `step*` proves that a write through `deref_mut` of an `InterfaceAccount`
changes the value and keeps the account and the owner. -/
example {T : Type} (a : anchor_lang.accounts.interface_account.InterfaceAccount T) (v : T)
    (clone : core.clone.Clone T) :
    (do
      let (_, back) ←
        anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreOpsDerefDerefMut.deref_mut
          ⟨⟩ ⟨⟩ clone a
      let a1 := back v
      let inner ←
        anchor_lang.accounts.interface_account.InterfaceAccount.into_inner ⟨⟩ ⟨⟩ clone a1
      Result.ok (a1.account.info, a1.owner, inner))
      ⦃ r => r = (a.account.info, a.owner, v) ⦄ := by
  step*

/-- `step*` rewrites `clone` and `key` of an `AccountLoader`. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T) :
    (do
      let l1 ← anchor_lang.accounts.account_loader.AccountLoader.Insts.CoreCloneClone.clone
        zeroCopy.corecloneCloneInst zeroCopy owner l
      anchor_lang.accounts.account_loader.AccountLoader.Insts.Anchor_langKey.key zeroCopy owner l1)
      ⦃ r => r = l.info.key ⦄ := by
  step*

/-- The codes that the `load` methods of `AccountLoader` return are those of
`AccountDiscriminatorAlreadySet`, `AccountDiscriminatorMismatch` and
`AccountNotMutable`. -/
example :
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorAlreadySet
      = .ok (.ofCode 3000#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountDiscriminatorMismatch
      = .ok (.ofCode 3002#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .AccountNotMutable
      = .ok (.ofCode 3006#u32) := by
  have h0 : IScalar.hcast .U32 3000#isize = 3000#u32 := by scalar_tac
  have h2 : IScalar.hcast .U32 3002#isize = 3002#u32 := by scalar_tac
  have h6 : IScalar.hcast .U32 3006#isize = 3006#u32 := by scalar_tac
  simp [read_discriminant, anchor_lang.error.ErrorCode.read_discriminant, h0, h2, h6]

/-- `load_mut` on a loader whose account is not writable returns
`AccountNotMutable`. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T)
    (h : l.info.is_writable = false) :
    anchor_lang.accounts.account_loader.AccountLoader.load_mut zeroCopy owner l
      ⦃ r => ∃ ae, r.1 = .Err (.AnchorError ae) ∧ ae.error_code_number = 3006#u32 ⦄ := by
  simp [h]

/-- `load_mut` on a writable account with the discriminator of `T` returns the
value of the loader. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T)
    (h : l.info.is_writable = true)
    (hd : zeroCopy.DiscriminatorInst.discriminator = .ok l.discriminator) :
    anchor_lang.accounts.account_loader.AccountLoader.load_mut zeroCopy owner l
      ⦃ r => r.1 = .Ok ⟨l.account⟩ ⦄ := by
  simp [h, hd]

/-- `load` on a loader whose `discriminator` is not the discriminator of `T`
returns `AccountDiscriminatorMismatch`. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T) (d : Array U8 8#usize)
    (hd : zeroCopy.DiscriminatorInst.discriminator = .ok d) (hne : l.discriminator ≠ d) :
    anchor_lang.accounts.account_loader.AccountLoader.load zeroCopy owner l
      ⦃ r => ∃ ae, r = .Err (.AnchorError ae) ∧ ae.error_code_number = 3002#u32 ⦄ := by
  simp [hd, hne]

/-- `load_init` on a writable account succeeds only if `discriminator` is 8
zero bytes. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T)
    (h : l.info.is_writable = true) :
    anchor_lang.accounts.account_loader.AccountLoader.load_init zeroCopy owner l
      ⦃ r => (∃ v, r.1 = .Ok v) ↔ l.discriminator = Array.repeat 8#usize 0#u8 ⦄ := by
  by_cases hz : l.discriminator = Array.repeat 8#usize 0#u8 <;> simp [h, hz]

/-- `__private::max` returns the larger argument. -/
example : anchor_lang.__private.max 3#usize 8#usize = .ok 8#usize ∧
    anchor_lang.__private.max 8#usize 3#usize = .ok 8#usize := by
  simp [anchor_lang.__private.max]

end AnchorLang

-- No Rust pattern is registered twice with the same attribute, in `LusternaLib` or in the
-- packages it imports. A pattern is the string of a `rust_type`, `rust_const`, `rust_fun`,
-- `rust_trait` or `rust_trait_impl` attribute.
-- `Aeneas.Extract.write` throws on the first pattern that it finds twice, and this file then
-- fails to compile. The lines that `write` prints are discarded.
open Lean in
run_cmd
  let env ← getEnv
  Aeneas.Extract.write env (fun _line => pure ())
