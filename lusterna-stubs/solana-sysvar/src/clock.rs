use crate::Sysvar;
use solana_program_error::ProgramError;

pub use solana_clock::Clock;

impl Sysvar for Clock {
    fn get() -> Result<Self, ProgramError> {
        unimplemented!()
    }
}
