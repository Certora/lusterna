use solana_instruction::Instruction;
use solana_pubkey::Pubkey;

pub fn create_account(
    _from_pubkey: &Pubkey,
    _to_pubkey: &Pubkey,
    _lamports: u64,
    _space: u64,
    _owner: &Pubkey,
) -> Instruction {
    unimplemented!()
}

pub fn assign(_pubkey: &Pubkey, _owner: &Pubkey) -> Instruction {
    unimplemented!()
}

pub fn transfer(_from_pubkey: &Pubkey, _to_pubkey: &Pubkey, _lamports: u64) -> Instruction {
    unimplemented!()
}

pub fn allocate(_pubkey: &Pubkey, _space: u64) -> Instruction {
    unimplemented!()
}
