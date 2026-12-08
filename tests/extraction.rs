//! Runs translate setup and `extract.sh` on `tests/fixtures/extract`, without
//! agents, and builds the extraction. See `tests/fixtures/extract/README.md`.

use std::{
    fs,
    path::{Path, PathBuf},
    process::{Command, Output},
};

use lusterna::{
    config::{AENEAS_ROOT, Platform, SOLANALIB_ROOT},
    stage::translate::{DEFAULT_OPAQUE, TranslateInput, run_setup, solana_opaque, stubs},
};

/// Asserts that the command of `output` exited with 0, and shows its output
/// if not.
fn assert_success(output: &Output) {
    assert!(
        output.status.success(),
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}

#[test]
fn fixture_extracts_and_builds() {
    extract_and_build("extract");
}

fn extract_and_build(name: &str) {
    let fixture = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("tests/fixtures")
        .join(name);
    let dir = tempfile::tempdir().unwrap();
    let crate_root = dir.path().canonicalize().unwrap();

    // Copy the files of the fixture that git does not ignore into a new
    // repository
    eprintln!("copying the fixture to {}", crate_root.display());
    let files = Command::new("git")
        .args([
            "ls-files",
            "-z",
            "--cached",
            "--others",
            "--exclude-standard",
        ])
        .current_dir(&fixture)
        .output()
        .unwrap();
    assert_success(&files);
    let files = String::from_utf8(files.stdout).unwrap();
    for file in files.split_terminator('\0') {
        let dest = crate_root.join(file);
        fs::create_dir_all(dest.parent().unwrap()).unwrap();
        fs::copy(fixture.join(file), dest).unwrap();
    }
    assert_success(
        &Command::new("git")
            .args(["init", "-q"])
            .current_dir(&crate_root)
            .output()
            .unwrap(),
    );

    // Set up the crate as a run of a Solana crate does
    let toolchain = Path::new(AENEAS_ROOT).join("backends/lean/lean-toolchain");
    let stubs = stubs::locked(&crate_root.join("Cargo.toml")).unwrap();
    let input = TranslateInput {
        workspace_root: crate_root.clone(),
        crate_root: crate_root.clone(),
        entrypoints: vec!["crate".to_owned()],
        opaque: DEFAULT_OPAQUE
            .lines()
            .map(str::to_owned)
            .chain(solana_opaque(&stubs))
            .collect(),
        aeneas_root: PathBuf::from(AENEAS_ROOT),
        solanlib_root: Path::new(SOLANALIB_ROOT).canonicalize().unwrap(),
        lean_toolchain: fs::read_to_string(toolchain).unwrap().trim().to_owned(),
        platform: Platform::Solana,
        stubs,
    };
    eprintln!("running translate setup");
    let setup = run_setup(&input).unwrap();

    eprintln!("running extract.sh");
    assert!(
        Command::new(&setup.extraction_script)
            .status()
            .unwrap()
            .success()
    );

    // Put the files of `lean/` next to the modules that Aeneas wrote, then
    // build them
    let extraction = setup.lean_root.join("Extraction");
    for entry in fs::read_dir(crate_root.join("lean")).unwrap() {
        let path = entry.unwrap().path();
        fs::copy(&path, extraction.join(path.file_name().unwrap())).unwrap();
    }
    eprintln!("running lake build");
    assert!(
        Command::new("lake")
            .args(["build", "Extraction"])
            .current_dir(&setup.lean_root)
            .status()
            .unwrap()
            .success()
    );
}
