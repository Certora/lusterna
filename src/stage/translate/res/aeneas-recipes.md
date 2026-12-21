---
name: aeneas-recipes
description: Rewrites for Rust constructs that Charon or Aeneas cannot translate, and known problems with their fixes. Also shows how to find out whether Aeneas has a Lean model for a standard library item. Use when Charon or Aeneas fails or crashes, or when Aeneas declares an item as an axiom.
---

# Aeneas recipes

## Find out whether Aeneas models a standard library item

If a standard library item is in the builtin registry of Aeneas, Aeneas has a Lean model for it. Aeneas declares every other item that the entrypoints reach as an `axiom`, except an enum or a struct whose fields are all public: Charon translates those in full. The registry is in the Aeneas checkout at `{aeneas_root}`:

- `src/extract/ExtractBuiltin.ml` and `src/extract/ExtractBuiltinLean.ml` list the registered Rust paths as string literals, for example `"core::option::Option"`. A method of an impl block has the block in braces, for example `"core::option::{core::option::Option<@T>}::ok_or"`.
- `src/extract/ExtractBuiltinLean.ml` gives the Lean name of each registered item.

For example, this command shows whether Aeneas models `Option::ok_or`:

```sh
grep -rn '::ok_or"' {aeneas_root}/src/extract/ExtractBuiltin*.ml
```

To see the constructs that Aeneas rejects, run `grep -rn 'not supported\|unsupported' {aeneas_root}/src --include='*.ml' --exclude-dir=_build`.

## Pattern names

In every pattern, `crate` stands for the crate that Charon builds, so a pattern for an item of the crate can start with `crate::`. A pattern for an item of another crate uses the real name of that crate, for example `core::fmt::Formatter`.

The `rust_fun` attribute above an `axiom` gives the Rust name of the item. Charon fails to parse an impl block in braces that contains `@` or a lifetime, such as `{core::iter::traits::iterator::Iterator<core::slice::iter::Iter<'a, @T>, &'a @T>}`. To use the name as a pattern, replace each impl block in braces with `_`. For example, the pattern for `core::num::{u64}::abs_diff` is `core::num::_::abs_diff`.

Write an array type in a pattern as `Array<_, _>` and a slice type as `Slice<_>`. Patterns cannot contain tuple types such as `(_, _)`. For such a pattern, Charon prints `failed to parse pattern` and the run fails. Write the Lean definitions of these items by hand.

## Rewrites

Each rewrite must behave exactly like the original for every input.

- `Option` and `Result` combinators that Aeneas does not model: use a `match`. For example, replace `o.map_or(d, f)` with `match o { Some(v) => f(v), None => d }`.
- Iterator chains with an adaptor or consumer that Aeneas does not model: use a `while` loop over an index that writes to a mutable local. For example, replace `v.iter().map(g).sum()` with a loop that adds `g(&v[i])` to an accumulator.
- Early `return`, `break` or `continue` inside a loop: use one exit. Keep the result in a mutable local. Add a flag to the loop condition (`while i < n && !done`). Set the flag where the original leaves the loop.
- `&dyn Trait`: make the function generic (`fn f<T: Trait>(x: &T)`) or use the concrete type.
- Function pointers and globals of function type: use a generic type parameter or a direct call.
- Closure parameters with a higher-ranked bound, such as `f: impl Fn(&T) -> bool`, when Aeneas fails with "found an occurrence of a lifetime constraint relating": write a function without the closure parameter that runs the code of the closure in place.
- `str` methods that take a pattern, such as `trim_end_matches`: use a `while` loop over `as_bytes()`.
- `BTreeMap` or `HashMap`: use a `Vec<(K, V)>`. `get` scans for the key. If the key exists, `insert` updates its entry. Otherwise, `insert` pushes a new entry. If the code depends on the iteration order, do not use this rewrite.

## Replacements of types from dependencies

Implement the operations of the replacement that the entrypoints reach. If the entrypoints reach a trait impl such as a serialization trait, give the replacement its own body for it. For `Display` and `Debug`, see the briefing. Do not call the original type from the replacement, for example `Original::from_bits(self.0).fmt(f)`, because that brings the original type back into the translation.

## Known problems

Each entry is a fix that worked once. Apply an entry only when its condition holds.

- The `fixed` crate does not translate. Replace the types of `fixed` that the crate uses, with only the functions that the entrypoints reach.
- Charon can panic with "stack depth limit exceeded" at a closure that uses `TryFromPrimitiveError`. Then the entrypoints reach an enum that derives a `num_enum` trait such as `TryFromPrimitive`. Find that enum in the Charon trace before the panic. Replace its derive with a hand-written `TryFrom` impl, then run again. The hand-written impl must not use `TryFromPrimitive` or `TryFromPrimitiveError`, because Charon panics on these too. Give it an error type of the crate. Do not replace the derive on enums that the entrypoints do not reach.
- If Aeneas fails on a type that the macro `construct_uint!` of the `uint` crate defines, such as `U256`, copy the macro into the crate and rewrite only the parts that fail.
- If Aeneas crashes while it inlines `{promoted_const}` items, add `--inline-anon-consts` to `EXTRA_CHARON_ARGS` in `lusterna/extract-args.sh`.
- If Charon panics with "stack depth limit exceeded", find the item in its trace output. If that item has an iterator chain with closures, replace the chain with a loop.
- If Aeneas fails with "Early returns inside of loops are not supported yet" or "Returns inside of nested loops are not supported yet", move the loop unchanged into its own function. Replace that function with a recursive one that handles one element per call and returns the same error at the same element. Do not copy the function that contains the loop. It stays unchanged, except that it calls the new function where the loop was. If the loop is in one branch of an `if` or `match`, this rule also holds.
- If Aeneas fails with "Unreachable" or "Internal error" after `?` on a `Result` whose `Ok` value holds a borrow, such as `Result<&mut T, E>` or `Result<(&T, usize), E>`, replace the `?` with `match r { Ok(v) => v, Err(e) => return Err(From::from(e)) }`. If Aeneas still fails, replace the function that returns the `Result` with one that returns an index or a plain value.
- If Aeneas fails to join the branches of an `if` or `match` because a borrow stays open in one branch, end the borrow before the branch. Copy the value, or move the code that uses the borrow into a helper that returns plain values.
- If Aeneas fails with "Function pointers are not supported yet", the code calls a function pointer: apply the rewrite above. If it fails with "Dynamic trait method calls are not supported yet", the code calls a method through a `&dyn Trait` parameter. Under the feature, make the function generic with one type parameter for each `&dyn Trait` parameter, for example `repay: &R, withdraw: &W` with `R: Trait, W: Trait`. Callers then compile unchanged. Test the generic version against the original, also with two arguments that are the same value.
- If Aeneas fails on a function item passed as an `Fn` value, pass a closure that calls it.
- An `Iterator` instance in `Funs.lean` can have fields that the Lean model of the trait does not have. If `lake build` fails on these fields, add `-filter-trait-methods` to `EXTRA_AENEAS_ARGS` in `lusterna/extract-args.sh`.
- If `lake build` fails on the `Iterator` instance for `&mut I`, the code passes `&mut it` to a function that takes an `I: Iterator` by value. Under the feature, add a version of that function that takes `it: &mut I`, and call it at those call sites.
- If `lake build` fails with "Type mismatch" at `<Type>.Insts.BorshDeBorshDeserialize.deserialize_reader`, between sort `Type` and sort `Type u_1`, then `<Type>` has a type parameter and its hand-written impl of `BorshDeserialize` does not define `deserialize`. Add the default body of `deserialize` from the trait to the impl:

  ```rust
  #[cfg(feature = "lusterna")]
  fn deserialize(buf: &mut &[u8]) -> std::io::Result<Self> {
      Self::deserialize_reader(&mut *buf)
  }
  ```

  Change nothing else in the impl. This rewrite needs no equivalence test.
- If `lake build` fails where a local variable or a parameter has the same name as a module, rename the variable. For example, Lean reads `market.ops.f` as a field of a parameter named `market`.
