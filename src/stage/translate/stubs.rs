use std::{
    fs, io,
    path::{Path, PathBuf},
};

use semver::{Version, VersionReq};
use serde::{Deserialize, Serialize};

use crate::utils::{
    self,
    cargo::{self, CargoError},
};

/// The `lusterna-stubs` checkout.
const LUSTERNA_STUBS: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/lusterna-stubs");

/// `lusterna-stubs/stubs.toml`.
const STUBS_TOML: &str = include_str!("../../../lusterna-stubs/stubs.toml");

/// The Lean module `Extraction/Lusterna.lean` of a Solana crate, with
/// `{imports}` standing for the imports of the `lean` modules of the
/// stubs and `{instance}` for the instance of
/// `LusternaLib.OverflowSettings`.
const LUSTERNA_LEAN_TEMPLATE: &str = include_str!("res/lusterna.lean.template");

#[derive(Debug, thiserror::Error)]
pub enum StubsError {
    #[error(transparent)]
    Cargo(#[from] CargoError),
    #[error(
        "the release profile gives `{first}` and `{second}` different overflow settings, but the Lean models take one `LusternaLib.OverflowSettings`"
    )]
    DifferentSettings { first: String, second: String },
    #[error("the `Cargo.lock` has no version of `{0}` that its stub replaces")]
    NotLocked(String),
    #[error("cannot copy a stub crate: {0}")]
    Copy(#[from] io::Error),
    #[error(
        "the stub of `{stub}` needs the stub of `{dependency}`, which supports the versions `{versions}`, but the `Cargo.lock` of the target crate has {locked}"
    )]
    DependencyNotCovered {
        stub: String,
        dependency: String,
        versions: String,
        /// What the `Cargo.lock` of the target crate has of `dependency`: the
        /// crate name with its locked versions, or "no" and the crate name.
        locked: String,
    },
}

/// A crate that `lusterna-stubs` replaces in the Charon build
#[derive(Serialize, Deserialize, Clone)]
pub struct Stub {
    /// The name of the crate, and of its stub crate in `lusterna-stubs`.
    pub(super) krate: String,
    /// The versions of the crate that the stub replaces, as a Cargo version
    /// requirement.
    versions: String,
    /// The folder of the stub crate in `lusterna-stubs`, if it is not the
    /// crate name.
    folder: Option<String>,
    /// The `LusternaLib` module with the Lean models of the items of the
    /// crate, if the crate has items in the extraction.
    lean: Option<String>,
    /// The Charon `--include` patterns of the items of the crate that stay
    /// transparent.
    transparent: Vec<String>,
    /// Whether the Lean models take a `LusternaLib.OverflowSettings`.
    overflow_settings: bool,
}

/// The stubs in `lusterna-stubs/stubs.toml`.
pub(super) fn all() -> Vec<Stub> {
    let doc: toml_edit::DocumentMut = STUBS_TOML
        .parse()
        .expect("`lusterna-stubs/stubs.toml` is valid TOML");
    let Some(tables) = doc.get("stub").and_then(|r| r.as_array_of_tables()) else {
        return vec![];
    };
    tables
        .iter()
        .map(|t| Stub {
            krate: t
                .get("crate")
                .and_then(|c| c.as_str())
                .expect("every `[[stub]]` has a string `crate`")
                .to_owned(),
            versions: t
                .get("versions")
                .and_then(|v| v.as_str())
                .expect("every `[[stub]]` has a string `versions`")
                .to_owned(),
            folder: t.get("folder").and_then(|f| f.as_str()).map(str::to_owned),
            lean: t.get("lean").and_then(|l| l.as_str()).map(str::to_owned),
            transparent: t
                .get("transparent")
                .and_then(|i| i.as_array())
                .map(|patterns| {
                    patterns
                        .iter()
                        .map(|p| {
                            p.as_str()
                                .expect("every `transparent` pattern is a string")
                                .to_owned()
                        })
                        .collect()
                })
                .unwrap_or_default(),
            overflow_settings: t
                .get("overflow_settings")
                .and_then(|o| o.as_bool())
                .unwrap_or(false),
        })
        .collect()
}

impl Stub {
    /// The first version of the crate in the `Cargo.lock` of the workspace of
    /// `manifest` that `versions` contains.
    fn locked_version(&self, manifest: &Path) -> Result<Option<String>, CargoError> {
        let versions = VersionReq::parse(&self.versions)
            .expect("every `versions` in `stubs.toml` is a version requirement");
        let locked = cargo::locked_versions(manifest, &self.krate)?;
        Ok(locked
            .into_iter()
            .find(|v| Version::parse(v).is_ok_and(|v| versions.matches(&v))))
    }

    /// The folder of the stub crate in the `lusterna-stubs` checkout.
    fn dir(&self) -> PathBuf {
        Path::new(LUSTERNA_STUBS).join(self.folder.as_deref().unwrap_or(&self.krate))
    }

    /// The names of the crates in `[dependencies]` of the `Cargo.toml` of the
    /// stub crate that have a `path`. These are the other stub crates that
    /// the stub crate builds against.
    fn dependencies(&self) -> Vec<String> {
        let manifest = self.dir().join("Cargo.toml");
        let doc: toml_edit::DocumentMut = fs::read_to_string(&manifest)
            .unwrap_or_else(|_| panic!("the stub crate of `{}` has a `Cargo.toml`", self.krate))
            .parse()
            .unwrap_or_else(|_| panic!("the `Cargo.toml` of `{}` is valid TOML", self.krate));
        let Some(dependencies) = doc.get("dependencies").and_then(|d| d.as_table_like()) else {
            return Vec::new();
        };
        dependencies
            .iter()
            .filter(|(_, dependency)| dependency.get("path").is_some())
            .map(|(name, _)| name.to_owned())
            .collect()
    }
}

/// The stubs in `lusterna-stubs/stubs.toml` whose `versions` contain a
/// version of their crate in the `Cargo.lock` of the workspace of `manifest`.
/// Fails if one of them depends on a stub that is not among them.
pub fn locked(manifest: &Path) -> Result<Vec<Stub>, StubsError> {
    let all = all();
    let mut stubs = Vec::new();
    for stub in &all {
        if stub.locked_version(manifest)?.is_some() {
            stubs.push(stub.clone());
        }
    }
    check_dependencies(&all, &stubs, manifest)?;
    Ok(stubs)
}

/// If a stub is in use, every stub that it depends on must be in use too.
/// `stubs` are the stubs in use, `all` is every stub of `stubs.toml`, and
/// `manifest` is the `Cargo.toml` of the target crate.
///
/// Example: the `anchor-lang` stub depends on the `solana-program` stub. A
/// target with `anchor-lang` 0.29 and a `solana-program` version that the
/// `solana-program` stub does not support uses only the first, and this
/// function fails.
fn check_dependencies(all: &[Stub], stubs: &[Stub], manifest: &Path) -> Result<(), StubsError> {
    for stub in stubs {
        for dependency in stub.dependencies() {
            // The versions that the stubs of the dependency support. Empty
            // for a crate without a stub.
            let versions: Vec<&str> = all
                .iter()
                .filter(|s| s.krate == dependency)
                .map(|s| s.versions.as_str())
                .collect();
            let in_use = stubs.iter().any(|s| s.krate == dependency);
            if versions.is_empty() || in_use {
                continue;
            }
            let locked = cargo::locked_versions(manifest, &dependency)?;
            return Err(StubsError::DependencyNotCovered {
                stub: stub.krate.clone(),
                versions: versions.join("`, `"),
                locked: if locked.is_empty() {
                    format!("no `{dependency}`")
                } else {
                    format!("`{dependency}` {}", locked.join(", "))
                },
                dependency,
            });
        }
    }
    Ok(())
}

/// The crates being stubbed (in `stubs`) whose items `LusternaLib` models.
/// `_` is replaced by `-`.
pub(super) fn lean_crates(stubs: &[Stub]) -> impl Iterator<Item = String> {
    stubs
        .iter()
        .filter(|r| r.lean.is_some())
        .map(|r| r.krate.replace('-', "_"))
}

/// The Charon `--include` arguments for the items that `stubs` keep
/// transparent.
pub(super) fn include_args(stubs: &[Stub]) -> Vec<String> {
    let mut args = Vec::new();
    for pattern in stubs.iter().flat_map(|s| &s.transparent) {
        args.push("--include".to_owned());
        args.push(pattern.clone());
    }
    args
}

/// Copies the stub crate of each of `stubs` into its folder under `dir`,
/// with the version of its crate in the `Cargo.lock` of the workspace of
/// `manifest`. The folder layout of `lusterna-stubs` is kept, so a path
/// dependency between two stub crates holds in the copies too. Returns the
/// `cargo` arguments that patch each crate with its copy.
pub(super) fn copy(stubs: &[Stub], manifest: &Path, dir: &Path) -> Result<Vec<String>, StubsError> {
    let mut args = Vec::new();
    for stub in stubs {
        let version = stub
            .locked_version(manifest)?
            .ok_or_else(|| StubsError::NotLocked(stub.krate.clone()))?;
        let from = stub.dir();
        let copy = dir.join(stub.folder.as_deref().unwrap_or(&stub.krate));
        // Only the crate, without the Lean project `lean/`
        utils::copy_dir(&from.join("src"), &copy.join("src"))?;
        fs::copy(from.join("Cargo.toml"), copy.join("Cargo.toml"))?;
        if from.join("build.rs").is_file() {
            fs::copy(from.join("build.rs"), copy.join("build.rs"))?;
        }
        cargo::set_version(&copy.join("Cargo.toml"), &version)?;
        args.push("--config".to_owned());
        args.push(format!(
            "patch.crates-io.{}.path=\"{}\"",
            stub.krate,
            copy.display()
        ));
    }
    Ok(args)
}

/// The content of `Extraction/Lusterna.lean`: an import of the `lean` module
/// of each stub, and an instance of `LusternaLib.OverflowSettings` with
/// the settings that the release profile of the workspace manifest
/// `manifest` gives to the stubs with `overflow_settings`. Fails if it gives
/// them different settings.
pub(super) fn lean_module(stubs: &[Stub], manifest: &Path) -> Result<String, StubsError> {
    let mut imports = String::new();
    let mut settings: Option<(&str, (bool, bool))> = None;
    for r in stubs {
        let Some(lean) = &r.lean else { continue };
        imports.push_str(&format!("public import {lean}\n"));
        if !r.overflow_settings {
            continue;
        }
        let s = cargo::release_settings(manifest, &r.krate)?;
        match settings {
            Some((first, f)) if f != s => {
                return Err(StubsError::DifferentSettings {
                    first: first.to_owned(),
                    second: r.krate.clone(),
                });
            }
            Some(_) => {}
            None => settings = Some((&r.krate, s)),
        }
    }
    let instance = settings
        .map(|(_, (overflow_checks, debug_assertions))| {
            format!(
                "instance : LusternaLib.OverflowSettings := {{ overflowChecks := {overflow_checks}, debugAssertions := {debug_assertions} }}\n"
            )
        })
        .unwrap_or_default();
    Ok(LUSTERNA_LEAN_TEMPLATE
        .replace("{imports}", &imports)
        .replace("{instance}", &instance))
}

#[cfg(test)]
mod tests {
    use std::fs;

    use super::*;

    #[test]
    fn lean_module_imports_models_and_declares_settings() {
        let stubs = [
            Stub {
                krate: "fixed".to_owned(),
                versions: "=1.23.1".to_owned(),
                folder: None,
                lean: Some("LusternaLib.Fixed".to_owned()),
                transparent: Vec::new(),
                overflow_settings: true,
            },
            Stub {
                krate: "fixed-macro-impl".to_owned(),
                versions: "=1.2.0".to_owned(),
                folder: None,
                lean: None,
                transparent: Vec::new(),
                overflow_settings: false,
            },
            Stub {
                krate: "uint".to_owned(),
                versions: "=0.9.5".to_owned(),
                folder: None,
                lean: Some("LusternaLib.Uint".to_owned()),
                transparent: Vec::new(),
                overflow_settings: false,
            },
        ];
        let dir = tempfile::tempdir().unwrap();
        let manifest = dir.path().join("Cargo.toml");
        fs::write(
            &manifest,
            "[profile.release.package.fixed]\ndebug-assertions = true\n",
        )
        .unwrap();

        let module = lean_module(&stubs, &manifest).unwrap();

        assert!(module.contains("public import LusternaLib.Fixed\n"));
        assert!(module.contains("public import LusternaLib.Uint\n"));
        assert!(module.contains(
            "instance : LusternaLib.OverflowSettings := { overflowChecks := false, debugAssertions := true }\n"
        ));
        assert!(!module.contains("fixed-macro-impl"));
    }

    #[test]
    fn include_args_pass_each_pattern_of_each_stub() {
        let stub = |krate: &str, transparent: &[&str]| Stub {
            krate: krate.to_owned(),
            versions: "*".to_owned(),
            folder: None,
            lean: Some("M".to_owned()),
            transparent: transparent.iter().map(|p| (*p).to_owned()).collect(),
            overflow_settings: false,
        };
        let stubs = [
            stub("a", &["a::T", "a::m::U"]),
            stub("b", &[]),
            stub("c", &["c::V"]),
        ];

        assert_eq!(
            include_args(&stubs),
            [
                "--include",
                "a::T",
                "--include",
                "a::m::U",
                "--include",
                "c::V"
            ]
        );
    }

    #[test]
    fn locked_selects_the_stubs_of_the_locked_versions() {
        let dir = tempfile::tempdir().unwrap();
        fs::create_dir(dir.path().join("src")).unwrap();
        fs::write(dir.path().join("src/lib.rs"), "").unwrap();
        let manifest = dir.path().join("Cargo.toml");
        fs::write(
            &manifest,
            "[package]\nname = \"a\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
        )
        .unwrap();
        fs::write(
            dir.path().join("Cargo.lock"),
            "version = 4\n\n\
             [[package]]\nname = \"fixed\"\nversion = \"1.23.1\"\n\n\
             [[package]]\nname = \"uint\"\nversion = \"0.8.0\"\n",
        )
        .unwrap();

        let stubs = locked(&manifest).unwrap();

        let crates: Vec<&str> = stubs.iter().map(|s| s.krate.as_str()).collect();
        assert_eq!(crates, ["fixed"]);
    }

    /// A crate at `dir` whose `Cargo.lock` has every stubbed `anchor-*`
    /// crate at 0.29.0 and `solana-program` at `solana_program`. Returns its
    /// manifest.
    fn anchor_crate(dir: &Path, solana_program: &str) -> PathBuf {
        fs::create_dir(dir.join("src")).unwrap();
        fs::write(dir.join("src/lib.rs"), "").unwrap();
        let manifest = dir.join("Cargo.toml");
        fs::write(
            &manifest,
            "[package]\nname = \"a\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
        )
        .unwrap();
        let mut lock = format!(
            "version = 4\n\n[[package]]\nname = \"solana-program\"\nversion = \"{solana_program}\"\n"
        );
        for stub in all() {
            if stub.krate.starts_with("anchor-") {
                lock.push_str(&format!(
                    "\n[[package]]\nname = \"{}\"\nversion = \"0.29.0\"\n",
                    stub.krate
                ));
            }
        }
        fs::write(dir.join("Cargo.lock"), lock).unwrap();
        manifest
    }

    #[test]
    fn locked_selects_a_stub_and_the_stub_that_it_depends_on() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = anchor_crate(dir.path(), "1.17.18");

        let stubs = locked(&manifest).unwrap();

        let crates: Vec<&str> = stubs.iter().map(|s| s.krate.as_str()).collect();
        assert!(crates.contains(&"anchor-lang"));
        assert!(crates.contains(&"solana-program"));
    }

    #[test]
    fn locked_fails_if_a_stub_depends_on_a_stub_that_is_not_in_use() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = anchor_crate(dir.path(), "1.0.0");

        let error = locked(&manifest).err().unwrap();

        assert!(matches!(
            error,
            StubsError::DependencyNotCovered { stub, dependency, locked, .. }
                if stub == "anchor-lang"
                    && dependency == "solana-program"
                    && locked == "`solana-program` 1.0.0"
        ));
    }

    /// A crate at `dir` whose `Cargo.lock` has `solana-program` at
    /// `solana_program` and every other stubbed `solana-*` crate at the
    /// version of its stub crate. Returns its manifest.
    fn solana_crate(dir: &Path, solana_program: &str) -> PathBuf {
        fs::create_dir(dir.join("src")).unwrap();
        fs::write(dir.join("src/lib.rs"), "").unwrap();
        let manifest = dir.join("Cargo.toml");
        fs::write(
            &manifest,
            "[package]\nname = \"a\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
        )
        .unwrap();
        let mut lock = format!(
            "version = 4\n\n[[package]]\nname = \"solana-program\"\nversion = \"{solana_program}\"\n"
        );
        for stub in all() {
            if !stub.krate.starts_with("solana-") || stub.krate == "solana-program" {
                continue;
            }
            let doc: toml_edit::DocumentMut = fs::read_to_string(stub.dir().join("Cargo.toml"))
                .unwrap()
                .parse()
                .unwrap();
            lock.push_str(&format!(
                "\n[[package]]\nname = \"{}\"\nversion = \"{}\"\n",
                stub.krate,
                doc["package"]["version"].as_str().unwrap()
            ));
        }
        fs::write(dir.join("Cargo.lock"), lock).unwrap();
        manifest
    }

    #[test]
    fn locked_selects_the_stub_folder_of_the_locked_version() {
        // Two stubs have the crate name `solana-program`, in different folders
        for (version, folder) in [("1.17.18", None), ("2.2.1", Some("solana-program-2"))] {
            let dir = tempfile::tempdir().unwrap();
            let manifest = solana_crate(dir.path(), version);

            let stubs = locked(&manifest).unwrap();

            let folders: Vec<Option<&str>> = stubs
                .iter()
                .filter(|s| s.krate == "solana-program")
                .map(|s| s.folder.as_deref())
                .collect();
            assert_eq!(folders, [folder]);
        }
    }

    #[test]
    fn copy_writes_the_locked_version_into_the_copy() {
        let dir = tempfile::tempdir().unwrap();
        fs::create_dir(dir.path().join("src")).unwrap();
        fs::write(dir.path().join("src/lib.rs"), "").unwrap();
        let manifest = dir.path().join("Cargo.toml");
        fs::write(
            &manifest,
            "[package]\nname = \"a\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
        )
        .unwrap();
        fs::write(
            dir.path().join("Cargo.lock"),
            "version = 4\n\n[[package]]\nname = \"fixed\"\nversion = \"1.20.0\"\n",
        )
        .unwrap();
        let stubs = [Stub {
            krate: "fixed".to_owned(),
            versions: ">=1.0".to_owned(),
            folder: None,
            lean: Some("LusternaLib.Fixed".to_owned()),
            transparent: Vec::new(),
            overflow_settings: true,
        }];
        let out = dir.path().join("stubs");

        let args = copy(&stubs, &manifest, &out).unwrap();

        let copy = out.join("fixed");
        assert!(copy.join("src/lib.rs").is_file());
        let doc: toml_edit::DocumentMut = fs::read_to_string(copy.join("Cargo.toml"))
            .unwrap()
            .parse()
            .unwrap();
        assert_eq!(doc["package"]["version"].as_str(), Some("1.20.0"));
        assert_eq!(
            args,
            [
                "--config".to_owned(),
                format!("patch.crates-io.fixed.path=\"{}\"", copy.display())
            ]
        );
    }

    #[test]
    fn every_stub_is_valid() {
        for r in all() {
            let manifest = r.dir().join("Cargo.toml");
            let doc: toml_edit::DocumentMut = fs::read_to_string(&manifest)
                .unwrap_or_else(|_| panic!("no stub crate for {}", r.krate))
                .parse()
                .unwrap();
            let version = Version::parse(doc["package"]["version"].as_str().unwrap()).unwrap();
            // Two entries can share a stub crate, so the version is in the
            // `versions` of one of them
            let covered = all().iter().any(|s| {
                s.dir() == r.dir() && VersionReq::parse(&s.versions).unwrap().matches(&version)
            });
            assert!(
                covered,
                "the stub crate of {} has version {version}, which no `versions` of its entries contains",
                r.krate
            );
            if let Some(lean) = &r.lean {
                let module = Path::new(super::super::LUSTERNA_LIB)
                    .join(lean.replace('.', "/"))
                    .with_extension("lean");
                assert!(module.is_file(), "no module {lean} in LusternaLib");
            }
        }
    }
}
