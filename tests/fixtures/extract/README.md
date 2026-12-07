# Extraction fixture

A Solana crate that translates with the translate setup of lusterna and `lusterna/extract.sh` alone, without changes by an agent. Its extraction builds with `lake build` once the two files in `lean/` are in `Extraction/`. A failure then comes from Charon, Aeneas, the Rust nightly of Charon or LusternaLib, not from an agent.

The extraction or its build fails when:

- Charon or Aeneas reject the arguments in the generated `extract.sh`, or fail on the code of the crate.
- The Rust nightly of Charon cannot build the crate, its dependencies or the Lusterna stubs.
- Aeneas writes the Lean modules under other names than the ones that the `lakefile.toml` of the translate setup lists.
- A module of LusternaLib does not build against the Aeneas Lean library or Solanalib. Both files in `lean/` import all of LusternaLib, so this holds for every module of LusternaLib, not only for the models that the crate uses.
- `Funs.lean` uses a name of a `fixed`, `uint` or `Pubkey` item that LusternaLib does not define. This checks only the items that the modules of the crate use.

## Modules

Each module uses one crate that Lusterna stubs or makes opaque:

- `src/fixed_stub.rs`: `U68F60` of the `fixed` stub, modelled in `LusternaLib.Fixed`.
- `src/uint_stub.rs`: `U256` of `construct_uint!` of the `uint` stub, modelled in `LusternaLib.Uint`.
- `src/pubkey_model.rs`: `solana_program::pubkey::Pubkey`, which lusterna makes opaque, modelled in `LusternaLib.SolanaProgram.Pubkey`.

The stub `fixed-macro-impl` has no module, because its `fixed!` does not expand in the Charon build.

`src/panics.rs` panics with `panic!`, `assert!` and `Option::unwrap` and `Option::expect`, with and without a formatted message.

## Lean files

`lean/FunsExternal.lean` and `lean/TypesExternal.lean` take the place of the files that the translate agent writes in `Extraction/`. Both import LusternaLib. `FunsExternal.lean` also declares four axioms copied from the `FunsExternal_Template.lean` that Aeneas writes: `hash` of `Hash` for `[T; N]` and for `u64`, and `fmt` of `Debug` and `Display` for `U256`. `construct_uint!` gives `U256` these impls, and no library models them.

If `lake build` fails in `FunsExternal.lean` after an Aeneas update, copy these four axioms again from the new template. If it fails on an unknown `fixed`, `uint` or `Pubkey` name in `Funs.lean`, LusternaLib does not match the names that Aeneas gives.
