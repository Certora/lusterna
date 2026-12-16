module
public import LusternaLib.AnchorLang.Error

/-!
# `anchor_lang::error` of `anchor-lang` 0.29

The items of `anchor_lang::error` that differ in other versions of
`anchor-lang`: `ErrorCode` and its `From` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::error::ErrorCode`. -/
@[discriminant isize [100,101,102,103,1000,1001,1002,1500,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015,2016,2017,2018,2019,2020,2021,2022,2023,2500,2501,2502,2503,2504,2505,2506,3000,3001,3002,3003,3004,3005,3006,3007,3008,3009,3010,3011,3012,3013,3014,3015,3016,3017,4100,4101,5000]]
inductive anchor_lang.error.ErrorCode where
| InstructionMissing : anchor_lang.error.ErrorCode
| InstructionFallbackNotFound : anchor_lang.error.ErrorCode
| InstructionDidNotDeserialize : anchor_lang.error.ErrorCode
| InstructionDidNotSerialize : anchor_lang.error.ErrorCode
| IdlInstructionStub : anchor_lang.error.ErrorCode
| IdlInstructionInvalidProgram : anchor_lang.error.ErrorCode
| IdlAccountNotEmpty : anchor_lang.error.ErrorCode
| EventInstructionStub : anchor_lang.error.ErrorCode
| ConstraintMut : anchor_lang.error.ErrorCode
| ConstraintHasOne : anchor_lang.error.ErrorCode
| ConstraintSigner : anchor_lang.error.ErrorCode
| ConstraintRaw : anchor_lang.error.ErrorCode
| ConstraintOwner : anchor_lang.error.ErrorCode
| ConstraintRentExempt : anchor_lang.error.ErrorCode
| ConstraintSeeds : anchor_lang.error.ErrorCode
| ConstraintExecutable : anchor_lang.error.ErrorCode
| ConstraintState : anchor_lang.error.ErrorCode
| ConstraintAssociated : anchor_lang.error.ErrorCode
| ConstraintAssociatedInit : anchor_lang.error.ErrorCode
| ConstraintClose : anchor_lang.error.ErrorCode
| ConstraintAddress : anchor_lang.error.ErrorCode
| ConstraintZero : anchor_lang.error.ErrorCode
| ConstraintTokenMint : anchor_lang.error.ErrorCode
| ConstraintTokenOwner : anchor_lang.error.ErrorCode
| ConstraintMintMintAuthority : anchor_lang.error.ErrorCode
| ConstraintMintFreezeAuthority : anchor_lang.error.ErrorCode
| ConstraintMintDecimals : anchor_lang.error.ErrorCode
| ConstraintSpace : anchor_lang.error.ErrorCode
| ConstraintAccountIsNone : anchor_lang.error.ErrorCode
| ConstraintTokenTokenProgram : anchor_lang.error.ErrorCode
| ConstraintMintTokenProgram : anchor_lang.error.ErrorCode
| ConstraintAssociatedTokenTokenProgram : anchor_lang.error.ErrorCode
| RequireViolated : anchor_lang.error.ErrorCode
| RequireEqViolated : anchor_lang.error.ErrorCode
| RequireKeysEqViolated : anchor_lang.error.ErrorCode
| RequireNeqViolated : anchor_lang.error.ErrorCode
| RequireKeysNeqViolated : anchor_lang.error.ErrorCode
| RequireGtViolated : anchor_lang.error.ErrorCode
| RequireGteViolated : anchor_lang.error.ErrorCode
| AccountDiscriminatorAlreadySet : anchor_lang.error.ErrorCode
| AccountDiscriminatorNotFound : anchor_lang.error.ErrorCode
| AccountDiscriminatorMismatch : anchor_lang.error.ErrorCode
| AccountDidNotDeserialize : anchor_lang.error.ErrorCode
| AccountDidNotSerialize : anchor_lang.error.ErrorCode
| AccountNotEnoughKeys : anchor_lang.error.ErrorCode
| AccountNotMutable : anchor_lang.error.ErrorCode
| AccountOwnedByWrongProgram : anchor_lang.error.ErrorCode
| InvalidProgramId : anchor_lang.error.ErrorCode
| InvalidProgramExecutable : anchor_lang.error.ErrorCode
| AccountNotSigner : anchor_lang.error.ErrorCode
| AccountNotSystemOwned : anchor_lang.error.ErrorCode
| AccountNotInitialized : anchor_lang.error.ErrorCode
| AccountNotProgramData : anchor_lang.error.ErrorCode
| AccountNotAssociatedTokenAccount : anchor_lang.error.ErrorCode
| AccountSysvarMismatch : anchor_lang.error.ErrorCode
| AccountReallocExceedsLimit : anchor_lang.error.ErrorCode
| AccountDuplicateReallocs : anchor_lang.error.ErrorCode
| DeclaredProgramIdMismatch : anchor_lang.error.ErrorCode
| TryingToInitPayerAsProgramAccount : anchor_lang.error.ErrorCode
| Deprecated : anchor_lang.error.ErrorCode

/-- `<u32 as From<ErrorCode>>::from`: the code of `e`. -/
@[simp, step_simps]
def U32.Insts.CoreConvertFromErrorCode.from (e : anchor_lang.error.ErrorCode) : Result Std.U32 :=
  .ok (IScalar.hcast .U32 (Discriminant.read_discriminant e))

/-- `<Error as From<ErrorCode>>::from`. The error name and message are empty.
To prove the value of `error_code_number`, unfold `Discriminant.read_discriminant`
and `anchor_lang.error.ErrorCode.read_discriminant` with `simp`, then close the
cast with `scalar_tac`. -/
@[simp, step_simps]
def anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from
    (e : anchor_lang.error.ErrorCode) : Result anchor_lang.error.Error :=
  .ok (.ofCode (IScalar.hcast .U32 (Discriminant.read_discriminant e)))
