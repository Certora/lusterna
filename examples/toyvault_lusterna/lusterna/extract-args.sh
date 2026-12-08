# Extra arguments that `extract.sh` passes to `charon`, to `cargo` (after
# `--`) and to `aeneas`.
EXTRA_CHARON_ARGS=(
  --include 'anchor_lang::error::ERROR_CODE_OFFSET'
  --include 'anchor_lang::error::_::from'
  --include 'solana_program::pubkey::_::clone'
)
EXTRA_CARGO_ARGS=(--target-dir target/lusterna)
EXTRA_AENEAS_ARGS=()
