default: lint test

make := if os() == "macos" { "gmake" } else { "make" }

setup: && setup-lean
    git submodule update --init
    # Install the OCaml packages that `deps/aeneas/src/aeneas.opam` lists
    opam install deps/aeneas/src --deps-only --yes
    {{ make }} -C deps/aeneas setup-charon
    git -C deps/aeneas/charon submodule update --init
    # Install the OCaml packages that the `.opam` files of Charon list
    opam install deps/aeneas/charon --deps-only --yes
    # `opam exec` puts `dune` of the opam switch on `PATH` for the Aeneas build
    opam exec -- {{ make }} -C deps/aeneas

# The part of `setup` that `lint`, `test` and `build` need
[private]
setup-lean:
    cd deps/aeneas/backends/lean && lake exe cache get

bump-aeneas rev:
    [ -z "$(git status --porcelain)" ] || { echo "error: commit or stash your changes before a bump" >&2; exit 1; }
    git -C deps/aeneas fetch origin
    git -C deps/aeneas checkout {{ rev }}
    git add deps/aeneas
    just setup
    cd lusterna-spec && lake update
    cd lusterna-lib &&lake update
    just test
    just extraction-test
    @echo "Next: check the agent prompts with the aeneas-bump-check skill"

bump-solanalib rev:
    [ -z "$(git status --porcelain)" ] || { echo "error: commit or stash your changes before a bump" >&2; exit 1; }
    git -C deps/solanalib fetch origin
    git -C deps/solanalib checkout {{ rev }}
    git add deps/solanalib
    cd lusterna-lib &&lake update
    just test
    just extraction-test

lint:
    cargo fmt --check
    cargo check
    cargo clippy

check-toolchains:
    #!/usr/bin/env bash
    for dir in lusterna-spec lusterna-lib; do
      if [ "$(cat $dir/lean-toolchain)" != "$(cat deps/aeneas/backends/lean/lean-toolchain)" ]; then
        echo "error: $dir/lean-toolchain must match deps/aeneas/backends/lean/lean-toolchain" >&2
        exit 1
      fi
    done

test: check-toolchains
    cargo test
    cd lusterna-spec && lake test
    cd lusterna-lib &&lake test

build:
    cd lusterna-spec && lake build
    cd lusterna-lib &&lake build
    cargo build --release

install: build
    cargo install --path . --locked

# Installs and runs `lusterna` on a copy of `tests/fixtures/demo` and checks its output
# To bill the subscription instead of an approved API key: `env -u ANTHROPIC_API_KEY just integration-test`
integration-test-run: setup install
    #!/usr/bin/env bash
    set -euo pipefail
    run_dir="$(mktemp -d)"
    trap 'echo "kept run dir: $run_dir" >&2' ERR
    cp -R tests/fixtures/demo/. "$run_dir"
    git -C "$run_dir" init -q
    git -C "$run_dir" add --all
    git -C "$run_dir" -c user.name=lusterna -c user.email=lusterna@test commit -q -m init
    RUST_LOG=debug lusterna --workspace-root "$run_dir" --stage-max-budget 4 --yes run
    just integration-check "$run_dir"
    rm -rf "$run_dir"

# Like `integration-test-run`, but stops the run after each stage and continues it
# To bill the subscription instead of an approved API key: `env -u ANTHROPIC_API_KEY just integration-test`
integration-test-continue: setup install
    #!/usr/bin/env bash
    set -euo pipefail
    run_dir="$(mktemp -d)"
    trap 'echo "kept run dir: $run_dir" >&2' ERR
    cp -R tests/fixtures/demo/. "$run_dir"
    git -C "$run_dir" init -q
    git -C "$run_dir" add --all
    git -C "$run_dir" -c user.name=lusterna -c user.email=lusterna@test commit -q -m init
    RUST_LOG=debug lusterna --workspace-root "$run_dir" --stage-max-budget 4 --yes --stop-after pre-translate run
    RUST_LOG=debug lusterna --workspace-root "$run_dir" --stage-max-budget 4 --yes --stop-after translate continue
    RUST_LOG=debug lusterna --workspace-root "$run_dir" --stage-max-budget 4 --yes --stop-after formalize continue
    RUST_LOG=debug lusterna --workspace-root "$run_dir" --stage-max-budget 4 --yes continue
    just integration-check "$run_dir"
    rm -rf "$run_dir"

# Runs translate setup and `extract.sh` on `tests/fixtures/extract`, without agents, and builds the extraction
extraction-test: setup
    PATH="{{ justfile_directory() }}/deps/aeneas/bin:{{ justfile_directory() }}/deps/aeneas/charon/bin:$PATH" cargo test --features test-extraction --test extraction -- --nocapture

# Runs translate setup on each `stub_*` fixture in `tests/fixtures`, without agents, checks it with `cargo check` against the stubs, runs `extract.sh` and builds the extraction
stubbing-test: setup
    PATH="{{ justfile_directory() }}/deps/aeneas/bin:{{ justfile_directory() }}/deps/aeneas/charon/bin:$PATH" cargo test --features test-extraction --test stubbing -- --nocapture

# Runs `integration-test-run` and `integration-test-continue`
# To bill the subscription instead of an approved API key: `env -u ANTHROPIC_API_KEY just integration-test`
integration-test: integration-test-run integration-test-continue

# Runs the integration tests on the output of an earlier `integration-test`
[private]
integration-check run_dir:
    LUSTERNA_IT_RUN_DIR="{{ run_dir }}" cargo test --features integration --test integration
