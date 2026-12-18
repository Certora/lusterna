use solana_program::{
    bpf_loader, bpf_loader_deprecated, bpf_loader_upgradeable,
    clock::{Clock, Slot},
    ed25519_program,
    hash::{hash, hashv, Hash, HASH_BYTES},
    incinerator,
    instruction::{AccountMeta, Instruction},
    msg,
    native_token::LAMPORTS_PER_SOL,
    program_error::ProgramError,
    program_option::COption,
    pubkey::Pubkey,
    rent::Rent,
    secp256k1_program, system_instruction, system_program,
    sysvar::{self, Sysvar},
};

solana_program::declare_id!("BPFLoaderUpgradeab1e11111111111111111111111");

pub fn program_id() -> Pubkey {
    id()
}

pub fn is_program_id(key: &Pubkey) -> bool {
    check_id(key)
}

pub fn is_known_program(key: &Pubkey) -> bool {
    system_program::check_id(key)
        || bpf_loader::check_id(key)
        || bpf_loader_deprecated::check_id(key)
        || bpf_loader_upgradeable::check_id(key)
        || ed25519_program::check_id(key)
        || secp256k1_program::check_id(key)
        || incinerator::check_id(key)
        || sysvar::check_id(key)
}

pub fn current_slot() -> Result<Slot, ProgramError> {
    Ok(Clock::get()?.slot)
}

pub fn rent_of_sol(data_len: usize) -> Result<bool, ProgramError> {
    Ok(Rent::get()?.minimum_balance(data_len) <= LAMPORTS_PER_SOL)
}

pub fn allocate(account: &Pubkey, space: u64) -> Instruction {
    if space > system_instruction::MAX_PERMITTED_DATA_LENGTH {
        msg!("space {} is over the limit", space);
    }
    system_instruction::allocate(account, space)
}

pub fn instruction(program_id: Pubkey, account: Pubkey, data: Vec<u8>) -> Instruction {
    Instruction {
        program_id,
        accounts: vec![AccountMeta::new(account, true)],
        data,
    }
}

pub fn delegate_or(delegate: COption<Pubkey>, owner: Pubkey) -> Pubkey {
    match delegate {
        COption::Some(key) => key,
        COption::None => owner,
    }
}

pub fn hash_len(a: &[u8], b: &[u8]) -> (Hash, Hash, usize) {
    (hash(a), hashv(&[a, b]), HASH_BYTES)
}
