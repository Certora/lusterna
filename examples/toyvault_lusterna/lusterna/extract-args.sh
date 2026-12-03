# Extra arguments that `extract.sh` passes to `charon`, to `cargo` (after
# `--`) and to `aeneas`.
EXTRA_CHARON_ARGS=(
  '--include' 'anchor_lang::error::ERROR_CODE_OFFSET'
  '--include' 'anchor_lang::error::{core::convert::From<anchor_lang::error::Error, anchor_lang::error::AnchorError>}::from'
)
EXTRA_CARGO_ARGS=('--target-dir' 'target/lusterna-charon')
EXTRA_AENEAS_ARGS=()
