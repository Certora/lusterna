use solana_program::msg;

pub fn log_transfer(amount: u64) -> u64 {
    msg!("transfer");
    msg!("amount: {}", amount);
    amount
}

/// Calls `msg!` with an argument that panics if `divisor` is 0, as a
/// positional and as a named argument.
pub fn log_share(amount: u64, divisor: u64) -> u64 {
    msg!("share: {}", amount / divisor);
    msg!("share: {share}, of {}", amount, share = amount / divisor,);
    amount
}
