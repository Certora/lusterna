use solana_program::{entrypoint::ProgramResult, program_error::ProgramError};

pub fn require(condition: bool) -> ProgramResult {
    if condition {
        Ok(())
    } else {
        Err(ProgramError::InvalidArgument)
    }
}
