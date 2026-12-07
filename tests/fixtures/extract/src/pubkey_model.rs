use solana_program::pubkey::Pubkey;

pub fn is_owner(owner: &Pubkey, signer: &Pubkey) -> bool {
    owner == signer
}

pub fn key_bytes(key: &Pubkey) -> [u8; 32] {
    key.to_bytes()
}
