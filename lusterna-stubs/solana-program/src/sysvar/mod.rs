use crate::program_error::ProgramError;

pub mod clock;

pub trait Sysvar: Sized {
    fn get() -> Result<Self, ProgramError>;
}
