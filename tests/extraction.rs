//! Runs translate setup and `extract.sh` on `tests/fixtures/extract`, without
//! agents, and builds the extraction. See `tests/fixtures/extract/README.md`.

mod common;

use common::{extract_and_build, setup_fixture};

#[test]
fn extract() {
    extract_and_build(&setup_fixture("extract"));
}
