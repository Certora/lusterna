module
public import Aeneas

/-!
# `core::result::Result`

Models of the methods of `Result` that the Aeneas library does not have, in
the style of `Aeneas/Std/Core/CoreResult.lean`.
-/

public section

namespace Aeneas.Std

open Result

/-- Pure model of `Result::is_err`: `true` iff the input is `Err`. -/
@[expose, rust_fun "core::result::{core::result::Result<@T, @E>}::is_err"]
def core.result.Result.is_err {T E : Type _} :
    core.result.Result T E → Std.Result Bool
  | .Ok _ => .ok false
  | .Err _ => .ok true

/-- Step spec for `Result::is_err`: returns `true` iff the input is `Err`. -/
@[step]
theorem core.result.Result.is_err.step_spec {T E : Type _}
    (r : core.result.Result T E) :
    core.result.Result.is_err r ⦃ (b : Bool) => b = !r.ok? ⦄ := by
  cases r <;> simp [is_err]

/-- Pure model of `Result::ok`: `some` of the payload of `Ok`, and `none` on
    `Err`. -/
@[expose, rust_fun "core::result::{core::result::Result<@T, @E>}::ok"]
def core.result.Result.ok {T E : Type _} :
    core.result.Result T E → Std.Result (Option T)
  | .Ok value => .ok (some value)
  | .Err _ => .ok none

@[simp]
theorem core.result.Result.ok_Ok {T E : Type _} (value : T) :
  core.result.Result.ok (.Ok value : core.result.Result T E) = .ok (some value) := rfl

@[simp]
theorem core.result.Result.ok_Err {T E : Type _} (error : E) :
  core.result.Result.ok (.Err error : core.result.Result T E) = .ok none := rfl

/-- Step spec for `Result::ok`. -/
@[step]
theorem core.result.Result.ok.step_spec {T E : Type _}
    (r : core.result.Result T E) :
    core.result.Result.ok r ⦃ (y : Option T) =>
      match r with
      | .Ok value => y = some value
      | .Err _ => y = none ⦄ := by
  cases r <;> simp

/- The `@[step]` theorems of `Result::map` in the Aeneas library, `map.spec_Ok` and
   `map.spec_Err`, apply only to an `Ok` or `Err` constructor. `map.spec` applies to any
   `Result`. -/
attribute [step] core.result.Result.map.spec

end Aeneas.Std
