use anchor_lang::prelude::*;

#[derive(Accounts)]
pub struct ReadClock<'info> {
    pub clock: Sysvar<'info, Clock>,
}

/// Returns the slot of the clock account. Fails if it is after the slot of
/// `Clock::get`.
pub fn slot_handler(ctx: Context<ReadClock>) -> Result<u64> {
    let clock = &ctx.accounts.clock;
    let info = clock.to_account_info();
    require_keys_eq!(clock.key(), *info.key);
    require_gte!(Clock::get()?.slot, clock.slot);
    Ok(clock.slot)
}

/// Sets the slot of the clock account.
pub fn set_slot_handler(ctx: Context<ReadClock>, slot: u64) -> Result<()> {
    ctx.accounts.clock.slot = slot;
    Ok(())
}

/// Returns the minimum balance of `Rent::get` for the data length.
pub fn minimum_balance(data_len: usize) -> Result<u64> {
    Ok(Rent::get()?.minimum_balance(data_len))
}

/// Calls `exit` on the account.
pub fn exit_sysvar(sysvar: &Sysvar<Clock>) -> Result<()> {
    sysvar.exit(&crate::ID)
}

/// Clones the account.
pub fn clone_sysvar<'info>(sysvar: &Sysvar<'info, Clock>) -> Sysvar<'info, Clock> {
    sysvar.clone()
}
