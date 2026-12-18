use anchor_lang::{prelude::*, system_program};

/// Returns whether the key is the id of the System program, once from
/// `System::id` and once from `system_program::ID`.
pub fn is_system_program(key: &Pubkey) -> (bool, bool) {
    (*key == System::id(), *key == system_program::ID)
}

/// Transfers the lamports from `from` to `to` with a CPI.
pub fn transfer_lamports<'info>(
    program: AccountInfo<'info>,
    from: AccountInfo<'info>,
    to: AccountInfo<'info>,
    lamports: u64,
) -> Result<()> {
    let accounts = system_program::Transfer { from, to };
    system_program::transfer(CpiContext::new(program, accounts), lamports)
}

/// Creates the account `to` with a CPI that the program addresses of
/// `signer_seeds` sign.
pub fn create_account_signed<'info>(
    program: AccountInfo<'info>,
    from: AccountInfo<'info>,
    to: AccountInfo<'info>,
    signer_seeds: &[&[&[u8]]],
    lamports: u64,
    space: u64,
    owner: &Pubkey,
) -> Result<()> {
    let accounts = system_program::CreateAccount { from, to };
    let ctx = CpiContext::new_with_signer(program, accounts, signer_seeds);
    system_program::create_account(ctx, lamports, space, owner)
}

/// Allocates `space` bytes for the account with a CPI.
pub fn allocate_space<'info>(
    program: AccountInfo<'info>,
    account: AccountInfo<'info>,
    space: u64,
) -> Result<()> {
    let accounts = system_program::Allocate {
        account_to_allocate: account,
    };
    system_program::allocate(CpiContext::new(program, accounts), space)
}

/// Assigns the account to `owner` with a CPI.
pub fn assign_owner<'info>(
    program: AccountInfo<'info>,
    account: AccountInfo<'info>,
    owner: &Pubkey,
) -> Result<()> {
    let accounts = system_program::Assign {
        account_to_assign: account,
    };
    system_program::assign(CpiContext::new(program, accounts), owner)
}

/// Clones the value.
pub fn clone_system(system: &System) -> System {
    system.clone()
}
