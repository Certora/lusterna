---
name: solana-translate
description: Known problems and fixes for the translation of a Solana program with Charon and Aeneas. Use when the crate depends on `solana-program`, `anchor-lang` or another Solana crate.
---

# Solana programs

## Known problems

Each entry is a fix that worked once. When the condition of an entry holds, apply the entry.

- Before the first run, add a separate `--target-dir` to `EXTRA_CARGO_ARGS` in `lusterna/extract-args.sh`. Without it, the build output of `cargo build` conflicts with the Charon build.
- Do not replace the Anchor `AccountLoader`, `Ref`, `RefMut` or `Pubkey`. Do not change the Rust code that uses them. Only the fixes below for `?` and a live `RefMut` can change it. The fix for a `&dyn Trait` parameter in the skill `lusterna:aeneas-recipes` can also change it. The Lean project requires the library `LusternaLib` in `{lusterna_lib_root}`. Read its modules before you add an `--include` or write a definition. `{lusterna_lib_root}/LusternaLib.lean` lists them. Do not add an `--include` for an item that it defines, and do not define the item again.

  Setup wrote `TypesExternal.lean` and `FunsExternal.lean` with `public import LusternaLib`. When you add the declarations of the templates, leave out the axioms of the items that `LusternaLib` defines. Then define `AccountLoader.load`, `AccountLoader.load_mut` and `key` of the `Key` impl. Use `load`, `loadMut` and `key` in `LusternaLib.AnchorLang.AccountLoader`. The module doc of `{lusterna_lib_root}/LusternaLib/AnchorLang/AccountLoader.lean` shows how.
- Do not replace the types of these crates: {replaced_crates}. `extract.sh` builds the crate with stubs of them. Their items are opaque, except some types that Aeneas translates. `LusternaLib` defines the Lean models of the opaque items. `lusterna/lean/Extraction/Lusterna.lean` imports the models and gives the models that need them the overflow settings of the release profile of the crate. Do not edit it. These entries replace the entries for the same crates in the skill `lusterna:aeneas-recipes`.
  - `TypesExternal.lean` and `FunsExternal.lean` also import `Extraction.Lusterna`. For an opaque function that takes or returns one of the translated types, the Lean model is not in `LusternaLib`: setup wrote it into a module in `lusterna/lean/Glue/`, and `FunsExternal.lean` imports each of these modules. Do not edit these modules, and keep the imports that setup wrote. Also leave out the axioms of the items that these modules define.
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
- If Aeneas fails with "Unreachable" on a function that compares a reference field of an `AccountInfo` with `==` or `!=`, for example `account.owner == program_id`, and then passes the account to a function, compare the values behind the references. Aeneas gives the function that takes the account as the source of the error. Keep the original statement under `#[cfg(not(feature = "lusterna"))]`, and add the statement with `*account.owner == *program_id` under `#[cfg(feature = "lusterna")]`. For `!=`, write `!(*account.owner == *program_id)`. If the comparison is inside a larger expression, first move it into a new `let` in both versions. Change nothing else in the statement. This rewrite needs no equivalence test.
- Aeneas translates a method that takes `&self` as a function that cannot change `self`. So the Lean code loses every write through the `RefMut` of `load_mut`, or of a crate method that wraps it. In `notes` of your submission, list every entrypoint that reaches `load_mut`, or a crate method that wraps it. These entrypoints write through a loader. Two loaders can be the same account. Also list each function that writes through one loader and then reads through another loader of the same account type.
