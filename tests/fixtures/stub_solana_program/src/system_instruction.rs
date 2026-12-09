use solana_program::{instruction::Instruction, pubkey::Pubkey, system_instruction};

pub fn create_account(
    from: &Pubkey,
    to: &Pubkey,
    lamports: u64,
    space: u64,
    owner: &Pubkey,
) -> Instruction {
    system_instruction::create_account(from, to, lamports, space, owner)
}

pub fn assign(account: &Pubkey, owner: &Pubkey) -> Instruction {
    system_instruction::assign(account, owner)
}

pub fn transfer(from: &Pubkey, to: &Pubkey, lamports: u64) -> Instruction {
    system_instruction::transfer(from, to, lamports)
}

pub fn allocate(account: &Pubkey, space: u64) -> Instruction {
    system_instruction::allocate(account, space)
}
