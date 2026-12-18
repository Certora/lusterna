//! Runs translate setup on each `stub_*` fixture in `tests/fixtures`, without
//! agents, checks it with `cargo check` against the stubs that setup copied,
//! then runs `extract.sh` and builds the extraction.

mod common;

use std::{
    fs,
    path::{Path, PathBuf},
    process::Command,
};

use common::{build, extract, setup_fixture};

#[test]
fn stub_solana_program() {
    stub_fixture("stub_solana_program");
}

#[test]
fn stub_solana_pubkey() {
    stub_fixture("stub_solana_pubkey");
}

#[test]
fn stub_solana_program_error() {
    stub_fixture("stub_solana_program_error");
}

#[test]
fn stub_solana_account_info() {
    stub_fixture("stub_solana_account_info");
}

#[test]
fn stub_solana_instruction() {
    stub_fixture("stub_solana_instruction");
}

#[test]
fn stub_solana_clock() {
    stub_fixture("stub_solana_clock");
}

#[test]
fn stub_solana_rent() {
    stub_fixture("stub_solana_rent");
}

#[test]
fn stub_solana_sysvar() {
    stub_fixture("stub_solana_sysvar");
}

#[test]
fn stub_solana_sdk_ids() {
    stub_fixture("stub_solana_sdk_ids");
}

#[test]
fn stub_solana_system_interface() {
    stub_fixture("stub_solana_system_interface");
}

#[test]
fn stub_solana_native_token() {
    stub_fixture("stub_solana_native_token");
}

#[test]
fn stub_solana_program_option() {
    stub_fixture("stub_solana_program_option");
}

#[test]
fn stub_spl_token() {
    stub_fixture("stub_spl_token");
}

#[test]
fn stub_spl_token_2022() {
    stub_fixture("stub_spl_token_2022");
}

#[test]
fn stub_solana_hash() {
    stub_fixture("stub_solana_hash");
}

#[test]
fn stub_solana_sha256_hasher() {
    stub_fixture("stub_solana_sha256_hasher");
}

#[test]
fn stub_solana_cpi() {
    stub_fixture("stub_solana_cpi");
}

#[test]
fn stub_solana_invoke() {
    stub_fixture("stub_solana_invoke");
}

#[test]
fn stub_solana_msg() {
    stub_fixture("stub_solana_msg");
}

#[test]
fn stub_solana_program_entrypoint() {
    stub_fixture("stub_solana_program_entrypoint");
}

#[test]
fn stub_solana_program_2() {
    stub_fixture("stub_solana_program_2");
}

#[test]
fn stub_anchor_lang() {
    stub_fixture("stub_anchor_lang");
}

#[test]
fn stub_anchor_lang_030() {
    stub_fixture("stub_anchor_lang_030");
}

#[test]
fn stub_anchor_lang_031() {
    stub_fixture("stub_anchor_lang_031");
}

#[test]
fn stub_anchor_lang_032() {
    stub_fixture("stub_anchor_lang_032");
}

#[test]
fn stub_anchor_spl_032() {
    stub_fixture("stub_anchor_spl_032");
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
    for stub in stub_dirs(&crate_root.join("lusterna/stubs")) {
        let manifest: toml_edit::DocumentMut = fs::read_to_string(stub.join("Cargo.toml"))
            .unwrap()
            .parse()
            .unwrap();
        cargo.arg("--config").arg(format!(
            "patch.crates-io.{}.path=\"{}\"",
            manifest["package"]["name"].as_str().unwrap(),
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

/// The stub crate folders under `dir`: the folders with a `Cargo.toml`, at
/// any depth.
fn stub_dirs(dir: &Path) -> Vec<PathBuf> {
    let mut dirs = Vec::new();
    for entry in fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.join("Cargo.toml").is_file() {
            dirs.push(path);
        } else if path.is_dir() {
            dirs.extend(stub_dirs(&path));
        }
    }
    dirs
}
