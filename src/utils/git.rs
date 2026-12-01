use std::{
    ffi::OsStr,
    io,
    path::{Path, PathBuf},
    process::Command,
};

/// The author email of the commits of `commit_all`.
const EMAIL: &str = "lusterna@agent";

#[derive(Debug, thiserror::Error)]
pub enum GitError {
    #[error("failed to run `git`: {0}")]
    Spawn(#[from] io::Error),
    #[error("`git {args}` failed in `{dir}`:\n{stderr}")]
    Failed {
        dir: PathBuf,
        args: String,
        stderr: String,
    },
}

/// Runs `git <args>` in `dir` and returns its trimmed stdout.
fn run(dir: &Path, args: &[&OsStr]) -> Result<String, GitError> {
    let output = Command::new("git").arg("-C").arg(dir).args(args).output()?;
    if !output.status.success() {
        return Err(GitError::Failed {
            dir: dir.to_owned(),
            args: args
                .iter()
                .map(|a| a.to_string_lossy())
                .collect::<Vec<_>>()
                .join(" "),
            stderr: String::from_utf8_lossy(&output.stderr).into_owned(),
        });
    }
    Ok(String::from_utf8_lossy(&output.stdout).trim().to_owned())
}

/// Returns the root of the work tree that contains `dir`.
pub fn toplevel(dir: &Path) -> Result<PathBuf, GitError> {
    run(dir, &["rev-parse".as_ref(), "--show-toplevel".as_ref()]).map(PathBuf::from)
}

/// Returns the name of the branch checked out in `repo`. Fails if `HEAD` is
/// detached.
pub fn current_branch(repo: &Path) -> Result<String, GitError> {
    run(
        repo,
        &["symbolic-ref".as_ref(), "--short".as_ref(), "HEAD".as_ref()],
    )
}

/// Returns the commit hash of `HEAD` in `repo`.
pub fn head_rev(repo: &Path) -> Result<String, GitError> {
    run(repo, &["rev-parse".as_ref(), "HEAD".as_ref()])
}

/// Returns the absolute path of `file` in the git directory of `repo`.
pub fn git_path(repo: &Path, file: &str) -> Result<PathBuf, GitError> {
    run(
        repo,
        &[
            "rev-parse".as_ref(),
            "--path-format=absolute".as_ref(),
            "--git-path".as_ref(),
            file.as_ref(),
        ],
    )
    .map(PathBuf::from)
}

/// Returns the head commit hash of `branch` in `repo`.
pub fn rev_of(repo: &Path, branch: &str) -> Result<String, GitError> {
    run(repo, &["rev-parse".as_ref(), branch.as_ref()])
}

/// Returns the hashes of the commits of `base..HEAD` in `repo` whose author
/// is not Lusterna (author of the commits of `commit_all`).
pub fn commits_by_others(repo: &Path, base: &str) -> Result<Vec<String>, GitError> {
    let out = run(
        repo,
        &[
            "log".as_ref(),
            "--format=%H %ae".as_ref(),
            format!("{base}..HEAD").as_ref(),
        ],
    )?;
    let mut commits = Vec::new();
    for line in out.lines() {
        if let Some((hash, email)) = line.split_once(' ')
            && email != EMAIL
        {
            commits.push(hash.to_owned());
        }
    }
    Ok(commits)
}

/// Sets `HEAD` and the index of `repo` to `commit`. With `hard`, also sets
/// the work tree to `commit` and deletes the untracked files that are not
/// ignored. Without it, keeps the files of the work tree.
pub fn reset(repo: &Path, commit: &str, hard: bool) -> Result<(), GitError> {
    if !hard {
        return run(repo, &["reset".as_ref(), "-q".as_ref(), commit.as_ref()]).map(|_| ());
    }
    run(
        repo,
        &[
            "reset".as_ref(),
            "-q".as_ref(),
            "--hard".as_ref(),
            commit.as_ref(),
        ],
    )?;
    run(repo, &["clean".as_ref(), "-q".as_ref(), "-fd".as_ref()]).map(|_| ())
}

/// Creates the branch `branch` from `start` and checks it out in a new
/// worktree at `path`. Fails if `branch` exists.
pub fn add_worktree(repo: &Path, branch: &str, path: &Path, start: &str) -> Result<(), GitError> {
    run(
        repo,
        &[
            "worktree".as_ref(),
            "add".as_ref(),
            "-b".as_ref(),
            branch.as_ref(),
            path.as_ref(),
            start.as_ref(),
        ],
    )
    .map(|_| ())
}

/// Returns the paths, relative to the root of the work tree, of the files that
/// `commit` tracks and that are deleted in the work tree of `repo`.
pub fn deleted_files(repo: &Path, commit: &str) -> Result<Vec<PathBuf>, GitError> {
    let out = run(
        repo,
        &[
            "diff".as_ref(),
            "--name-only".as_ref(),
            "--no-renames".as_ref(),
            "--diff-filter=D".as_ref(),
            commit.as_ref(),
        ],
    )?;
    Ok(out.lines().map(PathBuf::from).collect())
}

/// Returns the paths, relative to the root of the work tree, of the files that
/// `commit` tracks and that differ from it in the work tree of `repo`.
pub fn changed_files(repo: &Path, commit: &str) -> Result<Vec<PathBuf>, GitError> {
    let out = run(
        repo,
        &[
            "diff".as_ref(),
            "--name-only".as_ref(),
            "--no-renames".as_ref(),
            commit.as_ref(),
        ],
    )?;
    Ok(out.lines().map(PathBuf::from).collect())
}

/// Returns the content of `path`, relative to the root of the work tree, at
/// `commit` in `repo`, without leading and trailing whitespace.
pub fn show_file(repo: &Path, commit: &str, path: &Path) -> Result<String, GitError> {
    run(
        repo,
        &[
            "show".as_ref(),
            format!("{commit}:{}", path.display()).as_ref(),
        ],
    )
}

/// Returns the paths, relative to the root of the work tree, of the files that
/// differ from `HEAD` in the work tree of `repo`, including untracked files
/// that are not ignored.
pub fn uncommitted_files(repo: &Path) -> Result<Vec<PathBuf>, GitError> {
    let mut files = changed_files(repo, "HEAD")?;
    let untracked = run(
        repo,
        &[
            "ls-files".as_ref(),
            "--others".as_ref(),
            "--exclude-standard".as_ref(),
            "--full-name".as_ref(),
        ],
    )?;
    files.extend(untracked.lines().map(PathBuf::from));
    Ok(files)
}

/// Returns the files of `uncommitted_files` that are not under `dir`, an
/// absolute path.
pub fn uncommitted_files_outside(repo: &Path, dir: &Path) -> Result<Vec<PathBuf>, GitError> {
    let root = toplevel(repo)?;
    Ok(uncommitted_files(repo)?
        .into_iter()
        .filter(|f| !root.join(f).starts_with(dir))
        .collect())
}

/// Returns whether the work tree of `repo` has no changes, counting untracked
/// files that are not ignored.
pub fn is_clean(repo: &Path) -> Result<bool, GitError> {
    run(repo, &["status".as_ref(), "--porcelain".as_ref()]).map(|out| out.is_empty())
}

/// Stages all changes in `repo`, including untracked files that are not
/// ignored, commits them with `message` as `Lusterna <lusterna@agent>`, and
/// returns the commit hash. Returns `None` if there is nothing to commit.
pub fn commit_all(repo: &Path, message: &str) -> Result<Option<String>, GitError> {
    run(repo, &["add".as_ref(), "--all".as_ref()])?;
    if run(repo, &["status".as_ref(), "--porcelain".as_ref()])?.is_empty() {
        return Ok(None);
    }
    run(
        repo,
        &[
            "-c".as_ref(),
            "user.name=Lusterna".as_ref(),
            "-c".as_ref(),
            format!("user.email={EMAIL}").as_ref(),
            "commit".as_ref(),
            "-m".as_ref(),
            message.as_ref(),
        ],
    )?;
    head_rev(repo).map(Some)
}
