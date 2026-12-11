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
    #[error("cannot write the glue of a stub: {0}")]
    Glue(io::Error),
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

    /// The `lean/Glue.lean` of the stub, if it has one, with
    /// `open stub_<crate>` replaced by `open <krate>`.
    fn glue(&self, krate: &str) -> Result<Option<String>, StubsError> {
        let path = self.dir().join("lean/Glue.lean");
        if !path.exists() {
            return Ok(None);
        }
        let content = fs::read_to_string(path).map_err(StubsError::Glue)?;
        Ok(Some(content.replace(
            &format!("open stub_{}\n", self.krate.replace('-', "_")),
            &format!("open {krate}\n"),
        )))
    }
}

/// The stubs in `lusterna-stubs/stubs.toml` whose `versions` contain a
/// version of their crate in the `Cargo.lock` of the workspace of `manifest`.
pub fn locked(manifest: &Path) -> Result<Vec<Stub>, CargoError> {
    let mut stubs = Vec::new();
    for stub in all() {
        if stub.locked_version(manifest)?.is_some() {
            stubs.push(stub);
        }
    }
    Ok(stubs)
}

/// The Charon `--opaque` patterns for the items of the crates that `stubs`
/// replace and that have items in the extraction.
pub(super) fn opaque_patterns(stubs: &[Stub]) -> impl Iterator<Item = String> {
    stubs
        .iter()
        .filter(|r| r.lean.is_some())
        .map(|r| r.krate.replace('-', "_"))
}

/// The Charon `--include` arguments for the items that `stubs` keep
/// transparent, and a `--start-from` argument for each of these items that
/// is not an impl, so that Aeneas translates it even when the entrypoints do
/// not reach it.
pub(super) fn include_args(stubs: &[Stub]) -> Vec<String> {
    let mut args = Vec::new();
    for pattern in stubs.iter().flat_map(|s| &s.transparent) {
        args.push("--include".to_owned());
        args.push(pattern.clone());
        // `--start-from` rejects an impl pattern that is not the first
        // element of the path
        if !pattern.contains("{impl ") {
            args.push("--start-from".to_owned());
            args.push(pattern.clone());
        }
    }
    args
}

/// Copies the stub crate of each of `stubs` into `dir`, with the version of
/// its crate in the `Cargo.lock` of the workspace of `manifest`. Returns the
/// `cargo` arguments that patch each crate with its copy.
pub(super) fn copy(stubs: &[Stub], manifest: &Path, dir: &Path) -> Result<Vec<String>, StubsError> {
    let mut args = Vec::new();
    for stub in stubs {
        let version = stub
            .locked_version(manifest)?
            .ok_or_else(|| StubsError::NotLocked(stub.krate.clone()))?;
        let from = stub.dir();
        let copy = dir.join(&stub.krate);
        // Only the crate, without the Lean project `lean/`
        utils::copy_dir(&from.join("src"), &copy.join("src"))?;
        fs::copy(from.join("Cargo.toml"), copy.join("Cargo.toml"))?;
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

/// Writes the glue of each stub that has one to `lean_root/Glue/<crate>.lean`,
/// with `open stub_<crate>` replaced by `open <krate>`. Returns the names of
/// the glue modules.
/// If the stubs' name contains `-` in the stub's it is replaced by `_`.
pub(super) fn write_glue(
    stubs: &[Stub],
    krate: &str,
    lean_root: &Path,
) -> Result<Vec<String>, StubsError> {
    let mut modules = Vec::new();
    let dir = lean_root.join("Glue");
    for stub in stubs {
        // Skip for stubs with no glue
        let Some(glue) = stub.glue(krate)? else {
            continue;
        };
        assert!(
            stub.lean.is_some(),
            "every stub with a `Glue.lean` has `lean`"
        );
        let module = stub.krate.replace('-', "_");
        fs::create_dir_all(&dir).map_err(StubsError::Glue)?;
        fs::write(dir.join(format!("{module}.lean")), glue).map_err(StubsError::Glue)?;
        modules.push(format!("Glue.{module}"));
    }
    Ok(modules)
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
            stub("a", &["a::T", "a::m::{impl a::Tr for a::m::U}"]),
            stub("b", &[]),
            stub("c", &["c::V"]),
        ];

        assert_eq!(
            include_args(&stubs),
            [
                "--include",
                "a::T",
                "--start-from",
                "a::T",
                "--include",
                "a::m::{impl a::Tr for a::m::U}",
                "--include",
                "c::V",
                "--start-from",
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
            let versions = VersionReq::parse(&r.versions).unwrap();
            assert!(
                versions.matches(&version),
                "the stub crate of {} has version {version}, which `{}` does not contain",
                r.krate,
                r.versions
            );
            if let Some(lean) = &r.lean {
                let module = Path::new(super::super::LUSTERNA_LIB)
                    .join(lean.replace('.', "/"))
                    .with_extension("lean");
                assert!(module.is_file(), "no module {lean} in LusternaLib");
            }
            let glue = r.dir().join("lean/Glue.lean");
            assert!(
                r.lean.is_some() || !glue.is_file(),
                "the stub of {} has a `Glue.lean` but no `lean`",
                r.krate
            );
        }
    }

    #[test]
    fn glue_opens_the_crate() {
        for stub in all() {
            if let Some(glue) = stub.glue("a").unwrap() {
                assert!(
                    glue.contains("\nopen a\n"),
                    "the glue of {} does not open `a`",
                    stub.krate
                );
            }
        }
    }
}
