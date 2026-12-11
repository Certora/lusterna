use std::{
    fs,
    io::{self, Read},
    os::unix::process::CommandExt,
    path::{Path, PathBuf},
    process::{Command, Stdio},
    thread,
    time::{Duration, Instant},
};

use toml_edit::{Array, DocumentMut, TomlError};

#[derive(Debug, thiserror::Error)]
pub enum CargoError {
    #[error("failed to run `cargo`: {0}")]
    Spawn(#[from] io::Error),
    #[error("cannot find the workspace of `{manifest}`:\n{stderr}")]
    LocateProject { manifest: PathBuf, stderr: String },
    #[error("`cargo build` failed for `{manifest}`:\n{stderr}")]
    Build { manifest: PathBuf, stderr: String },
    #[error("`cargo test {filter}` failed for `{manifest}`:\n{stdout}\n{stderr}")]
    Test {
        manifest: PathBuf,
        filter: String,
        stdout: String,
        stderr: String,
    },
    #[error("`cargo test {filter}` for `{manifest}` did not finish within {timeout:?}")]
    TestTimeout {
        manifest: PathBuf,
        filter: String,
        timeout: Duration,
    },
    #[error("cannot read `{manifest}`: {source}")]
    ReadManifest {
        manifest: PathBuf,
        #[source]
        source: io::Error,
    },
    #[error("cannot parse `{manifest}`: {source}")]
    ParseManifest {
        manifest: PathBuf,
        #[source]
        source: TomlError,
    },
    #[error("`features` in `{manifest}` is not a table")]
    FeaturesNotTable { manifest: PathBuf },
    #[error("`{manifest}` has no `package.name`")]
    NoPackageName { manifest: PathBuf },
    #[error("cannot write `{manifest}`: {source}")]
    WriteManifest {
        manifest: PathBuf,
        #[source]
        source: io::Error,
    },
    #[error("cannot read `{lock}`: {source}")]
    ReadLock {
        lock: PathBuf,
        #[source]
        source: io::Error,
    },
    #[error("cannot parse `{lock}`: {source}")]
    ParseLock {
        lock: PathBuf,
        #[source]
        source: TomlError,
    },
    #[error("`cargo metadata` failed for `{manifest}`:\n{stderr}")]
    Metadata { manifest: PathBuf, stderr: String },
    #[error("cannot parse the output of `cargo metadata` for `{manifest}`: {source}")]
    ParseMetadata {
        manifest: PathBuf,
        #[source]
        source: serde_json::Error,
    },
}

/// Returns the directories of the crates of the workspace of `manifest`.
pub fn workspace_members(manifest: &Path) -> Result<Vec<PathBuf>, CargoError> {
    #[derive(serde::Deserialize)]
    struct Metadata {
        packages: Vec<Package>,
    }
    #[derive(serde::Deserialize)]
    struct Package {
        manifest_path: PathBuf,
    }

    let output = Command::new("cargo")
        .args(["metadata", "--no-deps", "--format-version", "1"])
        .arg("--manifest-path")
        .arg(manifest)
        .output()?;
    if !output.status.success() {
        return Err(CargoError::Metadata {
            manifest: manifest.to_owned(),
            stderr: String::from_utf8_lossy(&output.stderr).into_owned(),
        });
    }
    let metadata: Metadata =
        serde_json::from_slice(&output.stdout).map_err(|source| CargoError::ParseMetadata {
            manifest: manifest.to_owned(),
            source,
        })?;
    Ok(metadata
        .packages
        .into_iter()
        .map(|p| p.manifest_path.parent().unwrap().to_owned())
        .collect())
}

/// Returns the path of the workspace `Cargo.toml` that `manifest` belongs to.
pub fn workspace_manifest(manifest: &Path) -> Result<PathBuf, CargoError> {
    let output = Command::new("cargo")
        .args(["locate-project", "--workspace", "--message-format", "plain"])
        .arg("--manifest-path")
        .arg(manifest)
        .current_dir(manifest.parent().unwrap())
        .output()?;
    if !output.status.success() {
        return Err(CargoError::LocateProject {
            manifest: manifest.to_owned(),
            stderr: String::from_utf8_lossy(&output.stderr).into_owned(),
        });
    }
    Ok(PathBuf::from(
        String::from_utf8_lossy(&output.stdout).trim(),
    ))
}

/// Returns whether the `Cargo.lock` of the workspace of `manifest` has a
/// package named `name`.
pub fn lock_has_package(manifest: &Path, name: &str) -> Result<bool, CargoError> {
    let lock = workspace_manifest(manifest)?.with_file_name("Cargo.lock");
    let content = fs::read_to_string(&lock).map_err(|source| CargoError::ReadLock {
        lock: lock.clone(),
        source,
    })?;
    let entry = format!("name = \"{name}\"");
    Ok(content.lines().any(|l| l.trim() == entry))
}

/// Returns each version of the package `name` in the `Cargo.lock` of the
/// workspace of `manifest`.
pub fn locked_versions(manifest: &Path, name: &str) -> Result<Vec<String>, CargoError> {
    let lock = workspace_manifest(manifest)?.with_file_name("Cargo.lock");
    let content = fs::read_to_string(&lock).map_err(|source| CargoError::ReadLock {
        lock: lock.clone(),
        source,
    })?;
    let doc: DocumentMut = content
        .parse()
        .map_err(|source| CargoError::ParseLock { lock, source })?;
    let Some(packages) = doc.get("package").and_then(|p| p.as_array_of_tables()) else {
        return Ok(Vec::new());
    };
    let mut versions = Vec::new();
    for package in packages {
        if package.get("name").and_then(|n| n.as_str()) != Some(name) {
            continue;
        }
        if let Some(version) = package.get("version").and_then(|v| v.as_str()) {
            versions.push(version.to_owned());
        }
    }
    Ok(versions)
}

/// Builds the package of `manifest`.
pub fn build(manifest: &Path) -> Result<(), CargoError> {
    let output = Command::new("cargo")
        .arg("build")
        .arg("--manifest-path")
        .arg(manifest)
        .current_dir(manifest.parent().unwrap())
        .output()?;
    if !output.status.success() {
        return Err(CargoError::Build {
            manifest: manifest.to_owned(),
            stderr: String::from_utf8_lossy(&output.stderr).into_owned(),
        });
    }
    Ok(())
}

/// Runs `cargo test <filter>` for the package of `manifest` and returns the
/// number of tests that passed. Kills `cargo` and the test binaries if they
/// run longer than `timeout`.
pub fn test(manifest: &Path, filter: &str, timeout: Duration) -> Result<usize, CargoError> {
    let mut child = Command::new("cargo")
        .arg("test")
        .arg("--manifest-path")
        .arg(manifest)
        .current_dir(manifest.parent().unwrap())
        .arg(filter)
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .process_group(0)
        .spawn()?;
    let read = |mut pipe: Box<dyn Read + Send>| {
        thread::spawn(move || {
            let mut text = String::new();
            let _ = pipe.read_to_string(&mut text);
            text
        })
    };
    let stdout = read(Box::new(child.stdout.take().unwrap()));
    let stderr = read(Box::new(child.stderr.take().unwrap()));

    let start = Instant::now();
    let status = loop {
        if let Some(status) = child.try_wait()? {
            break status;
        }
        if start.elapsed() >= timeout {
            Command::new("kill")
                .arg("-KILL")
                .arg(format!("-{}", child.id()))
                .status()?;
            child.wait()?;
            return Err(CargoError::TestTimeout {
                manifest: manifest.to_owned(),
                filter: filter.to_owned(),
                timeout,
            });
        }
        thread::sleep(Duration::from_millis(100));
    };
    let stdout = stdout.join().unwrap();
    let stderr = stderr.join().unwrap();

    if !status.success() {
        return Err(CargoError::Test {
            manifest: manifest.to_owned(),
            filter: filter.to_owned(),
            stdout,
            stderr,
        });
    }
    // Each test binary prints `test result: ok. <n> passed; ...`.
    Ok(stdout
        .lines()
        .filter_map(|l| l.strip_prefix("test result: ok. "))
        .filter_map(|l| l.split_once(" passed")?.0.parse::<usize>().ok())
        .sum())
}

/// Reads and parses `manifest`.
fn read_manifest(manifest: &Path) -> Result<DocumentMut, CargoError> {
    let text = fs::read_to_string(manifest).map_err(|source| CargoError::ReadManifest {
        manifest: manifest.to_owned(),
        source,
    })?;
    text.parse().map_err(|source| CargoError::ParseManifest {
        manifest: manifest.to_owned(),
        source,
    })
}

/// Returns the `package.name` of `manifest`.
pub fn package_name(manifest: &Path) -> Result<String, CargoError> {
    let doc = read_manifest(manifest)?;
    doc.get("package")
        .and_then(|package| package.get("name"))
        .and_then(|name| name.as_str())
        .map(str::to_owned)
        .ok_or_else(|| CargoError::NoPackageName {
            manifest: manifest.to_owned(),
        })
}

/// Adds the feature `name` with no dependencies to `manifest`, unless it
/// already has a feature of that name.
pub fn add_feature(manifest: &Path, name: &str) -> Result<(), CargoError> {
    let mut doc = read_manifest(manifest)?;

    let features = doc
        .entry("features")
        .or_insert(toml_edit::table())
        .as_table_like_mut()
        .ok_or_else(|| CargoError::FeaturesNotTable {
            manifest: manifest.to_owned(),
        })?;
    if features.contains_key(name) {
        return Ok(());
    }
    features.insert(name, toml_edit::value(Array::new()));

    fs::write(manifest, doc.to_string()).map_err(|source| CargoError::WriteManifest {
        manifest: manifest.to_owned(),
        source,
    })
}

/// Sets `package.version` in `manifest` to `version`.
pub fn set_version(manifest: &Path, version: &str) -> Result<(), CargoError> {
    let mut doc = read_manifest(manifest)?;
    doc["package"]["version"] = toml_edit::value(version);
    fs::write(manifest, doc.to_string()).map_err(|source| CargoError::WriteManifest {
        manifest: manifest.to_owned(),
        source,
    })
}

/// The `overflow-checks` and `debug-assertions` settings that the release
/// profile of the workspace manifest `manifest` gives to the package
/// `package`. `[profile.release.package.<package>]` overrides
/// `[profile.release.package."*"]`, which overrides `[profile.release]`.
/// Both are off if no table sets them.
pub fn release_settings(manifest: &Path, package: &str) -> Result<(bool, bool), CargoError> {
    let doc = read_manifest(manifest)?;
    let release = doc.get("profile").and_then(|p| p.get("release"));
    let packages = release.and_then(|r| r.get("package"));
    let tables = [
        release,
        packages.and_then(|p| p.get("*")),
        packages.and_then(|p| p.get(package)),
    ];
    let setting = |key: &str| {
        tables
            .iter()
            .flatten()
            .filter_map(|t| t.get(key).and_then(|v| v.as_bool()))
            .next_back()
            .unwrap_or(false)
    };
    Ok((setting("overflow-checks"), setting("debug-assertions")))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Writes a library crate named `name` with `src/lib.rs` set to `lib_rs`
    /// into `dir` and returns the path to its `Cargo.toml`.
    fn write_crate(dir: &Path, name: &str, lib_rs: &str) -> PathBuf {
        fs::create_dir_all(dir.join("src")).unwrap();
        fs::write(dir.join("src/lib.rs"), lib_rs).unwrap();
        let manifest = dir.join("Cargo.toml");
        fs::write(
            &manifest,
            format!("[package]\nname = \"{name}\"\nversion = \"0.1.0\"\nedition = \"2024\"\n"),
        )
        .unwrap();
        manifest
    }

    #[test]
    fn workspace_manifest_of_standalone_crate_is_itself() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "solo", "");

        let found = workspace_manifest(&manifest).unwrap();
        assert_eq!(
            fs::canonicalize(found).unwrap(),
            fs::canonicalize(manifest).unwrap()
        );
    }

    #[test]
    fn workspace_manifest_of_member_is_workspace_root() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path().join("Cargo.toml");
        fs::write(&root, "[workspace]\nmembers = [\"member\"]\n").unwrap();
        let member = write_crate(&dir.path().join("member"), "member", "");

        let found = workspace_manifest(&member).unwrap();
        assert_eq!(
            fs::canonicalize(found).unwrap(),
            fs::canonicalize(root).unwrap()
        );
    }

    #[test]
    fn workspace_members_lists_each_crate() {
        let dir = tempfile::tempdir().unwrap();
        fs::write(
            dir.path().join("Cargo.toml"),
            "[workspace]\nmembers = [\"a\", \"b\"]\n",
        )
        .unwrap();
        write_crate(&dir.path().join("a"), "a", "");
        write_crate(&dir.path().join("b"), "b", "");

        let mut members: Vec<PathBuf> = workspace_members(&dir.path().join("Cargo.toml"))
            .unwrap()
            .into_iter()
            .map(|m| fs::canonicalize(m).unwrap())
            .collect();
        members.sort();
        let root = fs::canonicalize(dir.path()).unwrap();
        assert_eq!(members, [root.join("a"), root.join("b")]);
    }

    #[test]
    fn locked_versions_lists_each_version_of_the_package() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "a", "");
        fs::write(
            dir.path().join("Cargo.lock"),
            "version = 4\n\n\
             [[package]]\nname = \"b\"\nversion = \"1.0.0\"\n\n\
             [[package]]\nname = \"c\"\nversion = \"2.0.0\"\n\n\
             [[package]]\nname = \"b\"\nversion = \"2.1.0\"\n",
        )
        .unwrap();

        assert_eq!(locked_versions(&manifest, "b").unwrap(), ["1.0.0", "2.1.0"]);
        assert!(locked_versions(&manifest, "d").unwrap().is_empty());
    }

    #[test]
    fn build_succeeds_on_valid_crate() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "ok", "pub fn f() {}\n");

        build(&manifest).unwrap();
    }

    #[test]
    fn add_feature_creates_features_table() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "a", "");

        add_feature(&manifest, "lusterna").unwrap();

        let doc: DocumentMut = fs::read_to_string(&manifest).unwrap().parse().unwrap();
        let feature = doc["features"]["lusterna"].as_array().unwrap();
        assert!(feature.is_empty());
    }

    #[test]
    fn add_feature_keeps_existing_features_and_comments() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "a", "");
        let mut text = fs::read_to_string(&manifest).unwrap();
        text.push_str("\n[features]\n# a comment\nother = []\n");
        fs::write(&manifest, &text).unwrap();

        add_feature(&manifest, "lusterna").unwrap();

        let new_text = fs::read_to_string(&manifest).unwrap();
        assert!(new_text.starts_with(&text), "{new_text}");
        let doc: DocumentMut = new_text.parse().unwrap();
        assert!(doc["features"]["lusterna"].as_array().unwrap().is_empty());
    }

    #[test]
    fn add_feature_leaves_existing_feature_unchanged() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "a", "");
        let mut text = fs::read_to_string(&manifest).unwrap();
        text.push_str("\n[features]\nlusterna = [\"dep/x\"]\n");
        fs::write(&manifest, &text).unwrap();

        add_feature(&manifest, "lusterna").unwrap();

        assert_eq!(fs::read_to_string(&manifest).unwrap(), text);
    }

    #[test]
    fn release_settings_default_to_off() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = write_crate(dir.path(), "a", "");

        assert_eq!(
            release_settings(&manifest, "fixed").unwrap(),
            (false, false)
        );
    }

    #[test]
    fn release_settings_take_the_most_specific_table() {
        let dir = tempfile::tempdir().unwrap();
        let manifest = dir.path().join("Cargo.toml");
        fs::write(
            &manifest,
            "[profile.release]\noverflow-checks = true\n\
             [profile.release.package.\"*\"]\ndebug-assertions = true\n\
             [profile.release.package.fixed]\noverflow-checks = false\n",
        )
        .unwrap();

        assert_eq!(release_settings(&manifest, "fixed").unwrap(), (false, true));
        assert_eq!(release_settings(&manifest, "other").unwrap(), (true, true));
    }
}
