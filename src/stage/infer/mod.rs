mod gate;

use std::{convert::Infallible, path::PathBuf};

use schemars::JsonSchema;
use serde::{Deserialize, Serialize};

use crate::{
    config::Platform,
    stage::{Never, Stage, StageName, infer::gate::run_gate, properties::Properties},
};

const BRIEFING: &str = include_str!("res/briefing.md");

const BASE_PROMPT_TEMPLATE: &str = include_str!("res/prompt.md");

const JUDGE_PROMPT_TEMPLATE: &str = include_str!("res/judge.md");

const DEFI_PROPERTY_CLASSES_SKILL: &str = include_str!("res/defi-property-classes.md");

const SOLANA_PROPERTY_CLASSES_SKILL: &str = include_str!("res/solana-property-classes.md");

#[derive(Serialize, Deserialize)]
pub struct InferStageInput {
    /// Absolute path to the root of the crate.
    pub crate_root: PathBuf,
    pub existing_properties: Properties,
    pub existing_entrypoints: Vec<String>,
    pub design_doc: Option<PathBuf>,
    /// The most properties that the stage adds. No limit if `None`.
    pub max_inferred_properties: Option<usize>,
    pub platform: Platform,
}

#[derive(Debug, Serialize, Deserialize, JsonSchema, Clone)]
pub struct InferStageSubmission {
    pub properties: Properties,
    pub entrypoints: Vec<String>,
    /// The design document that you used, relative to the workspace root.
    /// `null` if you used none.
    pub design_doc: Option<PathBuf>,
}

#[derive(Serialize, Deserialize)]
pub struct InferStage {
    crate_root: PathBuf,
    existing_props: Properties,
    existing_eps: Vec<String>,
    design_doc: Option<PathBuf>,
    max_inferred_properties: Option<usize>,
    platform: Platform,
}

impl Stage for InferStage {
    const NAME: super::StageName = StageName::Infer;

    type Input = InferStageInput;

    type Submission = InferStageSubmission;

    type Blocker = Never;

    type GateFailure = gate::InferGateFailure;

    type GateExecutionError = Infallible;

    type SetupError = Infallible;

    fn setup(input: Self::Input) -> Result<Self, Self::SetupError> {
        // We do not need a setup
        Ok(Self {
            crate_root: input.crate_root,
            existing_props: input.existing_properties,
            existing_eps: input.existing_entrypoints,
            design_doc: input.design_doc,
            max_inferred_properties: input.max_inferred_properties,
            platform: input.platform,
        })
    }

    fn base_prompt(&self) -> String {
        let design_doc = match &self.design_doc {
            Some(path) => format!("`{}`", path.display()),
            None => "none".to_owned(),
        };
        let entrypoints = if self.existing_eps.is_empty() {
            "none".to_owned()
        } else {
            self.existing_eps
                .iter()
                .map(|e| format!("`{e}`"))
                .collect::<Vec<_>>()
                .join(", ")
        };
        BASE_PROMPT_TEMPLATE
            .replace("{design_doc}", &design_doc)
            .replace("{entrypoints}", &entrypoints)
            .replace(
                "{properties}",
                &serde_json::to_string_pretty(&self.existing_props)
                    .expect("the properties serialize"),
            )
    }

    fn briefing(&self) -> String {
        let (property_limit, limit_condition) = self
            .max_inferred_properties
            .map(|max| {
                (
                    format!(
                        "\n\nThen keep at most {max} new properties: the {max} whose violation \
                         does the most harm to a user of the program. Remove the others."
                    ),
                    format!("\n- At most {max} properties are new."),
                )
            })
            .unwrap_or_default();
        BRIEFING
            .replace("{crate_root}", &self.crate_root.display().to_string())
            .replace("{property_limit}", &property_limit)
            .replace("{limit_condition}", &limit_condition)
            .replace(
                "{skills}",
                match &self.platform {
                    Platform::Generic => "",
                    Platform::Solana => {
                        " Before you draft, work through the skills \
                         `lusterna:defi-property-classes` and `lusterna:solana-property-classes`."
                    }
                },
            )
            .replace(
                "{entrypoint_rules}",
                match &self.platform {
                    Platform::Generic => "",
                    Platform::Solana => {
                        "\n4. Do not name a function that takes the accounts of an instruction, \
                         or a module that contains one. Such a function has an account type in \
                         a parameter or as its return type. An account type is `AccountInfo` or \
                         a type that holds one. A shared reference to an `AccountInfo`, or to a \
                         slice of them, is not an account type.\n\
                         5. If a function that 1 or 2 needs is called only from a function that \
                         takes an account type, name the called function. If the struct is \
                         created or changed in the body of a function that takes an account \
                         type, leave that function out."
                    }
                },
            )
            .replace(
                "{failed_call_rule}",
                match &self.platform {
                    Platform::Generic => "",
                    Platform::Solana => {
                        " A natspec says that a call fails, and does not say what a failed call \
                         leaves unchanged: a failed instruction changes no account."
                    }
                },
            )
            .replace(
                "{entrypoint_conditions}",
                match &self.platform {
                    Platform::Generic => "",
                    Platform::Solana => {
                        "\n- No entrypoint that you add names a function that takes an account \
                         type, or a module that contains one."
                    }
                },
            )
    }

    fn skills(&self) -> Vec<(&'static str, String)> {
        match &self.platform {
            Platform::Generic => Vec::new(),
            Platform::Solana => vec![
                (
                    "defi-property-classes",
                    DEFI_PROPERTY_CLASSES_SKILL.to_owned(),
                ),
                (
                    "solana-property-classes",
                    SOLANA_PROPERTY_CLASSES_SKILL.to_owned(),
                ),
            ],
        }
    }

    fn feedback_prompt(gate_failed: &Self::GateFailure) -> String {
        gate_failed.to_feedback_prompt()
    }

    fn gate_check(
        &self,
        submission: &Self::Submission,
    ) -> Result<Option<Self::GateFailure>, Self::GateExecutionError> {
        Ok(run_gate(
            submission,
            &self.existing_props,
            &self.existing_eps,
            self.max_inferred_properties,
        ))
    }

    fn judge_prompt(&self, submission: &Self::Submission) -> Option<String> {
        Some(
            JUDGE_PROMPT_TEMPLATE
                .replace("{crate_root}", &self.crate_root.display().to_string())
                .replace(
                    "{platform_kinds}",
                    match &self.platform {
                        Platform::Generic => "",
                        Platform::Solana => {
                            "\n- `unsupported_entrypoint`: an entrypoint that the agent added \
                             names a function that takes an account type, or a module that \
                             contains one. The briefing says what an account type is. Read the \
                             signature. In the fix, name the functions that it calls and that \
                             the properties need. Do not report `not_covered` for a function \
                             that takes an account type.\n\
                             - `failed_call_effects`: the natspec says what a failing call \
                             leaves unchanged. In the fix, say only that the call fails."
                        }
                    },
                )
                .replace("{briefing}", &self.briefing())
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

    fn stage(platform: Platform) -> InferStage {
        InferStage {
            crate_root: PathBuf::from("/c"),
            existing_props: Properties::default(),
            existing_eps: vec!["crate::vault".to_owned()],
            design_doc: Some(PathBuf::from("docs/design.md")),
            max_inferred_properties: None,
            platform,
        }
    }

    #[test]
    fn base_prompt_fills_every_placeholder() {
        let prompt = stage(Platform::Generic).base_prompt();

        assert_no_placeholders(&prompt, &[]);
        assert!(prompt.contains("`crate::vault`"));
        assert!(prompt.contains("`docs/design.md`"));
    }

    #[test]
    fn briefing_fills_every_placeholder() {
        for platform in [Platform::Generic, Platform::Solana] {
            let briefing = stage(platform).briefing();

            assert_no_placeholders(&briefing, &[]);
            assert!(briefing.contains("/c"));
        }
    }

    #[test]
    fn briefing_states_the_property_limit() {
        let briefing = InferStage {
            max_inferred_properties: Some(3),
            ..stage(Platform::Generic)
        }
        .briefing();

        assert!(briefing.contains("keep at most 3 new properties"));
        assert!(briefing.contains("\n- At most 3 properties are new."));
    }

    #[test]
    fn judge_prompt_fills_every_placeholder() {
        let submission = InferStageSubmission {
            properties: Properties::default(),
            entrypoints: vec!["crate::vault".to_owned()],
            design_doc: None,
        };
        for platform in [Platform::Generic, Platform::Solana] {
            let prompt = stage(platform).judge_prompt(&submission).unwrap();

            assert_no_placeholders(&prompt, &[]);
            assert!(prompt.contains(&serde_json::to_string_pretty(&submission).unwrap()));
        }
    }
}
