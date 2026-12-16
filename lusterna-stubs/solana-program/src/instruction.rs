use crate::pubkey::Pubkey;

#[derive(Debug, PartialEq, Eq, Clone)]
pub struct Instruction {
    pub program_id: Pubkey,
    pub accounts: Vec<AccountMeta>,
    pub data: Vec<u8>,
}

#[derive(Debug, Default, PartialEq, Eq, Clone)]
pub struct AccountMeta {
    pub pubkey: Pubkey,
    pub is_signer: bool,
    pub is_writable: bool,
}

impl AccountMeta {
    pub fn new(_pubkey: Pubkey, _is_signer: bool) -> Self {
        unimplemented!()
    }
    pub fn new_readonly(_pubkey: Pubkey, _is_signer: bool) -> Self {
        unimplemented!()
    }
}
