---
name: solana-translate
description: Known problems and fixes for the translation of a Solana program with Charon and Aeneas. Use when the crate depends on `solana-program`, `anchor-lang` or another Solana crate.
---

# Solana programs

## Known problems

Each entry is a fix that worked once. When the condition of an entry holds, apply the entry.

- Before the first run, add a separate `--target-dir` to `EXTRA_CARGO_ARGS` in `lusterna/extract-args.sh`. Without it, the build output of `cargo build` conflicts with the Charon build.
- Aeneas cannot translate a function that takes an Anchor `Context`, by value or by reference. Before the first run, rewrite each entrypoint that takes a `Context`:
  1. Move its body, unchanged, into a new function in the same module or `impl` block, with the name of the entrypoint and the suffix `_body`. In place of `ctx`, the new function takes `accounts: &mut <accounts struct>`, and one parameter for each other field of `ctx` that the body uses, with the name and the type of the field. It takes `bumps` by reference. It takes the other parameters of the entrypoint unchanged. In the moved body, replace `ctx.accounts` with `accounts` and `ctx.<field>` with `<field>`.
  2. If the entrypoint has the attribute `#[access_control(<calls>)]`, remove the attribute. Start the new function with each of the calls, in order, as a statement `<call>?;` with `ctx.accounts` replaced by `accounts`. Anchor runs these calls before the body.
  3. The body of the entrypoint becomes one call of the new function, with `ctx.accounts`, the fields of `ctx` that it takes, and the other parameters.
  4. A function that the moved body calls and that takes `&Context` or `&mut Context` gets the same change: it takes the fields of `ctx` that it uses in place of `ctx`, and its calls pass them.
  5. In `EXTRA_CHARON_ARGS`, add `--start-from` with the path of each new function, and `--opaque` with the path of each rewritten entrypoint. The `axiom` of the entrypoint stays.

  Do not put these changes behind the feature. They need no equivalence test. List them in `rust_changes`. This entry is an exception to the rules of the briefing on entrypoints, on `--opaque` and on changes to the code that the crate builds without the feature.
- Before the first run, if the crate depends on `anchor-lang`, add `--opaque '{impl borsh::de::BorshDeserialize for _}' --opaque '{impl borsh::ser::BorshSerialize for _}'` to `EXTRA_CHARON_ARGS`. Their `axiom`s stay.
- Before the first run, in the code that the entrypoints reach, write each `==` and `!=` with a field of reference type on one side as a comparison of the referenced values, for example `*account.owner != *program_id` for `account.owner != program_id`. The `key` and `owner` fields of `AccountInfo` are references. If such a comparison comes after another branch, Aeneas fails with "Unreachable" at the next call that takes the struct. Do not put it behind the feature, and do not test it. List it in `rust_changes`. This entry is an exception to the rule of the briefing on changes to the code that the crate builds without the feature.
- Do not replace the Anchor `AccountLoader`, `Ref`, `RefMut` or `Pubkey`. Do not change the Rust code that uses them. Only the rewrite of a `Context` above and the fixes below for `?` and a live `RefMut` can change it. The fix for a `&dyn Trait` parameter in the skill `lusterna:aeneas-recipes` can also change it. The Lean project requires the library `LusternaLib` in `{lusterna_lib_root}`. Read its modules before you add an `--include` or write a definition. `{lusterna_lib_root}/LusternaLib.lean` lists them. Do not add an `--include` for an item that it defines, and do not define the item again.

  Add `public import LusternaLib` to `TypesExternal.lean` and `FunsExternal.lean`. Delete the axioms of the items that it defines. Then define `AccountLoader.load`, `AccountLoader.load_mut` and `key` of the `Key` impl. Use `load`, `loadMut` and `key` in `LusternaLib.AnchorLang.AccountLoader`. The module doc of `{lusterna_lib_root}/LusternaLib/AnchorLang/AccountLoader.lean` shows how.
- Do not replace the types of these crates: {replaced_crates}. `extract.sh` builds the crate with stubs of them, and their items are opaque. `LusternaLib` defines the Lean models of these items. `lusterna/lean/Extraction/Lusterna.lean` imports the models and gives the models that need them the overflow settings of the release profile of the crate. Do not edit it. These entries replace the entries for the same crates in the skill `lusterna:aeneas-recipes`.
  - Add `public import Extraction.Lusterna` to `TypesExternal.lean` and `FunsExternal.lean`. Delete the axioms of the items that `LusternaLib` defines.
  - Some items stay axioms, because their types name trait structures that Aeneas writes into the crate's own `Types.lean`. Define each one from the method of the trait instance that it gets. For `fixed`, these are `from_num`, `checked_from_num`, `to_num`, `checked_to_num` and `saturating_to_num` of `fixed.types.U68F60`. An example is `def fixed.types.U68F60.from_num {Src : Type} (inst : fixed.traits.ToFixed Src) (src : Src) := inst.to_fixed src`.
  - If the Charon build fails with "lusterna: `fixed!` is not available in the Charon build", the crate uses `fixed!` or a macro of `fixed_macro::types`, for example `fraction!` in `use fixed_macro::types::U68F60 as fraction`. Keep the `use` of the macro under `#[cfg(not(feature = "lusterna"))]`. In the file under `src/lusterna/` of that file, define a `macro_rules!` macro with the name of the original and the suffix `_lusterna`, with one arm for each literal that the crate passes to the macro, and add `pub(crate) use <name>_lusterna;` after it. Each arm expands to `U68F60::from_bits(<bits>)`. In the original file, add `pub(crate) use lusterna::<name>_lusterna as <name>;` under `#[cfg(feature = "lusterna")]`. Do not change the uses. Get each `<bits>` from `to_bits()` of the original expression in a test build. Add a test in the `mod tests` of the file under `src/lusterna/` that asserts, for each literal, that the original macro and the new macro give the same value.
  - A stub has only the items that its crate doc in `lusterna-stubs` lists. If the Charon build fails because the crate or a dependency uses another item, stop with the result `Err` and `missing_stub_item`. Do not work around the missing item.
- The Anchor `Error` holds a `&'static str`. Aeneas fails on `?` applied to a `Result` with such an error type and an `Ok` value that holds a borrow, with "Unreachable" or "Internal error". `lake build` fails on `?` applied to a `Result<RefMut<_>>` at `core.result.Result.Insts.CoreOpsTry.branch`. Aeneas translates the same code with a `match` instead of `?`. Before the first run, rewrite each `?` on a `Result<RefMut<_>>` or `Result<Ref<_>>`, for example `loader.get_mut()?` or `loader.get()?`. Later, rewrite each `?` that Aeneas reports on a `Result` whose `Ok` value holds a borrow, for example `Result<(&mut T, usize)>`. For each such `?`, keep the original statement under `#[cfg(not(feature = "lusterna"))]`, and add the statement with a `match` under `#[cfg(feature = "lusterna")]`:

  ```rust
  #[cfg(not(feature = "lusterna"))]
  let mut reserve = reserve.get_mut()?;
  #[cfg(feature = "lusterna")]
  let mut reserve = match reserve.get_mut() {
      Ok(v) => v,
      Err(e) => return Err(From::from(e)),
  };
  ```

  Change nothing else in the statement. If a combinator such as `map_err` comes before the `?`, the `match` replaces it too. If the `?` is inside a larger expression, first move the expression with the `?` into a new `let` in both versions. This rewrite needs no equivalence test.
- If Aeneas still fails at a `match` with "Unreachable" or with an error about joining branches after the rewrite of `?` above, the cause can be a live `RefMut` from `load_mut` or a live `Ref` from `load`. It can also come from a crate method that wraps one of them. Do not debug this in the Aeneas trace. Move the call and the code that uses the `RefMut` or `Ref` into a new function, so that it ends at the function boundary. Do this for each `RefMut` and each `Ref` that is live across a `match`, in one pass.
- Aeneas translates a method that takes `&self` as a function that cannot change `self`. So the Lean code loses every write to the data or the lamports of an account through a method of an account type that takes `&self`: through the `RefMut` of `load_mut`, `try_borrow_mut_data`, `try_borrow_mut_lamports` or the pinocchio `try_borrow_mut`, through the `RefCell` fields `data` and `lamports` of `AccountInfo`, and through the pinocchio `set_lamports`. The same holds for a crate method that wraps one of them. In `notes` of your submission, list every entrypoint that reaches one of them, with the methods that it reaches. Two account parameters can be the same account. Also list each function that writes to one account and then reads another account of the same type.
