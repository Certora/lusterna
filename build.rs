use std::path::Path;

#[allow(dead_code)]
#[path = "src/utils/git.rs"]
mod git;

/// Sets the compile-time variable `var` to the `HEAD` commit of the repository
/// at `dir`, and reruns the build script when `HEAD` moves.
fn record_head(dir: &Path, var: &str) {
    // Cargo does not watch `.git`, so a commit that changes no source file would not rerun the script
    for file in ["HEAD", "logs/HEAD"] {
        if let Ok(path) = git::git_path(dir, file) {
            println!("cargo:rerun-if-changed={}", path.display());
        }
    }
    let rev = git::head_rev(dir).unwrap_or_else(|_| "unknown".to_owned());
    println!("cargo:rustc-env={var}={rev}");
}

fn main() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    record_head(root, "LUSTERNA_COMMIT");
    record_head(&root.join("deps/aeneas"), "LUSTERNA_AENEAS_REV");
}
