use solana_program::{pubkey::Pubkey, system_program};

pub fn is_system_program(key: &Pubkey) -> bool {
    system_program::check_id(key)
}

pub fn system_program_id() -> Pubkey {
    system_program::id()
}

pub fn system_program_key() -> Pubkey {
    system_program::ID
}
