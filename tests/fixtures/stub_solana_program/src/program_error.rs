use solana_program::program_error::ProgramError;

pub fn custom_code(error: &ProgramError) -> Option<u32> {
    match error {
        ProgramError::Custom(code) => Some(*code),
        _ => None,
    }
}

pub fn is_insufficient_funds(error: &ProgramError) -> bool {
    *error == ProgramError::InsufficientFunds
}
