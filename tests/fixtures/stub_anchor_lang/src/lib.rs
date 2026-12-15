//! An Anchor program that exercises the `anchor-lang` stub.
//!
//! `tests/stubbing.rs` checks that it translates against the `anchor-lang`
//! stub and that its Lean code builds with no definition written for an
//! `anchor_lang` item.

use anchor_lang::prelude::*;

declare_id!("US517G5965aydkZ46HS38QLi7UQiSojurfbQfKCELFx");

#[program]
pub mod stub_anchor_lang {
    use super::*;

    /// Does nothing.
    pub fn initialize(_ctx: Context<Initialize>) -> Result<()> {
        Ok(())
    }

    /// Fails unless the amount is 1 and the first remaining account is this
    /// program.
    pub fn guard(ctx: Context<Initialize>, amount: u64) -> Result<()> {
        require!(amount > 0, GuardError::AmountZero);
        require_eq!(amount, 1);
        let first = &ctx.remaining_accounts[0];
        require_keys_eq!(*first.key, crate::ID, GuardError::Unauthorized);
        if first.is_writable {
            return err!(GuardError::Unauthorized);
        }
        Ok(())
    }

    /// Returns the lamports of the first remaining account.
    pub fn lamports(ctx: Context<Initialize>) -> Result<u64> {
        let first = &ctx.remaining_accounts[0];
        let lamports = first.try_borrow_lamports()?;
        Ok(**lamports)
    }

    /// Returns the key of the authority. Fails unless the authority signed.
    pub fn authority(ctx: Context<Authorized>) -> Result<Pubkey> {
        let authority = &ctx.accounts.authority;
        require!(authority.is_signer, GuardError::Unauthorized);
        let info = authority.to_account_info();
        require_keys_eq!(authority.key(), *info.key);
        Ok(authority.key())
    }

    /// Returns the lamports of the payer. Fails if the payer is the
    /// recipient, or if the recipient is not writable.
    pub fn payer_lamports(ctx: Context<Payment>) -> Result<u64> {
        let payer = &ctx.accounts.payer;
        let recipient = &ctx.accounts.recipient;
        require_keys_neq!(payer.key(), recipient.key());
        require!(recipient.is_writable, GuardError::Unauthorized);
        let recipient_info = recipient.to_account_info();
        require_keys_eq!(*recipient_info.key, recipient.key());
        let payer_info = payer.to_account_info();
        Ok(payer_info.lamports() + payer.lamports())
    }

    /// Returns the key of the token program. Fails unless the System
    /// program account has the id of the System program and the token
    /// program is executable.
    pub fn token_program(ctx: Context<Programs>) -> Result<Pubkey> {
        let system_program = &ctx.accounts.system_program;
        let system_info = system_program.to_account_info();
        require_keys_eq!(*system_info.key, System::id());
        require!(system_program.executable, GuardError::Unauthorized);
        let token_program = &ctx.accounts.token_program;
        require!(token_program.executable, GuardError::Unauthorized);
        let token_info = token_program.to_account_info();
        Ok(*token_info.key)
    }

    /// Returns the slot of the clock account. Fails if it is after the slot
    /// of `Clock::get`.
    pub fn slot(ctx: Context<ReadClock>) -> Result<u64> {
        let clock = &ctx.accounts.clock;
        let info = clock.to_account_info();
        require_keys_eq!(clock.key(), *info.key);
        require_gte!(Clock::get()?.slot, clock.slot);
        Ok(clock.slot)
    }

    /// Sets the slot of the clock account.
    pub fn set_slot(ctx: Context<ReadClock>, slot: u64) -> Result<()> {
        ctx.accounts.clock.slot = slot;
        Ok(())
    }
}

#[derive(Accounts)]
pub struct ReadClock<'info> {
    pub clock: Sysvar<'info, Clock>,
}

/// Clones each account.
pub fn clones<'info>(
    authorized: &Authorized<'info>,
    payment: &Payment<'info>,
    programs: &Programs<'info>,
    read_clock: &ReadClock<'info>,
) -> (
    Signer<'info>,
    SystemAccount<'info>,
    UncheckedAccount<'info>,
    Program<'info, System>,
    Interface<'info, TokenPrograms>,
    Sysvar<'info, Clock>,
) {
    (
        authorized.authority.clone(),
        payment.payer.clone(),
        payment.recipient.clone(),
        programs.system_program.clone(),
        programs.token_program.clone(),
        read_clock.clock.clone(),
    )
}

/// Returns the key of the account and the key itself, through `Key`.
pub fn keys(info: &AccountInfo, key: &Pubkey) -> (Pubkey, Pubkey) {
    (info.key(), key.key())
}

/// The programs that `Programs::token_program` accepts.
#[derive(Clone)]
pub struct TokenPrograms;

impl anchor_lang::Ids for TokenPrograms {
    fn ids() -> &'static [Pubkey] {
        &[]
    }
}

/// Returns the id of the program `T` and the number of ids of `U`.
pub fn program_ids<T: Id, U: anchor_lang::Ids>() -> (Pubkey, usize) {
    (T::id(), U::ids().len())
}

#[derive(Accounts)]
pub struct Programs<'info> {
    pub system_program: Program<'info, System>,
    pub token_program: Interface<'info, TokenPrograms>,
}

/// Calls the method of each account trait.
pub fn account_traits<'info, T>(
    account: &T,
) -> (Pubkey, AccountInfo<'info>, Vec<AccountInfo<'info>>, Vec<AccountMeta>)
where
    T: Key + ToAccountInfo<'info> + ToAccountInfos<'info> + ToAccountMetas,
{
    (
        account.key(),
        account.to_account_info(),
        account.to_account_infos(),
        account.to_account_metas(None),
    )
}

#[derive(Accounts)]
pub struct Authorized<'info> {
    pub authority: Signer<'info>,
}

/// Converts both errors into `Error`, the first with an account name and
/// the second with a source location.
pub fn with_origins(ae: AnchorError, pe: ProgramErrorWithOrigin) -> (Error, Error) {
    let a = Error::from(ae).with_account_name("vault");
    let b = Error::from(pe).with_source(source!());
    (a, b)
}

#[derive(Accounts)]
pub struct Payment<'info> {
    pub payer: SystemAccount<'info>,
    /// CHECK: the handler checks it.
    pub recipient: UncheckedAccount<'info>,
}

#[derive(Accounts)]
pub struct Initialize {}

#[error_code]
pub enum GuardError {
    #[msg("the amount is zero")]
    AmountZero,
    Unauthorized,
}
