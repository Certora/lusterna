mod gate;
mod setup;
pub mod stubs;
mod submission;

use std::path::{Path, PathBuf};

use serde::{Deserialize, Serialize};

use crate::{
    config::Platform,
    stage::{
        Stage, StageName,
        translate::{gate::TranslateGateError, setup::TranslateSetupOutcome},
    },
    utils::md,
};

pub use {
    gate::TranslateGateFailure,
    setup::TranslateSetupErr,
    stubs::StubsError,
    submission::{TranslateBlocker, TranslateSubmission},
};

/// Logs at info level with the translate stage's name as the log target.
macro_rules! translate_info {
    ($($arg:tt)+) => {
        $crate::log::stage_info!(
            <$crate::stage::translate::TranslateStage as $crate::stage::Stage>::NAME,
            $($arg)+
        )
    };
}
use translate_info;

/// The agent briefing of the translate stage, with `{crate_root}`,
/// `{entrypoints}` and `{opaque}` standing for the crate root and the
/// Markdown lists of the Charon `--start-from` and `--opaque` patterns, and
/// `{solana_skill}` standing for the sentence that names the skill
/// `solana-translate`, or nothing.
const BRIEFING_TEMPLATE: &str = include_str!("res/briefing.md");

/// The first prompt of the translate stage, with `{crate_root}` standing for
/// the crate root.
const BASE_PROMPT_TEMPLATE: &str = include_str!("res/prompt.md");

/// The `SKILL.md` of the skill `aeneas-recipes`, with `{aeneas_root}`
/// standing for the Aeneas checkout.
const AENEAS_RECIPES_SKILL: &str = include_str!("res/aeneas-recipes.md");

/// The `SKILL.md` of the skill `solana-translate`, with
/// `{lusterna_lib_root}` standing for `LUSTERNA_LIB` and `{replaced_crates}`
/// for the list of the crates that `lusterna-stubs` replaces.
const SOLANA_TRANSLATE_SKILL: &str = include_str!("res/solana-translate.md");

/// The Lean package `LusternaLib`.
const LUSTERNA_LIB: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/lusterna-lib");

/// The Lean package `LusternaSpec`.
const LUSTERNA_SPEC: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/lusterna-spec");

/// The judge prompt of the translate stage, with `{crate_root}`,
/// `{setup_commit}`, `{briefing}`, `{skills}` and `{submission}` standing for
/// the crate root, the hash of the setup commit, the agent briefing, the
/// `SKILL.md` content of the agent's skills and the agent's submission.
const JUDGE_PROMPT_TEMPLATE: &str = include_str!("res/judge.md");

/// The default Charon `--opaque` patterns, one per line.
pub const DEFAULT_OPAQUE: &str = include_str!("res/default-opaque.txt");

/// The default Charon `--opaque` patterns for crates that depend on
/// `solana-program`, one per line.
const SOLANA_OPAQUE: &str = include_str!("res/solana-opaque.txt");

/// The default Charon `--opaque` patterns for crates that depend on
/// `solana-program`: `SOLANA_OPAQUE` and the items of the crates that
/// `stubs` replace.
pub fn solana_opaque(stubs: &[stubs::Stub]) -> Vec<String> {
    SOLANA_OPAQUE
        .lines()
        .map(str::to_owned)
        .chain(stubs::opaque_patterns(stubs))
        .collect()
}

/// `setup::run_setup`, for the tests that extract the fixtures in
/// `tests/fixtures`
#[cfg(feature = "test-extraction")]
pub fn run_setup(input: &TranslateInput) -> Result<TranslateSetupOutcome, TranslateSetupErr> {
    setup::run_setup(input)
}

#[derive(Serialize, Deserialize, Clone)]
pub struct TranslateInput {
    /// Absolute path to the workspace of the Rust project.
    pub workspace_root: PathBuf,
    /// Absolute path to the crate: `workspace_root`, or a directory inside it.
    pub crate_root: PathBuf,

    /// The entrypoint pattern passed to Aeneas/Charon to be translated
    pub entrypoints: Vec<String>,

    /// The opaque pattern passed to Aeneas/Charon to left opaque
    pub opaque: Vec<String>,

    /// Absolute path to the Aeneas checkout
    pub aeneas_root: PathBuf,

    pub solanlib_root: PathBuf,

    /// The Lean toolchain of the Aeneas checkout, as in its
    /// `backends/lean/lean-toolchain`
    pub lean_toolchain: String,

    /// The platform of the crate
    pub platform: Platform,

    /// The stubs that replace crates in the Charon build
    pub stubs: Vec<stubs::Stub>,
}

#[derive(Serialize, Deserialize, Clone)]
pub struct TranslateStage {
    setup_outcome: TranslateSetupOutcome,
    input: TranslateInput,
}

/// Returns the first prompt for the crate at `crate_root`.
fn make_base_prompt(crate_root: &Path) -> String {
    BASE_PROMPT_TEMPLATE.replace("{crate_root}", &crate_root.display().to_string())
}

/// Returns the agent briefing for the crate at `crate_root` and the given
/// Charon `--start-from` and `--opaque` patterns.
///
/// `crate_root` must not contain `{entrypoints}` or `{opaque}`, and the
/// entrypoints must not contain `{opaque}`, because each value is inserted
/// before the next placeholder is replaced.
fn make_briefing(
    crate_root: &Path,
    entrypoints: &[String],
    opaque: &[String],
    platform: &Platform,
) -> String {
    let list = |patterns: &[String]| {
        if patterns.is_empty() {
            return "(none)".to_owned();
        }
        md::code_list(patterns)
    };
    BRIEFING_TEMPLATE
        .replace("{crate_root}", &crate_root.display().to_string())
        .replace("{entrypoints}", &list(entrypoints))
        .replace("{opaque}", &list(opaque))
        .replace(
            "{solana_skill}",
            match platform {
                Platform::Generic => "",
                Platform::Solana => " Also read the skill `lusterna:solana-translate`.",
            },
        )
}

impl Stage for TranslateStage {
    type Input = TranslateInput;

    type Submission = TranslateSubmission;

    type Blocker = TranslateBlocker;

    type GateFailure = TranslateGateFailure;

    type GateExecutionError = TranslateGateError;

    type SetupError = TranslateSetupErr;

    const NAME: super::StageName = StageName::Translate;

    fn setup(input: Self::Input) -> Result<Self, Self::SetupError> {
        let setup_outcome = setup::run_setup(&input)?;
        Ok(Self {
            setup_outcome,
            input: input.clone(),
        })
    }

    fn base_prompt(&self) -> String {
        make_base_prompt(&self.input.crate_root)
    }

    fn feedback_prompt(gate_error: &Self::GateFailure) -> String {
        gate_error.to_feedback_prompt()
    }

    fn gate_check(
        &self,
        _submission: &TranslateSubmission,
    ) -> Result<Option<TranslateGateFailure>, TranslateGateError> {
        let setup_outcome = &self.setup_outcome;

        gate::run_gate(&self.input, setup_outcome)
    }

    fn briefing(&self) -> String {
        let crate_root = &self.input.crate_root;
        make_briefing(
            crate_root,
            &self.input.entrypoints,
            &self.input.opaque,
            &self.input.platform,
        )
    }

    fn skills(&self) -> Vec<(&'static str, String)> {
        let mut skills = vec![(
            "aeneas-recipes",
            AENEAS_RECIPES_SKILL.replace(
                "{aeneas_root}",
                &self.input.aeneas_root.display().to_string(),
            ),
        )];
        if let Platform::Solana = &self.input.platform {
            let replaced = self
                .input
                .stubs
                .iter()
                .map(|r| format!("`{}`", r.krate))
                .collect::<Vec<_>>()
                .join(", ");
            skills.push((
                "solana-translate",
                SOLANA_TRANSLATE_SKILL
                    .replace("{lusterna_lib_root}", LUSTERNA_LIB)
                    .replace("{replaced_crates}", &replaced),
            ));
        }
        skills
    }

    fn judge_prompt(&self, submission: &TranslateSubmission) -> Option<String> {
        let setup_outcome = &self.setup_outcome;

        Some(
            JUDGE_PROMPT_TEMPLATE
                .replace("{crate_root}", &self.input.crate_root.display().to_string())
                .replace("{setup_commit}", &setup_outcome.setup_commit)
                .replace("{briefing}", &self.briefing())
                .replace(
                    "{skills}",
                    &self
                        .skills()
                        .into_iter()
                        .map(|(_, content)| content)
                        .collect::<Vec<_>>()
                        .join("\n\n"),
                )
                .replace(
                    "{submission}",
                    &serde_json::to_string_pretty(submission).expect("the submission serializes"),
                ),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::stage::assert_no_placeholders;

    /// Aeneas text in the skill `aeneas-recipes`
    const PROMOTED_CONST: &str = "{promoted_const}";

    fn stage(platform: Platform) -> TranslateStage {
        TranslateStage {
            setup_outcome: TranslateSetupOutcome {
                extraction_script: PathBuf::from("/c/lusterna/extract.sh"),
                lean_root: PathBuf::from("/c/lusterna/lean"),
                setup_commit: "abc123".to_owned(),
            },
            input: TranslateInput {
                workspace_root: PathBuf::from("/c"),
                crate_root: PathBuf::from("/c"),
                entrypoints: vec!["crate::vault".to_owned()],
                opaque: vec!["core::fmt".to_owned()],
                aeneas_root: PathBuf::from("/aeneas"),
                solanlib_root: PathBuf::from("/solanalib"),
                lean_toolchain: "leanprover/lean4:v4.0.0".to_owned(),
                platform,
                stubs: Vec::new(),
            },
        }
    }

    #[test]
    fn base_prompt_fills_every_placeholder() {
        let prompt = stage(Platform::Generic).base_prompt();

        assert_no_placeholders(&prompt, &[]);
        assert!(prompt.contains("/c"));
    }

    #[test]
    fn briefing_fills_every_placeholder() {
        for platform in [Platform::Generic, Platform::Solana] {
            let briefing = stage(platform).briefing();

            assert_no_placeholders(&briefing, &[]);
            assert!(briefing.contains("- `crate::vault`"));
            assert!(briefing.contains("- `core::fmt`"));
        }
    }

    #[test]
    fn skills_fill_every_placeholder() {
        let skills = stage(Platform::Solana).skills();

        let (_, recipes) = &skills[0];
        assert_no_placeholders(recipes, &[PROMOTED_CONST]);
        assert!(recipes.contains("/aeneas"));
        let (_, solana) = &skills[1];
        assert_no_placeholders(solana, &[]);
    }

    #[test]
    fn judge_prompt_fills_every_placeholder() {
        let submission = TranslateSubmission {
            extract_changes: Vec::new(),
            rust_changes: Vec::new(),
            lean_definitions: Vec::new(),
            kept_axioms: Vec::new(),
            unmatched_opaque_patterns: Vec::new(),
            notes: Vec::new(),
        };
        for platform in [Platform::Generic, Platform::Solana] {
            let prompt = stage(platform).judge_prompt(&submission).unwrap();

            assert_no_placeholders(&prompt, &[PROMOTED_CONST]);
            assert!(prompt.contains("abc123"));
        }
    }
}
