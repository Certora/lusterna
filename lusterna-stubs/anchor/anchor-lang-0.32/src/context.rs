use crate::solana_program::{account_info::AccountInfo, pubkey::Pubkey};

use crate::{Bumps, ToAccountInfos, ToAccountMetas};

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

impl<'a, 'b, 'c, 'info, T: Bumps> Context<'a, 'b, 'c, 'info, T> {
    pub fn new(
        _program_id: &'a Pubkey,
        _accounts: &'b mut T,
        _remaining_accounts: &'c [AccountInfo<'info>],
        _bumps: T::Bumps,
    ) -> Self {
        unimplemented!()
    }
}

/// The context of a CPI.
pub struct CpiContext<'a, 'b, 'c, 'info, T>
where
    T: ToAccountMetas + ToAccountInfos<'info>,
{
    /// The accounts of the instruction.
    pub accounts: T,
    /// The accounts after those of `accounts`.
    pub remaining_accounts: Vec<AccountInfo<'info>>,
    /// The program that the CPI calls.
    pub program: AccountInfo<'info>,
    /// The seeds of the program addresses that sign the CPI.
    pub signer_seeds: &'a [&'b [&'c [u8]]],
}

impl<'a, 'b, 'c, 'info, T> CpiContext<'a, 'b, 'c, 'info, T>
where
    T: ToAccountMetas + ToAccountInfos<'info>,
{
    pub fn new(_program: AccountInfo<'info>, _accounts: T) -> Self {
        unimplemented!()
    }

    #[must_use]
    pub fn new_with_signer(
        _program: AccountInfo<'info>,
        _accounts: T,
        _signer_seeds: &'a [&'b [&'c [u8]]],
    ) -> Self {
        unimplemented!()
    }

    #[must_use]
    pub fn with_signer(self, _signer_seeds: &'a [&'b [&'c [u8]]]) -> Self {
        unimplemented!()
    }

    #[must_use]
    pub fn with_remaining_accounts(self, _ra: Vec<AccountInfo<'info>>) -> Self {
        unimplemented!()
    }
}
