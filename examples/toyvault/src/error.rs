use anchor_lang::prelude::*;

#[error_code]
pub enum VaultError {
    #[msg("Arithmetic overflow or division by zero")]
    MathOverflow,
    #[msg("Amount must be greater than zero")]
    ZeroAmount,
    #[msg("Not enough shares in the position")]
    InsufficientShares,
    #[msg("The vault would have more shares than assets")]
    Insolvent,
    #[msg("Signer is not the vault admin")]
    NotAdmin,
    #[msg("Signer is not the position owner")]
    NotOwner,
    #[msg("Position belongs to another vault")]
    WrongVault,
    #[msg("Address is blocked from depositing")]
    Blocked,
    #[msg("The blocklist is full")]
    BlocklistFull,
}
