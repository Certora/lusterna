//! Runs translate setup on each `stub_*` fixture in `tests/fixtures`, without
//! agents, checks it with `cargo check` against the stubs that setup copied,
//! then runs `extract.sh` and builds the extraction.

mod common;

use std::{fs, path::Path, process::Command};

use common::{build, extract, setup_fixture};

#[test]
fn stub_solana_program() {
    stub_fixture("stub_solana_program");
}

/// Tests the fixture `name`.
fn stub_fixture(name: &str) {
    let fixture = setup_fixture(name);
    check_against_stubs(&fixture.crate_root);
    extract(&fixture);
    build(&fixture);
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
