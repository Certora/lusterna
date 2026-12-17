use solana_program_error::ProgramError;
use solana_sysvar::{rent::Rent, Sysvar};

pub fn minimum_balance(data_len: usize) -> Result<u64, ProgramError> {
    Ok(Rent::get()?.minimum_balance(data_len))
}
