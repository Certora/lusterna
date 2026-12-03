import Extraction.Funs
import LusternaSpec

/-!
# Glue lemmas for the `?` operator and the error paths of `toyvault`

`@[simp]` equations for `branch` on `Ok`/`Err`, a `⦄fail` theorem for
`from_residual` (it always returns `Err`), and `#step_skip` for the functions
that build an Anchor error, whose results no proof needs. Used by every proof
under `Spec/`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.Lemmas

@[step]
theorem branch_Ok.fspec {T E : Type} (v : T) :
    core.result.Result.Insts.CoreOpsTry.branch (T := T) (E := E) (.Ok v)
      ⦃ cf => cf = .Continue v ⦄fail := by
  simp [core.result.Result.Insts.CoreOpsTry.branch]

@[step]
theorem branch_Err.fspec {T E : Type} (e : E) :
    core.result.Result.Insts.CoreOpsTry.branch (T := T) (E := E) (.Err e)
      ⦃ cf => cf = .Break (.Err e) ⦄fail := by
  simp [core.result.Result.Insts.CoreOpsTry.branch]

@[step]
theorem ok_or_some.fspec {T E : Type} (v : T) (e : E) :
    core.option.Option.ok_or (some v) e ⦃ r => r = .Ok v ⦄fail := by
  simp

@[step]
theorem ok_or_none.fspec {T E : Type} (e : E) :
    core.option.Option.ok_or (none : Option T) e ⦃ r => r = .Err e ⦄fail := by
  simp

@[step]
theorem map_err_Ok.fspec {T E F O : Type} (f : core.ops.function.FnOnce O E F) (v : T) (o : O) :
    core.result.Result.map_err f (.Ok v) o ⦃ r => r = .Ok v ⦄fail := by
  simp

@[step]
theorem map_err_Err.fspec {T E F O : Type} (f : core.ops.function.FnOnce O E F) (e : E) (o : O) :
    core.result.Result.map_err (T := T) f (.Err e) o ⦃ r => ∃ e', r = .Err e' ⦄fail := by
  simp only [core.result.Result.map_err_err]
  cases h : f.call_once o e <;> simp

@[step]
theorem from_residual.fspec (T : Type) {E F : Type} (inst : core.convert.From F E)
    (r : core.result.Result Never E) :
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual T inst r
      ⦃ x => ∃ e, x = .Err e ⦄fail := by
  cases r with
  | Ok x => cases x
  | Err e =>
    simp only [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual]
    cases inst.from e <;> simp

end Spec.Lemmas

#step_skip toyvault.error.VaultError.name toyvault.U32.Insts.CoreConvertFromVaultError.from
  alloc.string.ToString.Blanket.to_string
  toyvault.anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from
