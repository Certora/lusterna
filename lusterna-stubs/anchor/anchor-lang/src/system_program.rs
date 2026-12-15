//! The System program and the CPIs into it.

use solana_program::pubkey::Pubkey;

pub use solana_program::system_program::ID;

use crate::Id;

/// The System program.
#[derive(Debug, Clone)]
pub struct System;

impl Id for System {
    fn id() -> Pubkey {
        unimplemented!()
    }
}
