use solana_instruction::Instruction;
use solana_pubkey::Pubkey;
use solana_system_interface::instruction;

pub fn create_account(
    from: &Pubkey,
    to: &Pubkey,
    lamports: u64,
    space: u64,
    owner: &Pubkey,
) -> Instruction {
    instruction::create_account(from, to, lamports, space, owner)
}

pub fn assign(account: &Pubkey, owner: &Pubkey) -> Instruction {
    instruction::assign(account, owner)
}

pub fn transfer(from: &Pubkey, to: &Pubkey, lamports: u64) -> Instruction {
    instruction::transfer(from, to, lamports)
}

pub fn allocate(account: &Pubkey, space: u64) -> Instruction {
    instruction::allocate(account, space)
}
