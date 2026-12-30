# Lusterna Architecture and Flow

Lusterna is a formal verification tool that combines AI coding agents with the [Charon](https://github.com/AeneasVerif/charon)/[Aeneas](https://github.com/AeneasVerif/aeneas) Rust-to-Lean translation toolchain and [Lean 4](https://lean-lang.org/). Given a Rust crate (especially a Solana program) and an optional natural-language specification, Lusterna extracts a pure functional Lean 4 model of the verification scope, formalizes properties as Lean theorems, proves or refutes them, and renders an audit report detailing verdicts and trust assumptions.

---

## 1. High-Level Architecture

Lusterna is organized around a Rust CLI orchestrator (`src/`) backed by three supporting Lean/Rust packages in the repository and two pinned git-submodule toolchains (`deps/`).

```mermaid
flowchart TB
    User["User / CLI<br/>lusterna run | continue | reset"] --> Main["CLI & Prechecks<br/>src/main.rs, src/precheck.rs, src/config.rs"]
    Main --> Pipeline["Pipeline Orchestrator<br/>src/pipeline.rs"]

    subgraph Execution["Stage Execution Engine"]
        StageExec["StageExec State Machine<br/>src/stage/exec.rs"]
        Agent["Agent / Session / ClaudeCode<br/>src/agent/mod.rs, src/agent/claude.rs"]
        StageExec --> Agent
    end

    Pipeline --> StageExec

    subgraph Stages["Pipeline Stages (src/stage/)"]
        Infer["1. Infer"]
        PreTranslate["2. PreTranslate"]
        Translate["3. Translate"]
        Formalize["4. Formalize"]
        Prove["5. Prove"]
        Report["Report Renderer (MiniJinja)"]
    end

    Pipeline --> Report
    StageExec -. executes .-> Stages

    subgraph Support["Supporting Packages & Toolchains"]
        Stubs["lusterna-stubs/<br/>Cargo stub crates (Solana)"]
        Aeneas["deps/aeneas/<br/>Charon + Aeneas"]
        SolanaLib["deps/solanalib/<br/>Lean Solana library"]
        LusternaLib["lusterna-lib/<br/>LusternaLib (Lean models & RefMut linter)"]
        LusternaSpec["lusterna-spec/<br/>LusternaSpec (@[lusterna], fspec, Spec.check)"]
    end

    Translate --> Stubs
    Translate --> Aeneas
    Translate --> LusternaLib
    Translate --> SolanaLib
    Formalize --> LusternaSpec
    Prove --> LusternaSpec
    Prove --> LusternaLib
```

### Repository Component Map

| Path | Role |
| --- | --- |
| `src/main.rs` | CLI entrypoint (`run`, `continue`, `reset`), `PATH` setup for bundled `aeneas`/`charon`, auth confirmation. |
| `src/config.rs` | CLI/global configuration (`Config`), path resolution, platform detection (`Generic` vs. `Solana`), Aeneas version check. |
| `src/precheck.rs` | Startup dependency checks, clean-worktree enforcement, and `reset` safety analysis (`lost_by_reset`). |
| `src/spec.rs` | Input specification (`Spec`) parsed from `lusterna.json`. |
| `src/pipeline.rs` | 7-step pipeline orchestrator, `RunState` persistence, `Submissions` storage, git commits, `resume`, and `reset`. |
| `src/stage/mod.rs` | `Stage` trait, shared skills (`invariants`, `induction`), and sandboxed `lean_agent_options`. |
| `src/stage/exec.rs` | Generic `StageExec` state machine (`Attempt → Gate → Judge → Done`), budget/retry accounting, structured output schemas. |
| `src/agent/` | `Agent` trait, `Session` lifecycle, and `ClaudeCode` subprocess backend (`src/agent/claude.rs`). |
| `src/stage/{infer,pre_translate,translate,formalize,prove}/` | Concrete `Stage` implementations, prompt/briefing/skill resources (`res/`), and deterministic gates (`gate.rs`). |
| `src/stage/report/` | MiniJinja report renderer (`mod.rs`, `view.rs`, `templates/`). |
| `src/utils/` | Subprocess wrappers for `git`, `cargo`, `lake`/`lean`, `Lusterna.Spec.check` (`spec_check.rs`), and Markdown formatting. |
| `lusterna-stubs/` | Stub crates (`fixed`, `fixed-macro-impl`, `uint`) registered in `stubs.toml` to replace crates during Charon extraction on Solana. |
| `lusterna-lib/` | `LusternaLib` Lean 4 package providing models for opaque Rust/Solana/Anchor items and the `RefMut` dropped-write linter. |
| `lusterna-spec/` | `LusternaSpec` Lean 4 package providing `@[lusterna]`, `fspec`, `#step_skip`, and the `Lusterna.Spec.check` theorem/axiom checker. |
| `deps/aeneas/` & `deps/solanalib/` | Pinned git submodules for Charon/Aeneas and Solanalib. `build.rs` embeds both Lusterna's commit and Aeneas's rev at compile time. |

---

## 2. Startup, Prechecks, and Platform Detection

When `lusterna` starts (`src/main.rs`):

1. **Toolchain `PATH` setup**: Prepends `<repo>/deps/aeneas/bin` and `<repo>/deps/aeneas/charon/bin` to `PATH` (paths are baked in via `CARGO_MANIFEST_DIR`).
2. **Logging**: Initializes `src/log.rs`, which writes filtered logs to stderr (`RUST_LOG`, default `info`) and buffers all levels (`Trace` and above) until `log::open_file` opens `lusterna/.internal/lusterna_<command>_<timestamp>.logs`.
3. **Billing check**: For `run` and `continue`, checks `claude auth status`. If not logged into a first-party `claude.ai` subscription, warns that execution is billed per token and requires confirmation (or `--yes`).
4. **Dependency precheck** (`precheck::check_dependencies`):
   - Verifies `git`, `cargo`, `charon`, `aeneas`, `lake`, and `claude` are on `PATH` (plus `bwrap` and `socat` on Linux for the Claude Code sandbox).
   - Verifies `aeneas -version` matches the `HEAD` commit of `deps/aeneas`.
   - Resolves `crate_root` (requires `--crate-root` if the Cargo workspace has multiple members), `lean_toolchain` (read from `deps/aeneas/backends/lean/lean-toolchain`), and `Platform`.
5. **Clean worktree check** (`precheck::check_clean_worktree`, `run` only): Ensures the git repo has no uncommitted changes other than the spec file. With `--allow-dirty`, commits existing changes as `"Lusterna: uncommitted changes"`.

### Platform Detection (`Platform::Generic` vs. `Platform::Solana`)

`Config::get_platform()` inspects the workspace `Cargo.lock` for a package named `solana-program`. Platform selection adapts multiple stages:

| Concern | `Platform::Generic` | `Platform::Solana` |
| --- | --- | --- |
| **Infer skills & rules** | General rules only | Adds `defi-property-classes` & `solana-property-classes` skills; excludes instruction handlers taking `AccountInfo`/account types; treats failed instructions as no-ops. |
| **Charon build** | Standard workspace lockfile copy | Adds `--sysroot default` and Cargo `--config patch.crates-io.<crate>.path=...` for every crate in `lusterna-stubs/stubs.toml`. |
| **Default `--opaque` patterns** | `default-opaque.txt` (formatting, `Error`, `ToString`, `size_of`, `type_name`) | Adds `solana-opaque.txt` (`Pubkey`, PDAs, ATA, `AccountLoader`) plus replaced stub crates (`fixed`, `uint`). |
| **Lean dependencies** | `aeneas`, `lusternaSpec` | Adds `solanalib`, `lusternaLib`, and generates `Extraction/Lusterna.lean` with `LusternaLib.OverflowSettings`. |
| **Translate skills** | `aeneas-recipes` | Adds `solana-translate`. |
| **Induction helper & caller rules** | Only non-exported crate functions can be helpers / have caller preconditions. | `pub`/exported functions can also be helpers / have caller preconditions (external callers can only invoke Solana instructions). |
| **Prove `System` assumptions** | Disallowed (rejected by Prove gate) | Allowed for Solana runtime guarantees. |

---

## 3. End-to-End Pipeline Flow

`Pipeline::run` (`src/pipeline.rs`) executes up to seven ordered `PipelineStep`s. Every step that runs records its starting commit, executes, commits all repository changes as `Lusterna <lusterna@agent>`, and persists `lusterna/.internal/run.json`.

```mermaid
flowchart LR
    Start(["lusterna run / continue"]) --> S1{"1. Infer<br/>(if spec.infer)"}
    S1 -- yes --> S1Run["InferStage<br/>→ submissions/infer.json<br/>updates spec properties & entrypoints"]
    S1 -- no --> S2
    S1Run --> S2

    S2["2. WriteSpec<br/>writes lusterna/lusterna.json<br/>& lusterna/properties.json"] --> S3{"3. PreTranslate<br/>(if cargo build fails<br/>or unfinished)"}

    S3 -- needed --> S3Run["PreTranslateStage<br/>→ submissions/pretranslate.json"]
    S3 -- builds ok --> S4
    S3Run --> S4

    S4["4. Translate<br/>TranslateStage<br/>→ lusterna/lean/Extraction/<br/>→ submissions/translate.json"] --> S5{"5. Formalize<br/>(if properties non-empty)"}

    S5 -- yes --> S5Run["FormalizeStage<br/>→ lusterna/lean/Spec/<br/>→ submissions/formalize.json"]
    S5 -- empty --> S7
    S5Run --> S6["6. Prove<br/>ProveStage<br/>→ proofs in lusterna/lean/Spec/<br/>→ submissions/prove.json"]

    S6 --> S7["7. Report (always runs)<br/>renders lusterna/report.md"]
    S7 --> Done(["close_state → Done"])
```

- **Partial runs (`--stop-after <step>`)**: Stops executing stages after the chosen step, still renders `lusterna/report.md`, and leaves `finished: false` (unless stopped at/after `Prove`) so `lusterna continue` can pick up later.
- **No entrypoints**: If `spec.entrypoints` is still empty when `Translate` begins, the pipeline fails with `PipelineError::NoEntrypoints`.
- **Target crate output layout (`<crate_root>/lusterna/`)**:
  - `lusterna.json`, `properties.json` — resolved spec and properties.
  - `extract.sh`, `extract-args.sh`, `rustc` — Charon/Aeneas extraction harness.
  - `lean/` — generated Lean 4 project (`lakefile.toml`, `lean-toolchain`, `Extraction/`, `Spec/`).
  - `submissions/` — JSON submissions (`infer.json`, `pretranslate.json`, `translate.json`, `formalize.json`, `prove.json`).
  - `report.md` — final Markdown verification report.
  - `.gitignore` — ignores `/lean/.lake/`, `/extraction.llbc`, `/charon/`, and `/.internal/` so transient artifacts and internal state stay out of git commits.

---

## 4. Stage Architecture and Execution State Machine

Each of the five agent-driven stages implements the `Stage` trait (`src/stage/mod.rs`):

- `setup(input) -> Result<Self, SetupError>`: Deterministic mechanical checks and workspace scaffolding before any LLM runs.
- `briefing()` & `base_prompt()`: System instructions and initial task prompt.
- `skills()`: Domain-specific `SKILL.md` bundles mounted into the agent session as `lusterna:<name>`.
- `agent_options(cfg)`: Allowed/disallowed tools, environment variables, and sandbox toggle.
- `gate_check(submission) -> Result<Option<GateFailure>, GateExecutionError>`: Deterministic verification of the agent's work. `GateFailure` is recoverable feedback returned to the agent via `feedback_prompt`; `GateExecutionError` aborts the stage.
- `judge_prompt(submission) -> Option<String>`: Prompt for an independent adversarial review agent.

### `StageExec` State Machine (`src/stage/exec.rs`)

`StageExec<S, A>` drives a stage through four serializable phases (`Attempt`, `Gate`, `Judge`, `Done`), invoking a persistence callback after every transition to save `lusterna/.internal/<stage>.state.json` and `run.json`.

```mermaid
stateDiagram-v2
    [*] --> Attempt: setup() + base_prompt()

    Attempt --> Gate: Ok(Submission), attempts += 1
    Attempt --> Blocked: Err(Blocker)
    Attempt --> Error: BudgetExhausted / AgentError

    Gate --> Judge: gate_check() == None
    Gate --> Attempt: Some(GateFailure) - retry with feedback_prompt()
    Gate --> Error: MaxRetries / BudgetExhausted / GateExecutionError

    Judge --> Done: verdict.defects empty (or no judge)
    Judge --> Attempt: defects found - retry with defects_feedback_prompt()
    Judge --> Error: MaxRetries / BudgetExhausted / AgentError

    Done --> [*]: return Submission
    Blocked --> [*]
    Error --> [*]
```

### Worker & Judge Session Design

- **Persistent worker session**: All retries within a stage resume the same `worker_session` (`claude --resume <session_id>`), preserving the agent's working context while feeding back gate errors or judge defects. Every feedback prompt appends: *"In your submission, list every change that you made since the start of the stage."*
- **Persistent judge session**: After the first judge invocation, subsequent rounds resume the same `judge_session` with `RECHECK_PROMPT` instead of spawning a fresh judge. This prevents worker-judge non-convergence on large codebases (where fresh judges repeatedly discover unrelated benign nits) and ensures the judge explicitly checks that previously reported defects were fixed without introducing regressions.
- **Structured outputs**: Both worker (`AgentResult<S::Submission, S::Blocker>`) and judge (`Verdict { defects }`) use `schemars` to generate Draft-07 JSON Schemas passed to `claude --json-schema`.
- **Budget accounting**: `worker_cost + judge_cost` is checked against `--stage-max-budget` (default `$50`), passing the remaining budget to `--max-budget-usd` on each invocation. Attempts are capped by `--stage-max-attempts` (default `5`, reset to `0` if deserialized on `continue`).

---

## 5. Agent Runtime, Skills, and Sandboxing

`src/agent/mod.rs` defines the `Agent` trait and stateful `Session<A>` wrapper; `src/agent/claude.rs` implements the `ClaudeCode` backend (currently the only backend, with `MockAgent` for unit tests):

- **Subprocess protocol**: Spawns `claude -p` in `workspace_root`, pipes the prompt on stdin, streams JSON events (`--output-format stream-json --verbose`), summarizes assistant text and tool calls to the logger (skipping subagent events), and extracts `structured_output` and aggregated `modelUsage` from the final `result` event.
- **Empty structured-output recovery**: If Claude exits without `structured_output` (`AgentError::NoStructuredOutput`), `Session` automatically resumes the session up to 5 times with *"You stopped without submitting your structured output. Submit it now."*
- **Skill injection**: If a stage defines skills, `ClaudeCode` creates a temporary directory with `.claude-plugin/plugin.json` (`{"name": "lusterna"}`) and `skills/<name>/SKILL.md`, adds `"Skill"` to `--allowedTools`, and passes `--plugin-dir`.
- **Tool and sandbox boundaries**:
  - **Host stages (`Infer`, `PreTranslate`, `Translate`)**: Run directly on the host with `--permission-mode dontAsk`, allowed tools `Bash, Edit, Write, Read, Glob, Grep, TodoWrite` (plus `Skill`), and `ScheduleWakeup` disallowed. `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1` is always set.
  - **Sandboxed Lean stages (`Formalize`, `Prove`)**: Use `lean_agent_options` (`src/stage/mod.rs`), which enables Claude Code's OS sandbox (`--settings` with `sandbox.enabled: true`, `failIfUnavailable: true`, `allowUnsandboxedCommands: false`, `blockWritesOutsideWorkingDirectories: true`), mounts an ephemeral `/tmp/lusterna-*` scratch directory via `--add-dir` / `CLAUDE_CODE_TMPDIR`, blocks network access, sets `BASH_DEFAULT_TIMEOUT_MS` / `BASH_MAX_TIMEOUT_MS` to `--command-timeout` minutes (default 20), and disallows `Bash(lean *)` and `Bash(lake env *)` so Lean only runs through `lake build` (where `lakefile.toml` enforces `moreLeanArgs = ["--memory=8192"]`).

---

## 6. Stage-by-Stage Flow

### Stage 1: `Infer` (`src/stage/infer/`)

Runs only when `spec.infer == true`.

- **Goal**: Derive new `Rule` and `Invariant` properties (up to `infer_max_properties`), optionally refine unlocked given properties, and choose minimal Charon `entrypoints` covering the verification scope using the code and a design document (`design_doc` or one discovered in the repo).
- **Setup**: None (infallible).
- **Skills**: On Solana, `defi-property-classes` and `solana-property-classes`.
- **Gate (`infer/gate.rs`)**:
  1. No duplicate property `id`s.
  2. Every `locked: true` input property appears unchanged, and no other property is marked `locked: true`.
  3. No duplicate titles (unless both are locked).
  4. Every unlocked `Rule` names at least one function in `fns`.
  5. Number of new properties does not exceed `infer_max_properties`.
  6. All given entrypoints are preserved; at least one entrypoint exists; all new entrypoints start with `crate::`; no new entrypoint is nested inside another entrypoint.
- **Judge**: Audits property clarity, coverage, relevance, and (on Solana) rejects entrypoints referencing account types or natspecs describing failed-call side effects.
- **Effect on pipeline**: Replaces `spec.properties` and `spec.entrypoints` in memory for all subsequent steps and writes `lusterna/submissions/infer.json`.

### Stage 2: `PreTranslate` (`src/stage/pre_translate/`)

Runs only if `cargo build` fails on the host (or if an earlier `PreTranslate` stage was interrupted before completing its gate/judge).

- **Goal**: Make the crate compile on the host without altering what it computes on its target (e.g., gating Solana-only syscalls/size assertions or patching dependencies).
- **Setup**: Records `base_commit` (`HEAD`).
- **Skills**: `solana-host-build`.
- **Gate (`pre_translate/mod.rs`)**:
  1. Only `.rs` files, `Cargo.lock`, and the `[patch]` table of the workspace `Cargo.toml` may differ from `base_commit`.
  2. `cargo build` on the crate manifest succeeds.
- **Judge**: Reviews the git diff against `base_commit` and the agent's reported `changes` to ensure target semantics are preserved.

### Stage 3: `Translate` (`src/stage/translate/`)

- **Goal**: Extract a clean, compiling Lean 4 model of the code reachable from `entrypoints` into `lusterna/lean/Extraction/`.
- **Setup (`translate/setup.rs`)**:
  1. Verifies `charon` and `aeneas` are on `PATH`, validates workspace/crate membership, and runs `cargo build`.
  2. Adds an empty `lusterna = []` Cargo feature to the crate's `Cargo.toml`.
  3. Writes `lusterna/extract.sh`, `lusterna/extract-args.sh` (if absent), and `lusterna/rustc` (a wrapper that strips `-nightly` from `rustc -V`/`-vV` so dependency build scripts take stable code paths under Charon's pinned nightly).
  4. Initializes `lusterna/lean/` (`lakefile.toml`, `lean-toolchain`, `lake update`), and on Solana generates `Extraction/Lusterna.lean` importing stub Lean modules and declaring `LusternaLib.OverflowSettings`.
  5. Commits the setup scaffold as `"lusterna: set up translation"` (`setup_commit`).
- **Extraction script flow (`extract.sh`)**:
  1. Sources `lusterna/extract-args.sh` (the agent's extension point for `EXTRA_CHARON_ARGS`, `EXTRA_CARGO_ARGS`, `EXTRA_AENEAS_ARGS`).
  2. Copies the workspace `Cargo.lock` to `lusterna/charon/Cargo.lock` and uses `-Zlockfile-path` so Charon builds (and Solana stub patches) never dirty the workspace lockfile.
  3. Runs `charon cargo --preset=aeneas ... --dest-file lusterna/extraction.llbc -- --release --features lusterna ...`.
  4. Runs `aeneas -backend lean -split-files -subdir Extraction -dest lusterna/lean lusterna/extraction.llbc`.
- **Agent work & skills**: Uses `aeneas-recipes` (and `solana-translate` on Solana) to rewrite unsupported Rust constructs behind `#[cfg(feature = "lusterna")]` / `#[cfg(not(feature = "lusterna"))]` (placing helpers and equivalence tests in `src/lusterna/`), provide Lean definitions in `Extraction/TypesExternal.lean` and `Extraction/FunsExternal.lean` for Aeneas's `*_Template.lean` axioms, or return `TranslateBlocker::MissingStubItem` if a crate in `lusterna-stubs` lacks an item.
- **Gate (`translate/gate.rs`)**:
  1. No file tracked at `setup_commit` was deleted.
  2. `lusterna/extract.sh` is unchanged since `setup_commit`.
  3. `lusterna/extract.sh` exits 0.
  4. For each `TypesExternal_Template.lean` / `FunsExternal_Template.lean`, the corresponding `<Module>.lean` exists and contains no `sorry` or `admit`.
  5. `lake build` succeeds in `lusterna/lean/`.
  6. `cargo build` (without `--features lusterna`) succeeds.
  7. `cargo test lusterna::` passes within 10 minutes, and runs at least one test whenever `src/` uses `feature = "lusterna"`.
- **Judge**: Audits Rust rewrites, equivalence tests, `extract-args.sh` changes, manual Lean definitions, and kept axioms against `setup_commit`.

### Stage 4: `Formalize` (`src/stage/formalize/`)

Runs only when `spec.properties` is non-empty.

- **Goal**: Express each property as `@[lusterna id "title"]`-labelled Lean theorems under `lusterna/lean/Spec/` with `sorry` proofs, and determine the induction basis (`base_cases`, `steps`, `unmodelled_steps`, `helpers`) for every struct that has an `Invariant` property. Properties that cannot be formalized are marked `Skipped` (`MissingTranslation`, `IllStated`, or `Other`).
- **Setup**: Checks `lean_root` has a clean git worktree, loads `lusterna/properties.json`, and creates `lusterna/lean/Spec/`.
- **Skills**: `aeneas-specs`, `aeneas-models`, `induction`, `invariants`. Runs in the Lean sandbox (`lean_agent_options`).
- **Gate (`formalize/gate.rs`)**:
  1. Only files under `Spec/` differ from `HEAD`.
  2. `submission.property_status` covers every property ID in `properties.json` and no unknown IDs.
  3. `lake build Spec` succeeds.
  4. Runs `Lusterna.Spec.check` (`axioms := false`) via `src/utils/spec_check.rs`:
     - No labelled theorem has a structural `Issue` (`NotATriple`, `IgnoresResult`, `CanFail`, `Vacuous`).
     - Labels match the submission: every label belongs to a `Formalized` property, carries its exact title, lives in the reported file/module, and matches the reported theorem list.
     - Every formalized `Invariant` has an entry in `submission.induction` for its struct, and every function in `base_cases` and `steps` is directly called in the triple of a labelled theorem of that property.
- **Judge**: Reviews semantic faithfulness of Lean statements against natural-language properties, validity of `Skipped` reasons, induction completeness (including checking no `_lusterna` replacements or `_loop` functions leak into induction lists), and declared exceptions.

### Stage 5: `Prove` (`src/stage/prove/`)

Runs only when `spec.properties` is non-empty.

- **Goal**: Prove every formalized theorem in `Spec/` without `sorry` or new axioms, or classify it accurately as:
  - `Proven` — proven as stated.
  - `ProvenWithAssumptions` — proven after adding justified hypotheses under `-- Additional assumptions`, each tagged with an `AssumptionPurpose`: `StateInvariant` (referencing a formalized invariant property or a newly added and proven `additional_invariants` entry), `External`, `Natspec`, `CallerPrecondition`, `System` (Solana only), or `Reasonable`.
  - `Refuted` — false; includes a detailed Rust-level counterexample (`reason` and report `summary`).
  - `Open` — neither proven nor refuted.
  - `Exception` — invariant step explicitly excepted by the natspec.
  - `DroppedWrite` — unprovable reliably because a `core.cell.RefMut` write is dropped by the translation.
- **Setup**: Checks `lean_root` has a clean git worktree.
- **Skills**: `aeneas-tactics`, `induction`, `invariants`. Runs in the Lean sandbox (`lean_agent_options`).
- **Gate (`prove/gate.rs`)**:
  1. Only files under `Spec/` differ from `HEAD`.
  2. `lake build Spec` succeeds.
  3. Every struct in `additional_invariants` has an induction in either the input `induction` or `additional_inductions`, and `additional_inductions` does not override structs from the formalize stage.
  4. On `Platform::Generic`, no theorem uses `AssumptionPurpose::System`.
  5. Runs `Lusterna.Spec.check` (`axioms := true`) via `src/utils/spec_check.rs`:
     - Every `StateInvariant` assumption references an existing formalized invariant property or key of `additional_invariants`.
     - Every theorem named anywhere in the submission exists under `Spec/`.
     - Every theorem claimed proven (`Proven`, `ProvenWithAssumptions`, or any theorem belonging to an invariant referenced by a `StateInvariant` assumption) has zero unproven axioms (`sorryAx` or axioms declared in `Spec/`).
     - Every labelled theorem, every theorem of an `additional_invariants` entry, and every unproven theorem has an explicit status in `submission.theorems`.
     - Every theorem claimed proven whose proof depends on `LusternaLib.refMutWriteDropped` has an explanation in `submission.dropped_writes`.
- **Judge**: Audits added assumptions (verifying justifications and ensuring original statements were not weakened illegitimately), refutations (checking counterexamples against the Rust code), open/exception/dropped-write classifications, `dropped_writes` justifications, and any added invariants/inductions.

---

## 7. Lean Verification Infrastructure & Stubs

### `lusterna-stubs` (`lusterna-stubs/`)

Certain Solana ecosystem crates (notably `fixed`, `fixed-macro-impl`, and `uint`) use macros or low-level Rust patterns that Charon/Aeneas cannot translate directly. `lusterna-stubs/stubs.toml` maps each crate to:
- A local stub crate patched into Cargo during Charon extraction (`--config patch.crates-io.<crate>.path=...`), using an isolated `lusterna/charon/Cargo.lock`.
- A corresponding Lean module in `LusternaLib` (e.g., `LusternaLib.Fixed`, `LusternaLib.Uint`), which Lusterna marks `--opaque` in Charon and re-exports from `Extraction/Lusterna.lean`.
- Optional `overflow_settings = true`, causing `src/stage/translate/stubs.rs` to inspect `[profile.release]` in the workspace `Cargo.toml` and emit a matching `LusternaLib.OverflowSettings` instance (`overflowChecks`, `debugAssertions`) in `Extraction/Lusterna.lean`.

### `LusternaLib` (`lusterna-lib/`)

Provides hand-crafted Lean 4 models with Aeneas-compatible names for items Aeneas leaves opaque in Solana crates:
- `LusternaLib.Core`: `Ref`, `RefMut`, `Option`, `Result`, integer/misc methods missing from Aeneas's stdlib.
- `LusternaLib.Fixed`, `LusternaLib.Uint`: Fixed-point (`U68F60`) and wide-integer models parameterized by `OverflowSettings`.
- `LusternaLib.SolanaProgram.Pubkey` & `LusternaLib.AnchorLang.AccountLoader`.

**Interior Mutability / Dropped-Write Taint Tracking**:
Aeneas translates `&self` methods without returning an updated `self`, so writes through a `core::cell::RefMut` (such as `AccountLoader::load_mut`) are dropped in the Lean model. To prevent unsound proofs from silently succeeding on dropped writes:
1. `core.cell.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut` (`Core/Cell.lean`) references a marker axiom `LusternaLib.refMutWriteDropped : True`.
2. `Core/CellLinter.lean` registers an enabled-by-default Lean linter (`linter.lusterna.refMutWrite`) that warns whenever a theorem transitively depends on `LusternaLib.refMutWriteDropped`.
3. `Lusterna.Spec.check` inspects `collectAxioms` for `LusternaLib.refMutWriteDropped` and emits `dropsWrites: true`, which the Prove gate forces the agent either to explain (`dropped_writes`) or mark `DroppedWrite` (`Unprovable` in the report).

### `LusternaSpec` (`lusterna-spec/`)

Provides the specification primitives and mechanical checker used by `Formalize` and `Prove`:
- **`@[lusterna id "title"]` (`Attr.lean`)**: Parametric Lean attribute linking a theorem to a property ID and title.
- **`fspec` (`FSpec.lean`)**: Weakest-precondition triple `m ⦃ r => post r ⦄fail` that holds whenever `m` returns `r` satisfying `post r`, panics, or diverges. Registered with Aeneas's `step` tactic via `#register_spec_info`.
- **`#step_skip` (`StepSkip.lean`)**: Command that generates `@[step]` lemmas (`f ... ⦃ _ => True ⦄fail`) so `step` can skip irrelevant helper calls.
- **`Lusterna.Spec.check` (`Check.lean`)**: Invoked via a temporary driver file through `lake env lean` (`src/utils/spec_check.rs`). Emits one JSON line per theorem across all `Spec.*` modules containing:
  - Label metadata (`id`, `title`), declaring `module`, and the head constant (`function`) of the triple.
  - Statement-shape issues (`NotATriple`, `IgnoresResult`, `CanFail` — unfolding non-trusted predicates up to depth 256 to catch `Result _` subterms inside postconditions — and `Vacuous`).
  - When `axioms := true`: `axioms` (filtered to `sorryAx` and axioms declared inside `Spec/` modules, which also catches `native_decide`) and `dropsWrites`.

---

## 8. Report Generation and Trust Model

`src/stage/report/` transforms stage submissions into `ReportView` (`view.rs`) and renders `lusterna/report.md` using MiniJinja templates (`templates/`).

### Verdict Rollup

Each property's overall status is the worst status among its non-`Exception` theorems (ordered from best to worst in `PropertyStatusView`):

`Proven` → `Proven*` (`ProvenWithAssumptions`) → `Open` → `Unprovable` (`DroppedWrite`) → `Refuted` (plus `Skipped` if unformalized, or `Not run` if `Prove` did not run).

### Trust Assumptions Surfaced by the Report

Lean's kernel guarantees that every `Proven` / `Proven*` theorem has a complete proof over the extracted model with no `sorry` and no axioms introduced under `Spec/`. Everything outside Lean's kernel is explicitly surfaced in `lusterna/report.md` for human review:
1. **Formalization fidelity**: Whether Lean theorem statements accurately capture the natural-language properties.
2. **Pre-translate & Translate Rust changes**: Build fixes and `#[cfg(feature = "lusterna")]` rewrites (mitigated by equivalence tests and judge review).
3. **Manual Lean definitions & kept axioms**: Definitions in `TypesExternal.lean` / `FunsExternal.lean`, opaque items, and `LusternaLib` models.
4. **Induction completeness**: Whether `base_cases`, `steps`, `helpers`, and `unmodelled_steps` cover all ways a struct can be created or mutated.
5. **Additional assumptions & dropped writes**: Every hypothesis added during `Prove` (with its purpose and justification) and any proof touching `LusternaLib.refMutWriteDropped`.

---

## 9. State Persistence, `continue`, and `reset`

Lusterna stores run metadata in `lusterna/.internal/` (excluded from git via `lusterna/.gitignore`):

- **`run.json` (`RunState`)**: Stores the `Spec`, `spec_path`, starting `commit`, `next` `PipelineStep`, last recorded `head`, per-step `StepCommits { before, after }`, and `finished` flag.
- **`<stage>.state.json` (`StageExec`)**: Stores the serialized stage struct, worker and judge `Session`s (including Claude session IDs and cumulative costs), and current `Phase`.

### Continuing a Run (`lusterna continue`)

1. Loads `run.json` and any existing submission JSON files from `lusterna/submissions/`.
2. Verifies the run is not `finished`, that git `HEAD` equals the saved `head`, and that submissions exist for all steps strictly before `next`.
3. Re-enters `Pipeline::run()` at `next`. If `<stage>.state.json` exists for the current stage, `StageExec::load` restores it:
   - If interrupted during `Attempt` with a known worker `session_id`, marks the worker session as `started` so Claude resumes the existing session with the same prompt.
   - If interrupted during `Judge` before the judge session started, allocates a fresh judge session ID to avoid colliding with a partial session.
4. CLI options (such as `--model`, `--effort`, or a higher `--stage-max-budget`) are read fresh from the `continue` command line while preserving prior spent costs.

### Resetting a Stage (`lusterna reset <stage> [--full] [--force]`)

Allows re-running `pre-translate`, `translate`, `formalize`, or `prove` (even after a run finished):

1. **Safety check (`precheck::lost_by_reset`)**: Inspects commits in `<step.before>..HEAD` whose author email is not `lusterna@agent`, plus uncommitted files (ignoring uncommitted work of an unfinished step). Refuses to proceed without `--force` and user confirmation if external work would be deleted.
2. **Without `--full`** (incremental retry):
   - Calls `StageExec::restart` on `<stage>.state.json` first (creating fresh worker/judge sessions with zeroed costs and appending `EARLIER_ATTEMPT` to the base prompt so the new agent inspects and continues from the uncommitted work tree).
   - Hard-resets to `step.after` (dropping later stages), then mixed-resets to `step.before` (leaving the target stage's edits uncommitted in the working tree) and deletes its submission file.
3. **With `--full`** (clean retry):
   - Hard-resets and cleans the repository back to `step.before`, re-writes `lusterna/.gitignore`, and deletes `<stage>.state.json` so the stage re-runs from `Stage::setup`.
4. Deletes state files for all later steps, sets `next = step` and `finished = false`, and saves `run.json` ready for `lusterna continue`.
