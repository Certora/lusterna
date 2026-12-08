use solana_program::{
    instruction::{AccountMeta, Instruction},
    pubkey::Pubkey,
};

pub fn transfer(program_id: Pubkey, from: Pubkey, to: Pubkey, data: Vec<u8>) -> Instruction {
    let mut accounts = Vec::new();
    accounts.push(AccountMeta {
        pubkey: from,
        is_signer: true,
        is_writable: true,
    });
    accounts.push(AccountMeta {
        pubkey: to,
        is_signer: false,
        is_writable: true,
    });
    Instruction {
        program_id,
        accounts,
        data,
    }
}
