module
import LusternaLib
import LusternaLib.AnchorLang.V031
meta import Aeneas.Extract.Extract

/-!
# Tests of `LusternaLib.AnchorLang.V031`

Regression tests for the Lean models of `anchor-lang` 0.31 and 0.32. They are not in
`LusternaLibTest.lean`, because that file imports
`LusternaLib.AnchorLang.V029`, which defines the same names. Each `example`
passes iff the file type-checks.
-/

open Aeneas Aeneas.Std

/-- The conversion of `InvalidNumericConversion` and of a `TryFromIntError`
give the error with the code 4102. -/
example (e : core.num.error.TryFromIntError) :
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from .InvalidNumericConversion
      = .ok (.ofCode 4102#u32) ∧
    anchor_lang.error.Error.Insts.CoreConvertFromTryFromIntError.from e
      = .ok (.ofCode 4102#u32) := by
  have h : IScalar.hcast .U32 4102#isize = 4102#u32 := by scalar_tac
  simp [read_discriminant, anchor_lang.error.ErrorCode.read_discriminant, h]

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

/-- The default `sub_lamports` returns `ArithmeticOverflow` when the amount
is more than the lamports, and the account otherwise. -/
example {Self : Type} (inst : anchor_lang.Lamports Self) (s : Self) (lamports amount : U64)
    (h : inst.get_lamports s = .ok lamports) :
    anchor_lang.Lamports.sub_lamports.default inst s amount
      ⦃ r => if amount.val ≤ lamports.val then r = .Ok s
        else ∃ pe, r = .Err (.ProgramError pe) ∧ pe.program_error = .ArithmeticOverflow ⦄ := by
  by_cases hc : amount.val ≤ lamports.val <;>
    simp [anchor_lang.Lamports.sub_lamports.default, anchor_lang.Lamports.subLamportsDefault, h, hc]

/-- The default `add_lamports` returns `ArithmeticOverflow` when the sum is
more than `U64.max`, and the account otherwise. -/
example {Self : Type} (inst : anchor_lang.Lamports Self) (s : Self) (lamports amount : U64)
    (h : inst.get_lamports s = .ok lamports) :
    anchor_lang.Lamports.add_lamports.default inst s amount
      ⦃ r => if lamports.val + amount.val ≤ U64.max then r = .Ok s
        else ∃ pe, r = .Err (.ProgramError pe) ∧ pe.program_error = .ArithmeticOverflow ⦄ := by
  by_cases hc : lamports.val + amount.val ≤ U64.max <;>
    simp [anchor_lang.Lamports.add_lamports.default, anchor_lang.Lamports.addLamportsDefault, h, hc]

/-- The conversion of an `Error` to a `ProgramError` gives the `ProgramError`
that the `Error` was made from. -/
example (e : solana_program_error.ProgramError) :
    (do
      let ae ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from e
      solana_program_error.ProgramError.Insts.CoreConvertFromError.from ae)
      = .ok e := by
  simp

/-- `key` of a `Pubkey` and of an `AccountInfo` have the names of the
`solana-pubkey` and `solana-account-info` impls. -/
example (p : solana_pubkey.Pubkey) (info : solana_account_info.AccountInfo) :
    solana_pubkey.Pubkey.Insts.Anchor_langKey.key p = .ok p ∧
    solana_account_info.AccountInfo.Insts.Anchor_langKey.key info = .ok info.key := by
  simp

/-- `system_program::transfer` succeeds exactly when `invoke_signed` succeeds on
the instruction of `instruction::transfer`, the two accounts and the signer
seeds of the `CpiContext`. -/
example (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Transfer)
    (lamports : U64) :
    (do
      let ix ← solana_system_interface.instruction.transfer ctx.accounts.from.key
        ctx.accounts.to.key lamports
      let native ← solana_cpi.invoke_signed ix
        (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds
      let r ← anchor_lang.system_program.transfer ctx lamports
      Result.ok (native, r))
      ⦃ p => p.1 = .Ok () ↔ p.2 = .Ok () ⦄ := by
  simp [anchor_lang.system_program.cpi, solana_program.system_instruction.transfer,
    solana_program.system_instruction.instruction, solana_program.system_program.id]
  split <;> simp_all

/-- `step*` rewrites `clone` and `key` of a `Sysvar`. -/
example {T : Type} (inst : solana_sysvar.Sysvar T) (s : anchor_lang.accounts.sysvar.Sysvar T) :
    (do
      let s1 ← anchor_lang.accounts.sysvar.Sysvar.Insts.CoreCloneClone.clone inst s
      anchor_lang.accounts.sysvar.Sysvar.Insts.Anchor_langKey.key inst s1)
      ⦃ k => k = s.info.key ⦄ := by
  step*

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
    (hd : zeroCopy.DiscriminatorInst.DISCRIMINATOR = .ok l.discriminator) :
    anchor_lang.accounts.account_loader.AccountLoader.load_mut zeroCopy owner l
      ⦃ r => r.1 = .Ok ⟨l.account⟩ ⦄ := by
  simp [h, hd]

/-- `load` on a loader whose `discriminator` is not the discriminator of `T`
returns `AccountDiscriminatorMismatch`. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T) (d : Slice U8)
    (hd : zeroCopy.DiscriminatorInst.DISCRIMINATOR = .ok d) (hne : l.discriminator ≠ d) :
    anchor_lang.accounts.account_loader.AccountLoader.load zeroCopy owner l
      ⦃ r => ∃ ae, r = .Err (.AnchorError ae) ∧ ae.error_code_number = 3002#u32 ⦄ := by
  simp [hd, hne]

/-- `load_init` on a writable account succeeds only if all bytes of
`discriminator` are zero. -/
example {T : Type} (l : anchor_lang.accounts.account_loader.AccountLoader T)
    (zeroCopy : anchor_lang.ZeroCopy T) (owner : anchor_lang.Owner T)
    (h : l.info.is_writable = true) :
    anchor_lang.accounts.account_loader.AccountLoader.load_init zeroCopy owner l
      ⦃ r => (∃ v, r.1 = .Ok v) ↔ ∀ b ∈ l.discriminator.val, b = 0#u8 ⦄ := by
  by_cases hz : ∀ b ∈ l.discriminator.val, b = 0#u8
  · simpa [h, ite_eq_left hz] using hz
  · simpa [h, ite_eq_right hz] using hz
