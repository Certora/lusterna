use solana_pubkey::Pubkey;

#[repr(C)]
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
