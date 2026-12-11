use solana_program::program_error::ProgramError;

/// The Anchor error.
#[derive(Debug)]
pub enum Error {
    ProgramError(ProgramError),
}

impl From<ProgramError> for Error {
    fn from(e: ProgramError) -> Self {
        Error::ProgramError(e)
    }
}
