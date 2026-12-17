//! Fixture of `tests/stubbing.rs` for the `solana-clock` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-clock` and
//! deletes the types of the stub from `Types.lean`, so the Lean code builds
//! only if `LusternaLib` defines every `solana_clock` item that this crate
//! uses, with the type that Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each struct that is in `transparent` of
//! `lusterna-stubs/stubs.toml` with a struct literal. A field that
//! `LusternaLib` lacks, has in addition or has with another type then fails
//! the Lean build. A new type in `transparent` needs such a function here.
//!
//! Note: This needs to be kept in sync with the solana_clock stub and the
//! corresponding Lean models in LusternaLib.

use solana_clock::{Clock, Epoch, Slot, UnixTimestamp};

/// Builds a `Clock` from a value for each field.
pub fn clock(
    slot: Slot,
    epoch_start_timestamp: UnixTimestamp,
    epoch: Epoch,
    leader_schedule_epoch: Epoch,
    unix_timestamp: UnixTimestamp,
) -> Clock {
    Clock {
        slot,
        epoch_start_timestamp,
        epoch,
        leader_schedule_epoch,
        unix_timestamp,
    }
}

/// Reads every field of a `Clock`.
pub fn fields(clock: &Clock) -> (Slot, UnixTimestamp, Epoch, Epoch, UnixTimestamp) {
    (
        clock.slot,
        clock.epoch_start_timestamp,
        clock.epoch,
        clock.leader_schedule_epoch,
        clock.unix_timestamp,
    )
}

pub fn clone_clock(clock: &Clock) -> Clock {
    clock.clone()
}

pub fn same_clock(a: &Clock, b: &Clock) -> bool {
    a == b
}

pub fn default_clock() -> Clock {
    Clock::default()
}
