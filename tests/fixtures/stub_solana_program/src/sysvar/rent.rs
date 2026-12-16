use solana_program::{program_error::ProgramError, rent::Rent, sysvar::Sysvar};

pub fn minimum_balance(data_len: usize) -> Result<u64, ProgramError> {
    Ok(Rent::get()?.minimum_balance(data_len))
}
