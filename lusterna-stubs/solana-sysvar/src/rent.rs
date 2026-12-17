use crate::Sysvar;
use solana_program_error::ProgramError;

pub use solana_rent::Rent;

impl Sysvar for Rent {
    fn get() -> Result<Self, ProgramError> {
        unimplemented!()
    }
}
