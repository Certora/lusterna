use solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::Bumps;

/// The context of an instruction handler.
pub struct Context<'a, 'b, 'c, 'info, T: Bumps> {
    /// The id of the program.
    pub program_id: &'a Pubkey,
    /// The accounts of the instruction.
    pub accounts: &'b mut T,
    /// The accounts after those of `accounts`.
    pub remaining_accounts: &'c [AccountInfo<'info>],
    /// The bumps of the accounts with a `bump` constraint.
    pub bumps: T::Bumps,
}
