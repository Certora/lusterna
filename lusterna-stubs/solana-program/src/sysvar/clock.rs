use crate::{clock::Clock, program_error::ProgramError, sysvar::Sysvar};

impl Sysvar for Clock {
    fn get() -> Result<Self, ProgramError> {
        unimplemented!()
    }
}
