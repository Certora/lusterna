use crate::program_error::ProgramError;

pub mod clock;
pub mod rent;

pub trait Sysvar: Sized {
    fn get() -> Result<Self, ProgramError>;
}
