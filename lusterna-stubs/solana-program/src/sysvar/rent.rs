pub use crate::rent::Rent;
use crate::{program_error::ProgramError, sysvar::Sysvar};

impl Sysvar for Rent {
    fn get() -> Result<Self, ProgramError> {
        unimplemented!()
    }
}
