use solana_program::{program_error::ProgramError, sysvar::Sysvar};

pub mod clock;
pub mod rent;

pub fn get<T: Sysvar>() -> Result<T, ProgramError> {
    T::get()
}
