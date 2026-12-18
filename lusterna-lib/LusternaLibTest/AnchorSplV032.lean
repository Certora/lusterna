module
import LusternaLib
import LusternaLib.AnchorSpl.V032

/-!
# Tests of `LusternaLib.AnchorSpl.V032`

Regression tests for the Lean models of `anchor-spl` 0.32 that are not in
`LusternaLib`. They are not in `LusternaLibTest.lean`, because
`LusternaLib.AnchorSpl.V032` imports `LusternaLib.AnchorLang.V031`, which
defines the names of `LusternaLib.AnchorLang.V029`. Each `example` passes iff
the file type-checks.
-/

open Aeneas Aeneas.Std

/-- `step*` proves that `to_account_infos` of a `TransferChecked` returns its
accounts in the order of the fields. -/
example (a : anchor_spl.token.TransferChecked) :
    anchor_spl.token.TransferChecked.Insts.Anchor_langToAccountInfos.to_account_infos a
      ⦃ r => r.val = [a.from, a.mint, a.to, a.authority] ⦄ := by
  step*

/-- `to_account_metas` of a `Burn` returns one meta per account, with the key
of the account. -/
example (a : anchor_spl.token.Burn) :
    anchor_spl.token.Burn.Insts.Anchor_langToAccountMetas.to_account_metas a none
      ⦃ r => r.val.map (·.pubkey) = [a.mint.key, a.from.key, a.authority.key] ⦄ := by
  simp [anchor_lang.system_program.accountMeta]

/-- `step*` proves that `to_account_infos` of a `token_2022::MintTo` returns
its accounts in the order of the fields. -/
example (a : anchor_spl.token_2022.MintTo) :
    anchor_spl.token_2022.MintTo.Insts.Anchor_langToAccountInfos.to_account_infos a
      ⦃ r => r.val = [a.mint, a.to, a.authority] ⦄ := by
  step*

/-- Two calls of `token_2022::transfer_checked` with the same arguments
return the same result. -/
example (ctx : anchor_lang.context.CpiContext anchor_spl.token_2022.TransferChecked)
    (amount : U64) (decimals : U8) :
    (do
      let a ← anchor_spl.token_2022.transfer_checked ctx amount decimals
      let b ← anchor_spl.token_2022.transfer_checked ctx amount decimals
      Result.ok (a = b))
      ⦃ r => r ⦄ := by
  simp

/-- Two calls of `transfer` with the same arguments return the same result. -/
example (ctx : anchor_lang.context.CpiContext anchor_spl.token.Transfer) (amount : U64) :
    (do
      let a ← anchor_spl.token.transfer ctx amount
      let b ← anchor_spl.token.transfer ctx amount
      Result.ok (a = b))
      ⦃ r => r ⦄ := by
  simp
