use solana_instruction::account_meta::AccountMeta;
use solana_pubkey::Pubkey;

/// Builds an `AccountMeta` from a value for each field.
pub fn meta(pubkey: Pubkey, is_signer: bool, is_writable: bool) -> AccountMeta {
    AccountMeta {
        pubkey,
        is_signer,
        is_writable,
    }
}

/// Calls `AccountMeta::new` and `AccountMeta::new_readonly`.
pub fn metas(from: Pubkey, to: Pubkey) -> (AccountMeta, AccountMeta) {
    (AccountMeta::new(from, true), AccountMeta::new_readonly(to, false))
}

/// Reads every field of an `AccountMeta`.
pub fn fields(meta: &AccountMeta) -> (&Pubkey, bool, bool) {
    (&meta.pubkey, meta.is_signer, meta.is_writable)
}
