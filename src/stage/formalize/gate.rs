//! Gate checks of the formalize stage, in order:
//!
//! 1. Only files under `Spec/` differ from `HEAD`.
//! 2. The submission has a status for exactly the given properties.
//! 3. `lake build Spec` passes.
//! 4. No labelled theorem has an issue reported by `Lusterna.Spec.check`.
//! 5. The labels match the submission: each label's property is formalized, the
//!    title matches, the theorem is in the reported file, and each property's
//!    labelled theorems are the reported ones.
//! 6. Each formalized invariant has an `induction` entry for its struct, and
//!    each of its `base_cases` and `steps` is called by a labelled theorem of
//!    that invariant.
//! 7. No list of `induction` names a replacement of the translate stage
//!    (`_lusterna`) or a function that Aeneas generated for a loop.
//!
//! Labelled theorem: a theorem tagged `@[lusterna id "title"]`, which states
//! the property with that `id` and `title` in the properties file. Untagged
//! theorems are helper lemmas.

use std::{
    collections::{BTreeMap, BTreeSet},
    fmt, fs, io,
    path::{Path, PathBuf},
};

use serde::{Deserialize, Serialize};

use crate::{
    stage::{
        formalize::{FormalizeSubmission, PropertyFormalizationStatus},
        properties::{Properties, PropertyId, PropertyKind},
    },
    utils::{
        git::{self, GitError},
        lean::{self, LakeError},
        md::{bullet_list, code_list},
        spec_check::{self, Issue, SpecCheckError, TheoremCheck},
    },
};

#[derive(Debug, thiserror::Error)]
pub enum FormalizeGateError {
    #[error("Error running git: {0}")]
    Git(#[from] GitError),
    #[error("IO error: {0}")]
    Io(#[from] io::Error),
    #[error("Lake error: {0}")]
    Lake(#[from] LakeError),
    #[error(transparent)]
    Check(#[from] SpecCheckError),
}

#[derive(Debug, derive_more::Display, Serialize, Deserialize, Clone)]
pub enum FormalizeGateFailure {
    #[display("{} files changed outside Spec/", files.len())]
    ChangedOutsideSpec { files: Vec<PathBuf> },
    #[display("the property statuses of the submission do not match the properties")]
    StatusMismatch {
        missing: Vec<PropertyId>,
        unknown: Vec<PropertyId>,
    },
    #[display("lake build Spec failed")]
    BuildFailed { output: String },
    #[display("{} labelled theorems have issues", theorems.len())]
    IssuesFound { theorems: Vec<(String, Vec<Issue>)> },
    #[display("{} labels do not match the submission", problems.len())]
    LabelMismatch { problems: Vec<LabelProblem> },
    #[display("no induction reported for {}", structs.join(", "))]
    MissingInduction { structs: Vec<String> },
    #[display("{} base cases and steps have no theorem", missing.len())]
    UncoveredInduction { missing: Vec<(PropertyId, String)> },
    #[display("{} names in induction are generated functions", names.len())]
    GeneratedInInduction { names: Vec<String> },
}

/// A mismatch between the `@[lusterna]` labels in `Spec/` and the submission.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub enum LabelProblem {
    /// `theorem` is labelled with `id`, but the submission does not mark `id`
    /// as formalized.
    UnreportedLabel { theorem: String, id: PropertyId },
    /// The label of `theorem` does not have `title`, the title of its
    /// property.
    WrongTitle { theorem: String, title: String },
    /// `theorem` is not in `file`, the file that the submission gives for its
    /// property.
    WrongFile { theorem: String, file: PathBuf },
    /// The submission lists `unlabelled` for property `id`, but they do not
    /// carry its label, and `unreported` carry its label, but the
    /// submission does not list them.
    TheoremsDiffer {
        id: PropertyId,
        unlabelled: Vec<String>,
        unreported: Vec<String>,
    },
}

/// Checks the result of the agent:
///
/// - only files under `Spec/` in `lean_root` differ from `HEAD`
/// - the submission gives a status for every property, and for no other id
/// - `lake build Spec` succeeds in `lean_root`
/// - the theorems in `Spec/` pass `check_theorems`
/// - the submission passes `check_generated`
pub(super) fn run_gate(
    lean_root: &Path,
    properties: &Properties,
    submission: &FormalizeSubmission,
) -> Result<Option<FormalizeGateFailure>, FormalizeGateError> {
    let spec = lean_root.join("Spec").canonicalize()?;

    // Only files under `Spec/` may change
    let files = git::uncommitted_files_outside(lean_root, &spec)?;
    if !files.is_empty() {
        return Ok(Some(FormalizeGateFailure::ChangedOutsideSpec { files }));
    }

    // The submission must give a status for exactly the properties
    // Missing: properties given but not in the submission
    let missing: Vec<PropertyId> = properties
        .0
        .iter()
        .map(|p| p.id)
        .filter(|id| !submission.property_status.contains_key(id))
        .collect();
    // Unknown: properties in the submission no in the given properties
    let unknown: Vec<PropertyId> = submission
        .property_status
        .keys()
        .copied()
        .filter(|id| !properties.0.iter().any(|p| p.id == *id))
        .collect();
    if !missing.is_empty() || !unknown.is_empty() {
        return Ok(Some(FormalizeGateFailure::StatusMismatch {
            missing,
            unknown,
        }));
    }

    // Running `lake build Spec` must succeed in the lean root
    match lean::lake_build(lean_root, &["Spec"]) {
        Ok(_) => (),
        Err(LakeError::Build { output, .. }) => {
            return Ok(Some(FormalizeGateFailure::BuildFailed { output }));
        }
        Err(e) => return Err(e.into()),
    }

    let checks = spec_check::run(lean_root, false)?;
    let loops = get_loops(&fs::read_to_string(lean_root.join("Extraction/Funs.lean"))?);
    Ok(check_theorems(properties, submission, &checks)
        .and_then(|()| check_generated(submission, &loops))
        .err())
}

/// Checks the theorems in `Spec/` against the properties and the submission,
/// and returns the first check that fails.
fn check_theorems(
    properties: &Properties,
    submission: &FormalizeSubmission,
    checks: &[TheoremCheck],
) -> Result<(), FormalizeGateFailure> {
    check_issues(checks)?;
    check_labels(properties, submission, checks)?;
    check_induction(properties, submission, checks)
}

/// Checks that no labelled theorem has an issue.
fn check_issues(checks: &[TheoremCheck]) -> Result<(), FormalizeGateFailure> {
    let thms_with_issues: Vec<(String, Vec<Issue>)> = checks
        .iter()
        .filter(|c| c.id.is_some() && !c.issues.is_empty())
        .map(|c| (c.name.clone(), c.issues.clone()))
        .collect();
    if !thms_with_issues.is_empty() {
        return Err(FormalizeGateFailure::IssuesFound {
            theorems: thms_with_issues,
        });
    }
    Ok(())
}

/// Checks that every label names a property that the submission marks as
/// formalized, has its title, and is on a theorem in the file that the
/// submission gives for it, and that the labelled theorems of each formalized
/// property are the theorems that the submission lists for it.
fn check_labels(
    properties: &Properties,
    submission: &FormalizeSubmission,
    checks: &[TheoremCheck],
) -> Result<(), FormalizeGateFailure> {
    let mut problems = Vec::new();
    let mut labelled: BTreeMap<PropertyId, BTreeSet<&str>> = BTreeMap::new();
    for check in checks {
        // Skip unlabelled theorems (helper lemmas)
        let Some(id) = check.id else {
            continue;
        };
        // The submission must mark the label's property as formalized
        let Some(PropertyFormalizationStatus::Formalized { file, .. }) =
            submission.property_status.get(&id)
        else {
            problems.push(LabelProblem::UnreportedLabel {
                theorem: check.name.clone(),
                id,
            });
            continue;
        };
        // Collect the labelled theorems per property, for the loop below
        labelled.entry(id).or_default().insert(&check.name);
        // The label must have the title of its property
        if let Some(property) = properties.0.iter().find(|p| p.id == id)
            && check.title.as_ref() != Some(&property.title)
        {
            problems.push(LabelProblem::WrongTitle {
                theorem: check.name.clone(),
                title: property.title.clone(),
            });
        }
        // The theorem must be in the module of the reported file,
        // `Spec/A/B.lean` being `Spec.A.B`
        let file_module = file
            .with_extension("")
            .components()
            .map(|c| c.as_os_str().to_string_lossy())
            .collect::<Vec<_>>()
            .join(".");
        if check.module != file_module {
            problems.push(LabelProblem::WrongFile {
                theorem: check.name.clone(),
                file: file.clone(),
            });
        }
    }
    // The labelled theorems of each formalized property must be the reported
    // ones
    for (id, status) in &submission.property_status {
        // Skip skipped properties
        let PropertyFormalizationStatus::Formalized { theorems, .. } = status else {
            continue;
        };
        let reported: BTreeSet<&str> = theorems.iter().map(String::as_str).collect();
        let labelled = labelled.remove(id).unwrap_or_default();
        // Reported theorems without the label, and labelled theorems not
        // reported
        let unlabelled: Vec<String> = reported
            .difference(&labelled)
            .map(|s| s.to_string())
            .collect();
        let unreported: Vec<String> = labelled
            .difference(&reported)
            .map(|s| s.to_string())
            .collect();
        if !unlabelled.is_empty() || !unreported.is_empty() {
            problems.push(LabelProblem::TheoremsDiffer {
                id: *id,
                unlabelled,
                unreported,
            });
        }
    }
    if !problems.is_empty() {
        return Err(FormalizeGateFailure::LabelMismatch { problems });
    }
    Ok(())
}

/// Checks that every formalized invariant property has an `induction` entry
/// for its struct, and for each of its `base_cases` and `steps` a labelled
/// theorem whose triple calls it.
fn check_induction(
    properties: &Properties,
    submission: &FormalizeSubmission,
    checks: &[TheoremCheck],
) -> Result<(), FormalizeGateFailure> {
    let mut structs_without_induction = BTreeSet::new();
    let mut uncovered = Vec::new();
    for property in &properties.0 {
        // Skip rules
        let PropertyKind::Invariant { r#struct } = &property.kind else {
            continue;
        };
        // Skip skipped properties
        let Some(PropertyFormalizationStatus::Formalized { .. }) =
            submission.property_status.get(&property.id)
        else {
            continue;
        };
        // The submission must list the induction of the struct
        let Some(induction) = submission.induction.get(r#struct) else {
            structs_without_induction.insert(r#struct.clone());
            continue;
        };
        // Each base case and step must be the function of a labelled theorem
        // of the property
        for function in induction.base_cases.iter().chain(&induction.steps) {
            if !checks
                .iter()
                .any(|c| c.id == Some(property.id) && c.function.as_ref() == Some(function))
            {
                uncovered.push((property.id, function.clone()));
            }
        }
    }
    if !structs_without_induction.is_empty() {
        return Err(FormalizeGateFailure::MissingInduction {
            structs: structs_without_induction.into_iter().collect(),
        });
    }
    if !uncovered.is_empty() {
        return Err(FormalizeGateFailure::UncoveredInduction { missing: uncovered });
    }

    Ok(())
}

/// Checks that no list of `induction` names a replacement of the translate
/// stage or a function in `loops`.
fn check_generated(
    submission: &FormalizeSubmission,
    loops: &BTreeSet<String>,
) -> Result<(), FormalizeGateFailure> {
    let names: BTreeSet<&String> = submission
        .induction
        .values()
        .flat_map(|i| {
            i.base_cases
                .iter()
                .chain(&i.steps)
                .chain(i.unmodelled_steps.keys())
                .chain(i.helpers.keys())
                .chain(i.helpers.values().flatten())
        })
        .filter(|name| name.ends_with("_lusterna") || loops.contains(*name))
        .collect();
    if names.is_empty() {
        return Ok(());
    }
    Err(FormalizeGateFailure::GeneratedInInduction {
        names: names.into_iter().cloned().collect(),
    })
}

/// Returns the loops from the generated lean file
/// tagged as`@[rust_loop]` or `@[rust_loop_body]`.
fn get_loops(funs: &str) -> BTreeSet<String> {
    let namespace = funs
        .lines()
        .find_map(|l| l.strip_prefix("namespace "))
        .unwrap_or_default()
        .trim();
    funs.split("@[rust_loop")
        .skip(1)
        .filter_map(|tagged| {
            let mut words = tagged.split_whitespace();
            words.find(|w| *w == "def")?;
            words.next()
        })
        .map(|name| format!("{namespace}.{name}"))
        .collect()
}

impl fmt::Display for LabelProblem {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let names = |names: &[String]| {
            names
                .iter()
                .map(|n| format!("`{n}`"))
                .collect::<Vec<_>>()
                .join(", ")
        };
        match self {
            LabelProblem::UnreportedLabel { theorem, id } => write!(
                f,
                "`{theorem}` is labelled with property {id}, which your submission does not mark \
                 as `Formalized`"
            ),
            LabelProblem::WrongTitle { theorem, title } => write!(
                f,
                "the label of `{theorem}` does not have the title of its property, \"{title}\""
            ),
            LabelProblem::WrongFile { theorem, file } => write!(
                f,
                "`{theorem}` is not in `{}`, the file that your submission gives for its property",
                file.display()
            ),
            LabelProblem::TheoremsDiffer {
                id,
                unlabelled,
                unreported,
            } => {
                write!(f, "property {id}:")?;
                if !unlabelled.is_empty() {
                    write!(
                        f,
                        " your submission lists {}, but they do not carry its label;",
                        names(unlabelled)
                    )?;
                }
                if !unreported.is_empty() {
                    write!(
                        f,
                        " {} carry its label, but your submission does not list them;",
                        names(unreported)
                    )?;
                }
                Ok(())
            }
        }
    }
}

impl FormalizeGateFailure {
    pub(super) fn to_feedback_prompt(&self) -> String {
        match self {
            FormalizeGateFailure::ChangedOutsideSpec { files } => format!(
                "These files differ from the last commit, but you may only change files under \
                 `Spec/`:\n\n{}\n\n\
                 Undo your changes to them: restore a changed file with \
                 `git restore --staged --worktree -- ':/<file>'`, and delete a file that you \
                 created.",
                code_list(files.iter().map(|f| f.display()))
            ),
            FormalizeGateFailure::StatusMismatch { missing, unknown } => {
                let ids = |ids: &[PropertyId]| {
                    ids.iter()
                        .map(|id| id.to_string())
                        .collect::<Vec<_>>()
                        .join(", ")
                };
                let mut prompt = "Your submission must give a status for every property in the \
                                  properties file, and for no other id."
                    .to_string();
                if !missing.is_empty() {
                    prompt += &format!("\n\nThese properties have no status: {}.", ids(missing));
                }
                if !unknown.is_empty() {
                    prompt += &format!("\n\nThese ids are not properties: {}.", ids(unknown));
                }
                prompt
            }
            FormalizeGateFailure::BuildFailed { output } => format!(
                "`lake build Spec` failed with this output:\n\n```\n{output}\n```\n\n\
                 Fix the first error and run `lake build Spec` again until it passes.",
            ),
            FormalizeGateFailure::IssuesFound { theorems } => format!(
                "These labelled theorems break the rules of \"The shape of a theorem\":\n\n{}\n\n\
                 The skill `lusterna:aeneas-specs` shows how to fix each problem.",
                bullet_list(theorems.iter().map(|(name, issues)| format!(
                            "`{name}`: {}",
                            issues
                                .iter()
                                .map(Issue::to_string)
                                .collect::<Vec<_>>()
                                .join("; ")
                        )))
            ),
            FormalizeGateFailure::LabelMismatch { problems } => format!(
                "The `@[lusterna]` labels in `Spec/` do not match your submission:\n\n{}\n\n\
                 Fix the labels or the submission so that they agree.",
                bullet_list(problems)
            ),
            FormalizeGateFailure::MissingInduction { structs } => format!(
                "Your submission has no entry in `induction` for these structs of invariant \
                 properties:\n\n{}\n\n\
                 Add the `base_cases` and the `steps` of each struct, under the struct name \
                 exactly as the property gives it.",
                code_list(structs)
            ),
            FormalizeGateFailure::UncoveredInduction { missing } => format!(
                "These functions in `base_cases` or `steps` have no labelled theorem of the \
                 invariant property whose triple calls them directly:\n\n{}\n\n\
                 Write the base case or the induction step for each one, as the skill \
                 `lusterna:invariants` describes.",
                bullet_list(
                    missing
                        .iter()
                        .map(|(id, function)| format!("property {id}: `{function}`"))
                )
            ),
            FormalizeGateFailure::GeneratedInInduction { names } => format!(
                "These names in `induction` are a replacement of the translate stage \
                 (`_lusterna`) or a function that Aeneas generated for a loop:\n\n{}\n\n\
                 Each is part of its original function. List the original instead, and count \
                 a call inside them as a call inside the original.",
                code_list(names)
            ),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::stage::{formalize::Induction, properties::Property};

    fn properties() -> Properties {
        Properties(vec![
            Property {
                id: 1,
                kind: PropertyKind::Rule {
                    fns: vec!["vault::deposit".to_owned()],
                },
                title: "Deposit adds".to_owned(),
                natspec: String::new(),
                locked: true,
            },
            Property {
                id: 2,
                kind: PropertyKind::Invariant {
                    r#struct: "vault::Vault".to_owned(),
                },
                title: "Vault is solvent".to_owned(),
                natspec: String::new(),
                locked: true,
            },
        ])
    }

    fn submission() -> FormalizeSubmission {
        FormalizeSubmission {
            property_status: BTreeMap::from([
                (
                    1,
                    PropertyFormalizationStatus::Formalized {
                        file: PathBuf::from("Spec/DepositAdds.lean"),
                        theorems: vec!["Spec.DepositAdds.adds".to_owned()],
                        exceptions: BTreeMap::new(),
                    },
                ),
                (
                    2,
                    PropertyFormalizationStatus::Formalized {
                        file: PathBuf::from("Spec/Solvent.lean"),
                        theorems: vec![
                            "Spec.Solvent.new".to_owned(),
                            "Spec.Solvent.deposit".to_owned(),
                        ],
                        exceptions: BTreeMap::new(),
                    },
                ),
            ]),
            induction: BTreeMap::from([(
                "vault::Vault".to_owned(),
                Induction {
                    base_cases: vec!["vault.Vault.new".to_owned()],
                    steps: vec!["vault.Vault.deposit".to_owned()],
                    unmodelled_steps: BTreeMap::new(),
                    helpers: BTreeMap::new(),
                },
            )]),
            new_theorems: Vec::new(),
            updated_theorems: Vec::new(),
            removed_theorems: Vec::new(),
        }
    }

    fn check(
        name: &str,
        module: &str,
        id: PropertyId,
        title: &str,
        function: &str,
    ) -> TheoremCheck {
        TheoremCheck {
            name: name.to_owned(),
            module: module.to_owned(),
            id: Some(id),
            title: Some(title.to_owned()),
            function: Some(function.to_owned()),
            issues: Vec::new(),
            axioms: None,
            drops_writes: None,
        }
    }

    fn checks() -> Vec<TheoremCheck> {
        vec![
            check(
                "Spec.DepositAdds.adds",
                "Spec.DepositAdds",
                1,
                "Deposit adds",
                "vault.Vault.deposit",
            ),
            check(
                "Spec.Solvent.new",
                "Spec.Solvent",
                2,
                "Vault is solvent",
                "vault.Vault.new",
            ),
            check(
                "Spec.Solvent.deposit",
                "Spec.Solvent",
                2,
                "Vault is solvent",
                "vault.Vault.deposit",
            ),
        ]
    }

    #[test]
    fn consistent_submission_passes() {
        check_theorems(&properties(), &submission(), &checks()).unwrap();
    }

    #[test]
    fn rejects_issue() {
        let mut checks = checks();
        checks[0].issues = vec![Issue::Vacuous];
        assert!(matches!(
            check_theorems(&properties(), &submission(), &checks),
            Err(FormalizeGateFailure::IssuesFound { .. })
        ));
    }

    #[test]
    fn rejects_label_mismatches() {
        let mut checks = checks();
        checks[0].title = Some("Other".to_owned());
        checks[1].module = "Spec.Other".to_owned();
        checks.push(check("Spec.X.x", "Spec.X", 3, "X", "f"));
        checks.push(check(
            "Spec.Solvent.extra",
            "Spec.Solvent",
            2,
            "Vault is solvent",
            "f",
        ));
        let Err(FormalizeGateFailure::LabelMismatch { problems }) =
            check_theorems(&properties(), &submission(), &checks)
        else {
            panic!("expected a label mismatch");
        };
        assert_eq!(
            problems,
            vec![
                LabelProblem::WrongTitle {
                    theorem: "Spec.DepositAdds.adds".to_owned(),
                    title: "Deposit adds".to_owned(),
                },
                LabelProblem::WrongFile {
                    theorem: "Spec.Solvent.new".to_owned(),
                    file: PathBuf::from("Spec/Solvent.lean"),
                },
                LabelProblem::UnreportedLabel {
                    theorem: "Spec.X.x".to_owned(),
                    id: 3,
                },
                LabelProblem::TheoremsDiffer {
                    id: 2,
                    unlabelled: Vec::new(),
                    unreported: vec!["Spec.Solvent.extra".to_owned()],
                },
            ]
        );
    }

    #[test]
    fn rejects_missing_induction() {
        let mut submission = submission();
        submission.induction.clear();
        assert!(matches!(
            check_theorems(&properties(), &submission, &checks()),
            Err(FormalizeGateFailure::MissingInduction { structs }) if structs == ["vault::Vault"]
        ));
    }

    #[test]
    fn rejects_uncovered_induction() {
        let mut submission = submission();
        let induction = submission.induction.get_mut("vault::Vault").unwrap();
        induction.base_cases.push("vault.Vault.default".to_owned());
        induction.steps.push("vault.Vault.withdraw".to_owned());
        assert!(matches!(
            check_theorems(&properties(), &submission, &checks()),
            Err(FormalizeGateFailure::UncoveredInduction { missing })
                if missing == [
                    (2, "vault.Vault.default".to_owned()),
                    (2, "vault.Vault.withdraw".to_owned()),
                ]
        ));
    }

    #[test]
    fn rejects_generated_in_induction() {
        let loops = get_loops(
            "namespace vault\n\
             @[rust_loop_body]\n\
             def Vault.count_lusterna_loop.body (n : U64) :\n\
             @[rust_loop] def Vault.assert_in_loop_loop (n : U64) :\n\
             def Vault.assert_in_loop (n : U64) :\n",
        );
        assert_eq!(
            loops,
            BTreeSet::from([
                "vault.Vault.assert_in_loop_loop".to_owned(),
                "vault.Vault.count_lusterna_loop.body".to_owned(),
            ])
        );
        let mut submission = submission();
        let induction = submission.induction.get_mut("vault::Vault").unwrap();
        induction
            .steps
            .push("vault.Vault.count_lusterna".to_owned());
        induction
            .steps
            .push("vault.Vault.assert_in_loop".to_owned());
        induction.helpers.insert(
            "vault.Vault.bump".to_owned(),
            vec!["vault.Vault.count_lusterna_loop.body".to_owned()],
        );
        assert!(matches!(
            check_generated(&submission, &loops),
            Err(FormalizeGateFailure::GeneratedInInduction { names })
                if names == [
                    "vault.Vault.count_lusterna",
                    "vault.Vault.count_lusterna_loop.body",
                ]
        ));
    }
}
