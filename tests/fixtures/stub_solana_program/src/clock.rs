use solana_program::clock::{Clock, Epoch, Slot, UnixTimestamp};

pub fn clock_at(slot: Slot, epoch: Epoch, unix_timestamp: UnixTimestamp) -> Clock {
    Clock {
        slot,
        epoch_start_timestamp: unix_timestamp,
        epoch,
        leader_schedule_epoch: epoch,
        unix_timestamp,
    }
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

pub fn seconds_into_epoch(clock: &Clock) -> UnixTimestamp {
    clock.unix_timestamp - clock.epoch_start_timestamp
}
