//! Runs translate setup on each `stub_*` fixture in `tests/fixtures`, without
//! agents, checks it with `cargo check` against the stubs that setup copied,
//! then runs `extract.sh`, builds the `Glue.lean` of the stub against the
//! extraction, and builds the extraction.

mod common;

use std::{fs, path::Path, process::Command};

use common::{Fixture, build, extract, setup_fixture};
use lusterna::config::AENEAS_ROOT;

#[test]
fn stub_solana_program() {
    stub_fixture("stub_solana_program", "solana-program");
}

/// Tests the fixture `name` of the stub crate `krate`.
fn stub_fixture(name: &str, krate: &str) {
    let fixture = setup_fixture(name);
    check_against_stubs(&fixture.crate_root);
    extract(&fixture);
    build_glue(&fixture, krate);
    build(&fixture);
}

/// Builds the Lean project `lusterna-stubs/<krate>/lean` with the extraction
/// of `fixture` in its `Extraction/`.
fn build_glue(fixture: &Fixture, krate: &str) {
    let lean = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("lusterna-stubs")
        .join(krate)
        .join("lean");

    // Replace the extraction of the last run
    let extraction = lean.join("Extraction");
    if extraction.exists() {
        fs::remove_dir_all(&extraction).unwrap();
    }
    fs::create_dir(&extraction).unwrap();
    for entry in fs::read_dir(fixture.lean_root.join("Extraction")).unwrap() {
        let path = entry.unwrap().path();
        if path.is_file() {
            fs::copy(&path, extraction.join(path.file_name().unwrap())).unwrap();
        }
    }

    // Use the Lean version of Aeneas, as setup does for the fixture
    fs::copy(
        Path::new(AENEAS_ROOT).join("backends/lean/lean-toolchain"),
        lean.join("lean-toolchain"),
    )
    .unwrap();
    eprintln!("running lake update and lake build in {}", lean.display());
    for args in [&["update"][..], &["build", "Glue"]] {
        assert!(
            Command::new("lake")
                .args(args)
                .current_dir(&lean)
                .status()
                .unwrap()
                .success()
        );
    }
}

fn check_against_stubs(crate_root: &Path) {
    let mut cargo = Command::new("cargo");
    cargo.arg("check").current_dir(crate_root);
    for entry in fs::read_dir(crate_root.join("lusterna/stubs")).unwrap() {
        let stub = entry.unwrap().path();
        cargo.arg("--config").arg(format!(
            "patch.crates-io.{}.path=\"{}\"",
            stub.file_name().unwrap().to_str().unwrap(),
            stub.display()
        ));
    }
    eprintln!("running cargo check");
    let output = cargo.output().unwrap();
    assert!(
        output.status.success(),
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
