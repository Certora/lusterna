use std::{
    env, fs, io,
    os::unix::fs::PermissionsExt,
    path::{Path, PathBuf},
};

use serde::{Deserialize, Serialize};

use crate::{
    config::Platform,
    stage::translate::{StubsError, TranslateInput, stubs, translate_info},
    utils::{
        cargo::{self, CargoError},
        git::{self, GitError},
        lean::{self, LakeError},
        relative_path,
    },
};

/// The extraction script `lusterna/extract.sh`, with `{entrypoints}`,
/// `{opaque}`, `{charon_args}` and `{cargo_args}` standing for the
/// bash-quoted patterns and the extra `charon` and `cargo` arguments,
/// `{charon_lock}` standing for the line that creates the `Cargo.lock` of the
/// Charon build, and `{lean_crates}` standing for the bash-quoted crates
/// that `lusterna/delete-stub-types` gets.
const EXTRACT_SH_TEMPLATE: &str = include_str!("res/extract.sh.template");

/// `lusterna/delete-stub-types`, which `extract.sh` runs after Aeneas. It
/// takes a Lean file and crate names, and deletes from the file each
/// definition that Aeneas marks with `rust_type` or `rust_trait` as an item
/// of one of the crates. It fails if such a definition is in a `mutual`
/// group.
const DELETE_STUB_TYPES_SH: &str = include_str!("res/delete-stub-types.sh");

/// `lusterna/rustc`, the `RUSTC` of the Charon build. It runs the `rustc` in
/// `PATH` and removes `-nightly` from the version that it prints, so that the
/// build scripts of the dependencies take the code paths for a stable
/// compiler.
///
/// Charon builds with a pinned nightly `rustc`. Some build scripts
/// turn on nightly features when the version says nightly, and the build of
/// the dependency fails if Charon's nightly no longer has such a feature, for
/// example `stdsimd` in `ahash`.
const RUSTC_SH: &str = include_str!("res/rustc.sh");

/// The initial `lusterna/extract-args.sh`, which `extract.sh` sources.
const EXTRACT_ARGS_SH: &str = include_str!("res/extract-args.sh");

/// The `Cargo.lock` that the Charon build uses, relative to the crate root.
/// `extract.sh` copies the workspace `Cargo.lock` to it, so that changes for
/// the Charon build do not change the workspace one.
const CHARON_LOCK: &str = "lusterna/charon/Cargo.lock";

/// The extra arguments and the `Cargo.lock` of the Charon build in
/// `extract.sh`, and the crates whose types `extract.sh` deletes.
#[derive(Default)]
pub(super) struct CharonBuild {
    /// Extra `charon` arguments.
    charon_args: Vec<String>,
    /// Extra `cargo` arguments.
    cargo_args: Vec<String>,
    /// The stub crates that `LusternaLib` models, i.e., the stub crates for
    /// which Lusterna ships pre-existing Lean models.
    /// Aeneas also writes the types and traits of these crates into
    /// `Types.lean`, inside the namespace of the target crate, where they
    /// hide the `LusternaLib` definitions of the same name.
    /// `extract.sh` delete the auto-generated items (with the
    /// `lusterna/delete-stub-types` script), so Lusterna's Lean models are
    /// used instead.
    lean_crates: Vec<String>,
    /// The `Cargo.lock`, relative to the crate root, that `extract.sh` copies
    /// to `CHARON_LOCK` before the build.
    lock: PathBuf,
}

impl CharonBuild {
    /// The Charon build of the crate at `crate_root` in the workspace of
    /// `ws_manifest`. It builds with `CHARON_LOCK`. On Solana, it also passes
    /// `--sysroot default` to Charon, and it builds with copies of the stub
    /// crates of `stubs` in `lusterna/stubs` in place of the crates of the
    /// same name, and sets `lean_crates`.
    fn new(
        platform: &Platform,
        stubs: &[stubs::Stub],
        crate_root: &Path,
        ws_manifest: &Path,
    ) -> Result<Self, TranslateSetupErr> {
        let mut build = Self {
            charon_args: Vec::new(),
            cargo_args: vec![
                "-Zlockfile-path".to_owned(),
                "--config".to_owned(),
                format!("resolver.lockfile-path=\"{CHARON_LOCK}\""),
            ],
            lean_crates: Vec::new(),
            lock: relative_path(crate_root, &ws_manifest.with_file_name("Cargo.lock"))?,
        };
        if let Platform::Solana = platform {
            build.charon_args = vec!["--sysroot".to_owned(), "default".to_owned()];
            build.charon_args.extend(stubs::include_args(stubs));
            build.lean_crates = stubs::lean_crates(stubs).collect();
            let dir = crate_root.join("lusterna").join("stubs");
            build
                .cargo_args
                .extend(stubs::copy(stubs, ws_manifest, &dir)?);
        }
        Ok(build)
    }
}

/// The `lakefile.toml` of the Lean project, with `{aeneas_root}` standing for
/// the Aeneas checkout and `{lusterna_spec_root}` for `LUSTERNA_SPEC`.
/// `extract.sh` makes Aeneas write the generated modules to `Extraction/`.
const LAKEFILE_TEMPLATE: &str = include_str!("res/lakefile.toml.template");

/// The `lakefile.toml` of the Lean project of a Solana crate, with
/// `{aeneas_root}`, `{solanalib_root}`, `{lusterna_lib_root}` and
/// `{lusterna_spec_root}` standing for the Aeneas and Solanalib checkouts,
/// `LUSTERNA_LIB` and `LUSTERNA_SPEC`.
const LAKEFILE_SOLANA_TEMPLATE: &str = include_str!("res/lakefile-solana.toml.template");

#[derive(Debug, thiserror::Error)]
pub enum TranslateSetupErr {
    #[error("IO error: {0}")]
    Io(#[from] io::Error),
    #[error("`{0}` is not the root of a Cargo workspace")]
    NotWorkspaceRoot(PathBuf),
    #[error("`{crate_root}` is not a crate in the workspace `{workspace_root}`")]
    NotWorkspaceMember {
        crate_root: PathBuf,
        workspace_root: PathBuf,
    },
    #[error("`{0}` is not on `PATH`")]
    NotInPath(&'static str),
    #[error(transparent)]
    Cargo(#[from] CargoError),
    #[error(transparent)]
    Lake(#[from] LakeError),
    #[error(transparent)]
    Git(#[from] GitError),
    #[error(transparent)]
    Stubs(#[from] StubsError),
}

/// The paths that setup created in the crate root.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TranslateSetupOutcome {
    /// Absolute path to `lusterna/extract.sh`
    pub extraction_script: PathBuf,
    /// Absolute path to the lean project root dir `lusterna/lean`
    pub lean_root: PathBuf,
    /// Hash of the commit with the files that setup created and changed
    pub setup_commit: String,
}

/// Sets up the crate for the agent:
///
/// - checks that `charon` and `aeneas` are on `PATH`
/// - checks that `input.workspace_root` is the root of a Cargo workspace
/// - checks that the crate root is a crate in that workspace
/// - builds the crate
/// - adds the `lusterna` feature to the crate
/// - creates or overwrites the extraction script
/// - creates or overwrites the files of the lean project that setup writes
/// - commits all changes in the git repository of the crate
pub(super) fn run_setup(
    input: &TranslateInput,
) -> Result<TranslateSetupOutcome, TranslateSetupErr> {
    let path = env::var_os("PATH").unwrap_or_default();
    for tool in ["charon", "aeneas"] {
        if !env::split_paths(&path).any(|dir| dir.join(tool).is_file()) {
            return Err(TranslateSetupErr::NotInPath(tool));
        }
    }

    let workspace_root = &input.workspace_root;
    let crate_root = &input.crate_root;

    // Check if workspace root is actually a rust workspace
    let ws_manifest = fs::canonicalize(workspace_root.join("Cargo.toml"))
        .map_err(|_| TranslateSetupErr::NotWorkspaceRoot(workspace_root.to_owned()))?;
    if fs::canonicalize(cargo::workspace_manifest(&ws_manifest)?)? != ws_manifest {
        return Err(TranslateSetupErr::NotWorkspaceRoot(
            workspace_root.to_owned(),
        ));
    }

    // If crate root given: Check if it is a crate within the workspace and that
    // it compiles/build
    // If crate root not given: Check that the workspace is a crate root and
    // that it compiles/builds
    let crate_manifest = crate_root.join("Cargo.toml");
    if !crate_manifest.exists()
        || fs::canonicalize(cargo::workspace_manifest(&crate_manifest)?)? != ws_manifest
    {
        return Err(TranslateSetupErr::NotWorkspaceMember {
            crate_root: crate_root.to_owned(),
            workspace_root: workspace_root.to_owned(),
        });
    }

    translate_info!("setup: checking if the project builds");
    cargo::build(&crate_manifest)?;
    translate_info!("setup: it builds");

    cargo::add_feature(&crate_manifest, "lusterna")?;
    translate_info!(
        "setup: added 'lusterna' feature to Cargo.toml ({})",
        crate_manifest.display()
    );

    let charon_build = CharonBuild::new(&input.platform, &input.stubs, crate_root, &ws_manifest)?;
    let extraction_script =
        create_extraction_script(crate_root, &input.entrypoints, &input.opaque, &charon_build)?;

    translate_info!(
        "setup: created extraction script at {}",
        extraction_script.display()
    );

    translate_info!("setup: initializing lake project (may take a minute)");
    let lakefile = match &input.platform {
        Platform::Generic => make_lakefile(&input.aeneas_root),
        Platform::Solana => make_solana_lakefile(&input.aeneas_root, &input.solanlib_root),
    };
    let lean_root = init_lake_project(crate_root, &lakefile, &input.lean_toolchain)?;
    if let Platform::Solana = input.platform {
        let extraction = lean_root.join("Extraction");
        fs::create_dir_all(&extraction)?;
        fs::write(
            extraction.join("Lusterna.lean"),
            stubs::lean_module(&input.stubs, &ws_manifest)?,
        )?;
        let krate = cargo::package_name(&crate_manifest)?.replace('-', "_");
        let glue = stubs::write_glue(&input.stubs, &krate, &lean_root)?;

        // The first external modules, with the imports of the Lean models
        let imports = "module\npublic import LusternaLib\npublic import Extraction.Lusterna\n";
        let section = "@[expose] public section\n";
        fs::write(
            extraction.join("TypesExternal.lean"),
            format!("{imports}{section}"),
        )?;
        let mut funs_external = imports.to_owned();
        for module in glue {
            funs_external.push_str(&format!("public import {module}\n"));
        }
        funs_external.push_str(section);
        fs::write(extraction.join("FunsExternal.lean"), funs_external)?;
    }
    translate_info!("setup: initialized lake project at {}", lean_root.display());

    let setup_commit = match git::commit_all(crate_root, "lusterna: set up translation")? {
        Some(sha) => {
            translate_info!("setup: committed setup in {sha}");
            sha
        }
        None => {
            translate_info!("setup: nothing to commit");
            git::head_rev(crate_root)?
        }
    };

    Ok(TranslateSetupOutcome {
        extraction_script,
        lean_root,
        setup_commit,
    })
}

/// Returns the content of `lusterna/extract.sh` for the given Charon
/// `--start-from` and `--opaque` patterns and Charon build.
pub fn make_extraction_script(
    entrypoints: &[String],
    opaque: &[String],
    build: &CharonBuild,
) -> String {
    let quote_one = |s: &str| format!("'{}'", s.replace('\'', r"'\''"));
    let quote = |patterns: &[String]| {
        patterns
            .iter()
            .map(|p| quote_one(p))
            .collect::<Vec<_>>()
            .join(" ")
    };
    let charon_lock = format!(
        "mkdir -p {} && cp {} {}",
        quote_one(Path::new(CHARON_LOCK).parent().unwrap().to_str().unwrap()),
        quote_one(&build.lock.display().to_string()),
        quote_one(CHARON_LOCK)
    );
    EXTRACT_SH_TEMPLATE
        .replace("{entrypoints}", &quote(entrypoints))
        .replace("{opaque}", &quote(opaque))
        .replace("{charon_args}", &quote(&build.charon_args))
        .replace("{cargo_args}", &quote(&build.cargo_args))
        .replace("{charon_lock}", &charon_lock)
        .replace("{lean_crates}", &quote(&build.lean_crates))
}

/// Returns the content of the Lean project's `lakefile.toml`, which requires
/// Aeneas from the given checkout and `LusternaSpec`.
fn make_lakefile(aeneas_root: &Path) -> String {
    LAKEFILE_TEMPLATE
        .replace("{aeneas_root}", &aeneas_root.display().to_string())
        .replace("{lusterna_spec_root}", super::LUSTERNA_SPEC)
}

/// Returns the content of the Lean project's `lakefile.toml` for a Solana
/// crate, which requires Aeneas and Solanalib from the given checkouts,
/// `LusternaLib` and `LusternaSpec`.
fn make_solana_lakefile(aeneas_root: &Path, solanalib_root: &Path) -> String {
    LAKEFILE_SOLANA_TEMPLATE
        .replace("{aeneas_root}", &aeneas_root.display().to_string())
        .replace("{solanalib_root}", &solanalib_root.display().to_string())
        .replace("{lusterna_lib_root}", super::LUSTERNA_LIB)
        .replace("{lusterna_spec_root}", super::LUSTERNA_SPEC)
}

/// Creates the lean project in `lusterna/lean` of the crate root:
/// - writes `lakefile` as `lakefile.toml`
/// - writes the `lean-toolchain` and calls `lake update`
///
/// Returns the path to the lean project root.
/// Returns an error if failed.
fn init_lake_project(
    crate_root: &Path,
    lakefile: &str,
    lean_toolchain: &str,
) -> Result<PathBuf, TranslateSetupErr> {
    let lean_root = crate_root.join("lusterna").join("lean");
    fs::create_dir_all(&lean_root)?;
    fs::write(lean_root.join("lakefile.toml"), lakefile)?;
    fs::write(
        lean_root.join("lean-toolchain"),
        format!("{}\n", lean_toolchain.trim()),
    )?;

    lean::lake_update(&lean_root)?;

    Ok(lean_root)
}

/// Creates the initial extraction script, `lusterna/rustc` and
/// `lusterna/delete-stub-types`, and `lusterna/extract-args.sh` if it does
/// not exist.
/// Returns the path to the script.
/// Returns an error if creation failed
fn create_extraction_script(
    crate_root: &Path,
    entrypoints: &[String],
    opaque: &[String],
    build: &CharonBuild,
) -> Result<PathBuf, io::Error> {
    let path = crate_root.join("lusterna").join("extract.sh");

    fs::create_dir_all(path.parent().unwrap())?;
    fs::write(&path, make_extraction_script(entrypoints, opaque, build))?;
    fs::set_permissions(&path, fs::Permissions::from_mode(0o755))?;
    let rustc = crate_root.join("lusterna").join("rustc");
    fs::write(&rustc, RUSTC_SH)?;
    fs::set_permissions(&rustc, fs::Permissions::from_mode(0o755))?;
    let delete_stub_types = crate_root.join("lusterna").join("delete-stub-types");
    fs::write(&delete_stub_types, DELETE_STUB_TYPES_SH)?;
    fs::set_permissions(&delete_stub_types, fs::Permissions::from_mode(0o755))?;
    let extract_args = crate_root.join("lusterna").join("extract-args.sh");
    if !extract_args.exists() {
        fs::write(&extract_args, EXTRACT_ARGS_SH)?;
    }
    Ok(path)
}

#[cfg(test)]
mod tests {
    use std::process::Command;

    use toml_edit::DocumentMut;

    use super::*;

    /// Runs the part of `script` before the `cd` line in bash and returns the
    /// elements of the bash array `array`.
    fn bash_array(script: &str, array: &str) -> Vec<String> {
        let (definitions, _) = script.split_once("\ncd ").unwrap();
        let output = Command::new("bash")
            .arg("-c")
            .arg(format!(
                "{definitions}\nfor x in \"${{{array}[@]}}\"; do printf '%s\\0' \"$x\"; done"
            ))
            .output()
            .unwrap();
        assert!(output.status.success(), "{output:?}");
        String::from_utf8(output.stdout)
            .unwrap()
            .split_terminator('\0')
            .map(str::to_owned)
            .collect()
    }

    #[test]
    fn extract_sh_keeps_patterns_intact() {
        let entrypoints = vec![
            "crate::f".to_owned(),
            "crate::{impl Foo for Bar}::g".to_owned(),
            "it's $HOME `x` \"y\"".to_owned(),
        ];
        let opaque = vec!["crate::a b".to_owned(), "'".to_owned()];

        let script = make_extraction_script(&entrypoints, &opaque, &CharonBuild::default());

        assert_eq!(bash_array(&script, "ENTRYPOINTS"), entrypoints);
        assert_eq!(bash_array(&script, "OPAQUE"), opaque);
    }

    #[test]
    fn extract_sh_allows_empty_patterns() {
        let script = make_extraction_script(&[], &[], &CharonBuild::default());

        assert!(bash_array(&script, "ENTRYPOINTS").is_empty());
        assert!(bash_array(&script, "OPAQUE").is_empty());
    }

    #[test]
    fn lakefile_requires_local_aeneas() {
        let doc: DocumentMut = make_lakefile(Path::new("/a")).parse().unwrap();

        assert_eq!(
            doc["packagesDir"].as_str(),
            Some("/a/backends/lean/.lake/packages")
        );
        let aeneas = &doc["require"][0];
        assert_eq!(aeneas["name"].as_str(), Some("aeneas"));
        assert_eq!(aeneas["path"].as_str(), Some("/a/backends/lean"));
        let lusterna_spec = &doc["require"][1];
        assert_eq!(lusterna_spec["name"].as_str(), Some("lusternaSpec"));
        assert_eq!(
            lusterna_spec["path"].as_str(),
            Some(super::super::LUSTERNA_SPEC)
        );
    }

    #[test]
    fn solana_lakefile_requires_local_checkouts() {
        let doc: DocumentMut = make_solana_lakefile(Path::new("/a"), Path::new("/s"))
            .parse()
            .unwrap();

        assert_eq!(
            doc["packagesDir"].as_str(),
            Some("/a/backends/lean/.lake/packages")
        );
        let aeneas = &doc["require"][0];
        assert_eq!(aeneas["name"].as_str(), Some("aeneas"));
        assert_eq!(aeneas["path"].as_str(), Some("/a/backends/lean"));
        let solanalib = &doc["require"][1];
        assert_eq!(solanalib["name"].as_str(), Some("solanalib"));
        assert_eq!(solanalib["path"].as_str(), Some("/s"));
        let lusterna_lib = &doc["require"][2];
        assert_eq!(lusterna_lib["name"].as_str(), Some("lusternaLib"));
        assert_eq!(
            lusterna_lib["path"].as_str(),
            Some(super::super::LUSTERNA_LIB)
        );
        let lusterna_spec = &doc["require"][3];
        assert_eq!(lusterna_spec["name"].as_str(), Some("lusternaSpec"));
        assert_eq!(
            lusterna_spec["path"].as_str(),
            Some(super::super::LUSTERNA_SPEC)
        );
    }

    #[test]
    fn extract_sh_copies_charon_lock_and_passes_cargo_args() {
        let cargo_args = vec!["--config".to_owned(), "a.b=\"c d\"".to_owned()];
        let build = CharonBuild {
            cargo_args: cargo_args.clone(),
            lock: PathBuf::from("../../Cargo.lock"),
            ..CharonBuild::default()
        };
        let script = make_extraction_script(&[], &[], &build);

        assert_eq!(bash_array(&script, "CARGO_ARGS"), cargo_args);
        assert!(script.contains(
            "mkdir -p 'lusterna/charon' && cp '../../Cargo.lock' 'lusterna/charon/Cargo.lock'"
        ));
    }

    #[test]
    fn extract_sh_passes_the_crates_to_delete_stub_types() {
        let build = CharonBuild {
            lean_crates: vec!["a".to_owned(), "b_c".to_owned()],
            ..CharonBuild::default()
        };
        let script = make_extraction_script(&[], &[], &build);

        assert!(script.ends_with(
            "\nlusterna/delete-stub-types lusterna/lean/Extraction/Types.lean 'a' 'b_c'"
        ));
    }

    /// A `Types.lean` with a struct and a trait of the crate `a`, a struct of
    /// the crate `ab` and an enum of the translated crate.
    const TYPES_LEAN: &str = "\
module
public import Aeneas

namespace t

/-- [a::S] -/
@[rust_type \"a::S\"]
structure a.S where
  x : Std.U64

/-- [ab::S] -/
@[rust_type \"ab::S\" (mutRegions := #[1])]
structure ab.S where
  x : Std.U64

/-- [a::Tr] -/
@[rust_trait \"a::Tr\"]
structure a.Tr (Self : Type _) where
  f : Self → Result Unit

/-- [t::E] -/
@[discriminant isize]
inductive E where
| A : E

end t
";

    /// Runs `DELETE_STUB_TYPES_SH` on a file with `content` and `crates`.
    /// Returns whether it succeeded and the content of the file after the
    /// run.
    fn delete_stub_types(content: &str, crates: &[&str]) -> (bool, String) {
        let dir = tempfile::tempdir().unwrap();
        let file = dir.path().join("Types.lean");
        fs::write(&file, content).unwrap();
        let status = Command::new("bash")
            .args(["-c", DELETE_STUB_TYPES_SH, "delete-stub-types"])
            .arg(&file)
            .args(crates)
            .status()
            .unwrap();
        (status.success(), fs::read_to_string(&file).unwrap())
    }

    #[test]
    fn delete_stub_types_deletes_the_types_and_traits_of_the_crates() {
        let (ok, content) = delete_stub_types(TYPES_LEAN, &["a"]);

        assert!(ok);
        assert_eq!(
            content,
            "\
module
public import Aeneas

namespace t

/-- [ab::S] -/
@[rust_type \"ab::S\" (mutRegions := #[1])]
structure ab.S where
  x : Std.U64

/-- [t::E] -/
@[discriminant isize]
inductive E where
| A : E

end t
"
        );
    }

    #[test]
    fn delete_stub_types_keeps_the_file_without_crates() {
        let (ok, content) = delete_stub_types(TYPES_LEAN, &[]);

        assert!(ok);
        assert_eq!(content, TYPES_LEAN);
    }

    #[test]
    fn delete_stub_types_fails_on_a_mutual_group() {
        let types = "\
mutual

/-- [a::S] -/
@[rust_type \"a::S\"]
inductive a.S where
| mk : E → a.S

/-- [t::E] -/
inductive E where
| mk : a.S → E

end
";
        let (ok, content) = delete_stub_types(types, &["a"]);

        assert!(!ok);
        assert_eq!(content, types);
    }
}
