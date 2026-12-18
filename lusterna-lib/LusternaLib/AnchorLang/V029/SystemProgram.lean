module
public import LusternaLib.SolanaProgram.SystemInstruction
public import LusternaLib.SolanaProgram.Program
public import LusternaLib.AnchorLang.SystemProgram
public import LusternaLib.AnchorLang.V029.Error

/-!
# `anchor_lang::system_program` of `anchor-lang` 0.29

The items of `anchor_lang::system_program` that differ in other versions of
`anchor-lang`: the CPIs into the System program.

A CPI builds its instruction with the function of
`solana_program::system_instruction` and returns the result of
`solana_program::program::invoke_signed` on it, with the signer seeds of the
`CpiContext`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `invoke_signed` on `ix`, `infos` and `signer_seeds`, with the error
converted to an `Error`. Not a Rust item: the CPIs are defined from it. -/
def anchor_lang.system_program.cpi (ix : solana_program.instruction.Instruction)
    (infos : Slice solana_program.account_info.AccountInfo)
    (signer_seeds : Slice (Slice (Slice Std.U8))) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let r ← solana_program.program.invoke_signed ix infos signer_seeds
  match r with
  | .Ok () => .ok (.Ok ())
  | .Err e => do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from e
    .ok (.Err e)

/-- `anchor_lang::system_program::allocate`. -/
@[simp, step_simps]
def anchor_lang.system_program.allocate
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Allocate)
    (space : Std.U64) : Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.allocate ctx.accounts.account_to_allocate.key space
  anchor_lang.system_program.cpi ix
    (Array.make 1#usize [ctx.accounts.account_to_allocate]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::assign`. -/
@[simp, step_simps]
def anchor_lang.system_program.assign
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Assign)
    (owner : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.assign ctx.accounts.account_to_assign.key owner
  anchor_lang.system_program.cpi ix
    (Array.make 1#usize [ctx.accounts.account_to_assign]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::create_account`. -/
@[simp, step_simps]
def anchor_lang.system_program.create_account
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.CreateAccount)
    (lamports space : Std.U64) (owner : solana_program.pubkey.Pubkey) :
    Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.create_account ctx.accounts.from.key
    ctx.accounts.to.key lamports space owner
  anchor_lang.system_program.cpi ix
    (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds

/-- `anchor_lang::system_program::transfer`. -/
@[simp, step_simps]
def anchor_lang.system_program.transfer
    (ctx : anchor_lang.context.CpiContext anchor_lang.system_program.Transfer)
    (lamports : Std.U64) : Result (core.result.Result Unit anchor_lang.error.Error) := do
  let ix ← solana_program.system_instruction.transfer ctx.accounts.from.key ctx.accounts.to.key
    lamports
  anchor_lang.system_program.cpi ix
    (Array.make 2#usize [ctx.accounts.from, ctx.accounts.to]).to_slice ctx.signer_seeds
