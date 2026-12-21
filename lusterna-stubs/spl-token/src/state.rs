use solana_program_option::COption;
use solana_pubkey::Pubkey;

#[repr(C)]
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Mint {
    pub mint_authority: COption<Pubkey>,
    pub supply: u64,
    pub decimals: u8,
    pub is_initialized: bool,
    pub freeze_authority: COption<Pubkey>,
}

#[repr(C)]
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Account {
    pub mint: Pubkey,
    pub owner: Pubkey,
    pub amount: u64,
    pub delegate: COption<Pubkey>,
    pub state: AccountState,
    pub is_native: COption<u64>,
    pub delegated_amount: u64,
    pub close_authority: COption<Pubkey>,
}

impl Account {
    pub fn is_frozen(&self) -> bool {
        unimplemented!()
    }

    pub fn is_native(&self) -> bool {
        unimplemented!()
    }

    pub fn is_owned_by_system_program_or_incinerator(&self) -> bool {
        unimplemented!()
    }
}

#[repr(u8)]
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub enum AccountState {
    #[default]
    Uninitialized,
    Initialized,
    Frozen,
}
