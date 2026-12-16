import Extraction.Funs
import LusternaSpec
import Spec.BlockedAddressCannotDepositAux

/-!
# Blocked address cannot deposit

Property 5: after a successful `block(address)`, `deposit(address, assets)` on
the resulting vault returns an error for every `assets`. The proof stage
proves this theorem.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.BlockedAddressCannotDeposit

@[lusterna 5 "Blocked address cannot deposit"]
theorem block_then_deposit_fails
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64) :
    -- Statement
    (do
      let (r, v1) ← operations.Vault.block v address
      let (d, v2) ← operations.Vault.deposit v1 address assets
      ok (r, d, v2)) ⦃ (r, d, _) =>
      match r with
      | .Ok _ =>
        (match d with
         | .Ok _ => False
         | .Err _ => True)
      | .Err _ => True ⦄fail := by
  step with Spec.BlockedAddressCannotDepositAux.block_ok_fspec as ⟨r, v1, hb⟩
  cases r with
  | Ok u =>
    step with Spec.BlockedAddressCannotDepositAux.deposit_blocked_fspec v1 address assets
      (hb u rfl)
    simp [*]
  | Err e =>
    step*
    simp

end Spec.BlockedAddressCannotDeposit
