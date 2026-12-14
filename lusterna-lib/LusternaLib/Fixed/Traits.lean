module
public import LusternaLib.Fixed.Model

/-!
# `fixed::traits::{ToFixed, FromFixed}`

The traits of the `fixed` stub of `lusterna-stubs`, with the names and the
fields Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std Result

/-- `fixed::traits::ToFixed`. -/
structure fixed.traits.ToFixed (Self : Type _) where
  coremarkerCopyInst : core.marker.Copy Self
  to_fixed : Self → Result fixed.types.U68F60
  checked_to_fixed : Self → Result (Option fixed.types.U68F60)

/-- `fixed::traits::FromFixed`. -/
structure fixed.traits.FromFixed (Self : Type _) where
  coremarkerCopyInst : core.marker.Copy Self
  from_fixed : fixed.types.U68F60 → Result Self
  checked_from_fixed : fixed.types.U68F60 → Result (Option Self)
  saturating_from_fixed : fixed.types.U68F60 → Result Self
