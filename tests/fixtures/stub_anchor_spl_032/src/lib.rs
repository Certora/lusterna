//! Fixture of `tests/stubbing.rs` for the `anchor-spl` stub in
//! `lusterna-stubs` at version 0.32.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code. The Lean code builds only if
//! `LusternaLib.AnchorSpl.V032` defines every `anchor_spl` item that this crate
//! uses, with the type that Aeneas expects.
//!
//! Each module has the path of a module of the stub and uses the items of
//! that module.

pub mod token;
pub mod token_2022;
pub mod token_interface;
