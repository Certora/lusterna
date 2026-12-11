//! Runs translate setup and `extract.sh` on `tests/fixtures/extract`, without
//! agents, and builds the extraction. See `tests/fixtures/extract/README.md`.

mod common;

#[test]
fn extract() {
    let fixture = common::setup_fixture("extract");
    common::extract(&fixture);
    common::build(&fixture);
}
