---
name: aeneas-bump-check
description: After `just bump-aeneas`, check every agent prompt of Lusterna and the `@[step]` theorems of LusternaLib against the new Aeneas, Charon and Lean, and report what the bump made false. Use when asked to check prompts, recipes or skills after an Aeneas update, or for the LLM check of an Aeneas bump.
argument-hint: "[base revision, default: merge base with main]"
---

# Check prompts after an Aeneas bump

`just test` and `just extraction-test` cover what a build can show: LusternaLib and LusternaSpec build against the new Aeneas library, and the arguments that translate setup passes to Charon and Aeneas still work on `tests/fixtures/extract`. This skill covers the rest: statements in the agent prompts about Aeneas, Charon and Lean that no build checks.

Do not edit any file until the user has seen the findings. Do not run `lake`, `cargo`, `charon`, `aeneas` or `just`: when a claim can only be checked by a run, write the check into the scratchpad and give the user the command.

## 1. Find the revisions

Base: the argument, or `git merge-base HEAD main`.

- Aeneas: `git diff <base> -- deps/aeneas` prints the old and the new submodule commit.
- Charon: the last line of `deps/aeneas/charon-pin`, at the old and at the new Aeneas commit.
- Lean: `deps/aeneas/backends/lean/lean-toolchain`, at the old and at the new Aeneas commit.

If the old and new Aeneas commits are equal, say so and stop.

## 2. Review what changed upstream

Read `git -C deps/aeneas log --oneline <old>..<new>` and the diff of the areas below. Note each change that a prompt or LusternaLib could depend on:

- Aeneas command-line options: `deps/aeneas/src/Main.ml`.
- Charon options and the name pattern syntax: `deps/aeneas/charon/charon/src/options.rs` and `deps/aeneas/charon/charon/src/name_matcher/`, diffed between the old and new Charon pin.
- Standard library items that Aeneas models: `deps/aeneas/src/extract/ExtractBuiltinLean.ml` and `deps/aeneas/backends/lean/Aeneas/Std/`.
- Names and shapes of the generated Lean: `deps/aeneas/tests/lean/`.
- Tactics, attributes, notation and `@[step]` theorems: `deps/aeneas/backends/lean/Aeneas/` and `deps/aeneas/documentation/`.
- A new `@[step]` theorem in Aeneas for an item that LusternaLib also gives a `@[step]` theorem: `step` tries the most recently declared theorem first, so the two can shadow each other.

## 3. Check the prompts

The prompts are every file under `src/stage/*/res/` and `src/stage/res/`, plus the `to_feedback_prompt` strings in the gates. List them with `ls`; do not work from a list kept elsewhere. In a prompt, `{aeneas_root}` stands for `deps/aeneas`.

Start one subagent per group of stages that share Aeneas topics: the translation stages, the formalization and inference stages with the shared `src/stage/res/`, and the prove stage. Give each the brief below, filled in with the revisions, its files, and the upstream changes from step 2 that concern its files.

> Check these Lusterna agent prompt files against the current checkouts: `<files>`. Aeneas went from `<old>` to `<new>` (checkout `deps/aeneas`, Lean library `deps/aeneas/backends/lean`, docs `deps/aeneas/documentation`, generated Lean in `deps/aeneas/tests/lean`). Charon went from `<old pin>` to `<new pin>` (checkout `deps/aeneas/charon`). Lean is `<toolchain>`. Upstream changes that may concern these files: `<changes>`.
>
> For every statement about Aeneas, Charon, Lean or Mathlib, check whether it is true of the current checkouts: options, name patterns, what is translated or declared as an axiom, generated names, quoted error messages, supported constructs, modelled standard library items, tactics and their options, attributes, lemma names, notation and Lean snippets. Use evidence from the source, the docs and the generated test output. You may run the shell commands that the prompts quote against `deps/aeneas`. Do not run `lake`, `cargo`, `charon`, `aeneas` or `just`, and do not edit any file.
>
> Report each finding as: file:line, the quoted claim, the verdict (false since this bump, false before this bump, or cannot be checked without a run; `git -C deps/aeneas show <old>:<path>` shows a file before the bump), the evidence as path:line, and a corrected wording. Also report statements that this bump made newly relevant, for example a construct a prompt says Aeneas rejects that it now supports. Skip style. If a file has no findings, say so.

## 4. Verify the findings

Check every finding yourself against the cited evidence before reporting it. Drop findings whose evidence does not hold. For a finding about LusternaLib shadowing, read both theorems.

For a claim that only a run can settle, decide how to settle it:

- If `tests/fixtures/extract` can show it deterministically, propose a module for the fixture. The test must fail exactly when the claim stops holding.
- Otherwise write a crate and a script into the scratchpad that run Charon and Aeneas once on it, writing only into the scratchpad, and give the user the command. Make the script compare each case with a baseline, so that a pattern that matches nothing does not pass for a result.

## 5. Report

Group the findings:

1. Broken by this bump, in the prompts or in LusternaLib: fix these on the bump branch, one batch per finding.
2. Cannot be checked without a run: the check proposed in step 4 for each.
3. False before this bump: list them separately; they do not belong on the bump branch.

For each finding give the prompt file and line, what is wrong, the evidence and the corrected wording. Say which prompt files have no findings. After the user approves fixes and they are made, run the `prompt-review` skill on them.
