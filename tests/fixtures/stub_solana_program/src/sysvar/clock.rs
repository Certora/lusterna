use solana_program::{
    clock::{Clock, Slot},
    program_error::ProgramError,
    sysvar::Sysvar,
};

pub fn current_slot() -> Result<Slot, ProgramError> {
    Ok(Clock::get()?.slot)
}
