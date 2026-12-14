# Stubbing

Lusterna by default replaces some dependencies of the targeted crate with a stub implementation. Stubs are necessary for dependencies that Charon or Aeneas fail on, but that cannot be made fully opaque (e.g. because the translation of types fails).

At runtime, during the *Translate* (and only there), Lusterna swaps the original dependency out for the stub using a cargo patch. Therefore, a stub has two requirements:

- The crate name and the version (declare in the stubs Cargo.toml) must align the crate name and version declared as the dependency.
- The stub must have the same public interface, including module hierarchy, as the original crate.

A stub must not be complete (i.e. some functions or types might be missing) but then Lusterna will fail on a crate with a stubbed dependency that uses the missing item.

By default, all items of a stub are kept opaque during translation. Stubs can themselves implement logic, but it is preferred to instead provide Lean models of the stubbed crate directly (see below in [Lean Models](#lean-models)).
If the stub itself must implement a functions that should survives translation, it must be made transparent (see [Stub Declaration](#stub-declarations)).
Note that either way, a stub can introduce unsoundness into the whole system. If a stub implements logic or supplies a lean model that is inconsistent with stubbed dependency, any theorem about that item will inherit this inconsistency.

Lusterna currently has stubs for

- `solana_program`: reason why its stubbed
- `fixed`: reason why its stubbed
- `uint`: reason why its stubbed

## Stub Declarations

Stubs must live this directory (one crate per stub) and must additionally be declared in [`stubs.toml`](stubs.toml), otherwise Lusterna will not find and apply it at runtime. The declaration

## Lean Models

### Supplying Glue Code

## Testing Stubs
