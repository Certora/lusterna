//! Stub of the `solana-clock` crate, versions 2.1 to 3.2.0, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-clock`. The types are written out.
//!
//! # Items
//!
//! The stub has these items of `solana_clock`:
//!
//! - `Clock` with `Clone`, `Debug`, `Default`, `PartialEq` and `Eq`
//! - `Slot`, `Epoch` and `UnixTimestamp`
//!
//! # Changes
//!
//! These items differ from `solana_clock` in more than their bodies:
//!
//! - The features `sysvar` and `wincode` exist in every version, where the
//!   real crate has `sysvar` from 2.1.1 on and `wincode` from 3.1 on.

pub type Slot = u64;
pub type Epoch = u64;
pub type UnixTimestamp = i64;

#[repr(C)]
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Clock {
    pub slot: Slot,
    pub epoch_start_timestamp: UnixTimestamp,
    pub epoch: Epoch,
    pub leader_schedule_epoch: Epoch,
    pub unix_timestamp: UnixTimestamp,
}
