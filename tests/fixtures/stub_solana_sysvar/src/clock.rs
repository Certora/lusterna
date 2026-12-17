use solana_clock::Slot;
use solana_program_error::ProgramError;
use solana_sysvar::{clock::Clock, Sysvar};

pub fn current_slot() -> Result<Slot, ProgramError> {
    Ok(Clock::get()?.slot)
}
