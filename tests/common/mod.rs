use std::{
    fs,
    path::{Path, PathBuf},
    process::Command,
};

use lusterna::{
    config::{AENEAS_ROOT, Platform, SOLANALIB_ROOT},
    stage::translate::{DEFAULT_OPAQUE, TranslateInput, run_setup, solana_opaque, stubs},
};
use tempfile::TempDir;

pub struct Fixture {
    pub dir: TempDir,
    pub extraction_script: PathBuf,
    pub lean_root: PathBuf,
}

pub fn setup_fixture(name: &str) -> Fixture {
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
    assert!(
        files.status.success(),
        "{}{}",
        String::from_utf8_lossy(&files.stdout),
        String::from_utf8_lossy(&files.stderr)
    );
    let files = String::from_utf8(files.stdout).unwrap();
    for file in files.split_terminator('\0') {
        let dest = crate_root.join(file);
        fs::create_dir_all(dest.parent().unwrap()).unwrap();
        fs::copy(fixture.join(file), dest).unwrap();
    }
    let init = Command::new("git")
        .args(["init", "-q"])
        .current_dir(&crate_root)
        .output()
        .unwrap();
    assert!(
        init.status.success(),
        "{}{}",
        String::from_utf8_lossy(&init.stdout),
        String::from_utf8_lossy(&init.stderr)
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
    Fixture {
        dir,
        extraction_script: setup.extraction_script,
        lean_root: setup.lean_root,
    }
}

pub fn extract_and_build(fixture: &Fixture) {
    eprintln!("running extract.sh");
    assert!(
        Command::new(&fixture.extraction_script)
            .status()
            .unwrap()
            .success()
    );

    // Put the files of `lean/` next to the modules that Aeneas wrote, then
    // build them
    let extraction = fixture.lean_root.join("Extraction");
    for entry in fs::read_dir(fixture.dir.path().join("lean")).unwrap() {
        let path = entry.unwrap().path();
        fs::copy(&path, extraction.join(path.file_name().unwrap())).unwrap();
    }
    eprintln!("running lake build");
    assert!(
        Command::new("lake")
            .args(["build", "Extraction"])
            .current_dir(&fixture.lean_root)
            .status()
            .unwrap()
            .success()
    );
}
