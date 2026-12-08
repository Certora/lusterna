import Extraction.Funs
import LusternaSpec

/-!
Shared definitions of the two invariants of `state::Vault`: solvency
(property 1) and "no assets without shares" (property 3). Used by
`Spec.VaultIsSolvent` and `Spec.NoAssetsWithoutShares`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.VaultInvariants

/-- A vault never has more shares than assets. -/
def Solvent (v : state.Vault) : Prop :=
  v.shares.val ≤ v.assets.val

/-- A vault without shares has no assets. -/
def NoAssetsWithoutShares (v : state.Vault) : Prop :=
  v.shares.val = 0 → v.assets.val = 0

end Spec.VaultInvariants
