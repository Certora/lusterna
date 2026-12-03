# Lusterna Example: ToyVault

The directory [`toyvault/`](toyvault/) contains ToyVault, a tokenized vault for Solana written with Anchor. Users deposit assets into the vault for shares and redeem shares for assets. An admin can add rewards to the vault and slash it. Its [README](toyvault/README.md) describes the program.
The goal of this example is to use Lusterna to formally verify that the vault implementation is "correct".

The example can be followed along, assuming Lusterna is [installed](../README.md#installation). The whole Lusterna run on ToyVault requires around 20 to 30 minutes and consumes about $5 to $10 in tokens.

## Writing the Spec

Before Lusterna can verify anything, we have to state what "correctness" means.
We do so in an informal spec, the file `lusterna.json`, which determines what Lusterna verifies.
For ToyVault, we use the following `lusterna.json`:

```jsonc
{
  "properties": [
    {
      "id": 1,
      "kind": {"Invariant": {"struct": "state::Vault"}},
      "title": "Vault is solvent",
      "natspec": "A vault never has more shares than assets.",
      "locked": true
    },
    {
      "id": 2,
      "kind": {"Rule": {"fns": ["state::Vault::deposit", "state::Vault::redeem"]}},
      "title": "No dilution",
      "natspec": "If deposit or redeem succeeds on a solvent vault, the assets per share do not decrease: assets_before * shares_after <= assets_after * shares_before.",
      "locked": true
    },
    {
      "id": 3,
      "kind": {"Rule": {"fns": ["state::Vault::redeem"]}},
      "title": "Shares can always be redeemed",
      "natspec": "On a solvent vault, redeem(shares) succeeds for every amount of shares up to the shares of the vault.",
      "locked": true
    }
  ],
  "infer": true,
  "infer_max_properties": 2
}
```

The field `properties` lists the properties that Lusterna must formally verify. It is optional, since Lusterna can infer properties on its own. When the relevant properties are known beforehand, as they are for a vault, we recommend stating them explicitly.

Each property has an `id`, a `title`, a statement in natural language (`natspec`) and one of two kinds:

- `Rule`: a functional correctness property of the functions listed in `fns`. Lusterna formalizes it as Hoare triples over these functions.
- `Invariant`: a state invariant over the fields of `struct`. Lusterna proves it by induction, with a base case for each function that creates a value of the struct and an induction step for each function that changes one.

Our spec states three properties that every vault should satisfy: the vault is solvent, deposits and redemptions do not dilute existing shares, and holders can always redeem their shares.

We also set `"infer": true`, which instructs Lusterna to search for additional properties. With `infer` set, Lusterna also refines the given properties, and `"locked": true` keeps each of ours as written. Finally, `"infer_max_properties": 2` limits the inference to the two additional properties whose violation would cause the most harm.

## Running Lusterna

Running Lusterna requires saving the above `lusterna.json` in the crate root ([`toyvault/`](toyvault/)) and invoking

```sh
RUST_LOG=info lusterna run
```

The `RUST_LOG` part is optional, but without it, Lusterna is quiet.

Lusterna executes its stages in sequence and commits the result of each stage to the git repository of the crate.
Since running Lusterna modifies the crate and adds files to it, we keep the initial state of ToyVault in `toyvault/` and the state after the run in [`toyvault_lusterna/`](toyvault_lusterna/). The following sections refer to the files of the latter.

> [!NOTE]
> An interrupted run is resumed with `lusterna continue`, which proceeds from the step at which the run stopped. If a stage exhausts its budget (which should not happen on ToyVault), the run is continued with a higher `--stage-max-budget <USD>`.

### Stages

#### Infer

In the infer stage, an agent reads the code of ToyVault and the design documents in the repository, here the README of the crate. It returns the properties and the entrypoints of the run. Our properties are locked, so the agent keeps them as written, and it adds two properties:

```jsonc
{
  "id": 4,
  "kind": {"Rule": {"fns": ["state::Vault::deposit", "state::Vault::redeem"]}},
  "title": "Returned amounts match the vault totals",
  "natspec": "If `Vault::deposit(address, assets)` succeeds and returns `minted`, then the vault's `assets` field increased by exactly `assets`, its `shares` field increased by exactly `minted`, and its `admin`, `blocked` and `num_blocked` fields are unchanged. If `Vault::redeem(shares)` succeeds and returns `paid`, then the vault's `shares` field decreased by exactly `shares`, its `assets` field decreased by exactly `paid`, and its `admin`, `blocked` and `num_blocked` fields are unchanged. (The caller credits the returned `minted` shares to a position and debits redeemed shares from it, so any difference makes the positions disagree with the vault's totals.)",
  "locked": false
},
{
  "id": 5,
  "kind": {"Rule": {"fns": ["state::Vault::block", "state::Vault::deposit"]}},
  "title": "Blocked addresses cannot deposit",
  "natspec": "If `Vault::block(address)` succeeds on a vault, then afterwards `Vault::deposit(a, assets)` on that vault fails, for every `assets`, when `a` is `address` or `a` is any address for which `Vault::is_blocked(a)` was true before the call to `block`. `block` also leaves the vault's `admin`, `shares` and `assets` fields unchanged.",
  "locked": false
}
```

"Returned amounts match the vault totals" ties the amounts that `deposit` and `redeem` return, which the handlers credit to and debit from a position, to the changes of the vault's totals. "Blocked addresses cannot deposit" covers the blocklist, which our spec leaves out.

An entrypoint is a pattern that names a function or a module of the crate, and the code reachable from the entrypoints forms the verification scope. The agent chooses the module `crate::operations`, which holds the methods of `Vault` that the properties are about.

Lusterna writes the result of the stage to `lusterna/submissions/infer.json`, and the resulting spec to `lusterna/lusterna.json` and `lusterna/properties.json`.

The infer stage is nondeterministic: another run on the same crate and spec can infer different properties and choose different entrypoints.

#### Translate

The translate stage extracts a model of the code in the verification scope. [Charon](https://github.com/AeneasVerif/charon) extracts the Rust code into an intermediate representation, and [Aeneas](https://github.com/AeneasVerif/aeneas) translates that into a pure functional model in Lean 4. Before the agent starts, Lusterna sets up the translation: the script `lusterna/extract.sh`, which runs Charon and Aeneas, a Lean project in `lusterna/lean/`, and an empty Cargo feature `lusterna`.

Aeneas supports a subset of Rust. Where it fails on the code, the agent replaces the code with an equivalent version that Aeneas supports. In ToyVault, `Vault::is_blocked` searches the blocklist with an iterator adaptor chain and a closure, a construct that Aeneas does not translate:

```rust
pub fn is_blocked(&self, address: Pubkey) -> bool {
    self.blocked
        .iter()
        .take(self.num_blocked as usize)
        .filter(|blocked| **blocked == address)
        .count()
        > 0
}
```

The agent keeps the original function under `#[cfg(not(feature = "lusterna"))]` and adds a replacement under `#[cfg(feature = "lusterna")]`, which `extract.sh` enables:

```rust
#[cfg(feature = "lusterna")]
pub fn is_blocked(&self, address: Pubkey) -> bool {
    lusterna::is_blocked_lusterna(self, address)
}

// src/lusterna/operations.rs
pub(crate) fn is_blocked_lusterna(vault: &Vault, address: Pubkey) -> bool {
    let n = vault.num_blocked as usize;
    let mut count: usize = 0;
    let mut i: usize = 0;
    while i < n && i < MAX_BLOCKED {
        if vault.blocked[i] == address {
            count += 1;
        }
        i += 1;
    }
    count > 0
}
```

The replacement counts the matching entries among the first `num_blocked` with a `while` loop over an index, which Aeneas translates.

This is the only change to the Rust code of ToyVault.

Lusterna cannot prove that the replacement is equivalent to the original. Instead, the agent adds tests in `src/lusterna/operations.rs` that call both functions on random inputs, generated with the `proptest` crate, and compare the results. Lusterna accepts the stage only if

- these tests pass,
- the crate builds without the feature `lusterna`, and
- the extracted Lean model builds.

Aeneas keeps some function bodies out of the translation and declares them as axioms, for example the items from dependencies. The agent replaces the axioms with Lean definitions of what they compute. For ToyVault, the Lean library `LusternaLib` of Lusterna already defines `Pubkey` and the conversion from `u128` to `u64`, Charon translates two Anchor error items, and the agent defines `Pubkey::clone`. Only the formatting of error messages remains opaque.

The model of ToyVault is in `lusterna/lean/Extraction/`: `Types.lean` and `Funs.lean` from Aeneas, and `TypesExternal.lean` and `FunsExternal.lean` with the definitions of the agent. Lusterna writes the result of the stage, including each change to the Rust code with its reason and test, to `lusterna/submissions/translate.json`.

#### Formalize and Prove

The formalize stage states each property as Lean theorems about the model, with the proofs left as `sorry`. Each theorem is a Hoare triple over a translated function. For "Shares can always be redeemed":

```lean
@[lusterna 3 "Shares can always be redeemed"]
theorem redeem_succeeds (v : state.Vault) (shares : U64)
    (h_solvent : Solvent v) (h_shares : shares.val ≤ v.shares.val) :
    operations.Vault.redeem v shares ⦃ (res, _) =>
      match res with
      | .Ok _ => True
      | .Err _ => False ⦄ := by
  sorry
```

For the invariant "Vault is solvent", `Vault::new` is the base case, and each method that changes the vault is an induction step. Lusterna writes the theorems to `lusterna/lean/Spec/`.

The prove stage then replaces each `sorry` with a proof that Lean checks, or refutes the theorem with a counterexample.

## Reading the Report

Lusterna summarizes the run in `lusterna/report.md`. For ToyVault, the report gives these verdicts:

| Property | Verdict |
| --- | --- |
| Vault is solvent | Proven |
| No dilution | Proven |
| Shares can always be redeemed | Refuted |
| Returned amounts match the vault totals | Proven |
| Blocked addresses cannot deposit | Proven |

The refutation means that the property does not hold for the code. Usually, either the property is stated wrongly or the protocol has a bug. For each refutation, Lusterna gives a counterexample stated in terms of the Rust code.
In our case, the counterexample shows that the protocol has a bug: if the admin adds rewards to a vault without shares, the vault ends up with assets but no shares, and redeeming then fails with a division by zero.

A proven property holds under the trust assumptions that the report lists: chiefly, that each theorem faithfully states its property, that each rewrite of the Rust code is equivalent to the original, and that the Lean definitions of the agent model the dependency items correctly.
