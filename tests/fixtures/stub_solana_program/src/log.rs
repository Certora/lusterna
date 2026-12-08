use solana_program::msg;

pub fn log_transfer(amount: u64) -> u64 {
    msg!("transfer");
    msg!("amount: {}", amount);
    amount
}
