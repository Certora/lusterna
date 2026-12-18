use anchor_lang::solana_program::pubkey::Pubkey;

pub use spl_token_2022;
pub use spl_token_2022::ID;

#[derive(Clone)]
pub struct Token2022;

impl anchor_lang::Id for Token2022 {
    fn id() -> Pubkey {
        unimplemented!()
    }
}
