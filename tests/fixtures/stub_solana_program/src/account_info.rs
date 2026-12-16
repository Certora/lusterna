#[cfg(feature = "lusterna")]
use std::{cell::RefCell, rc::Rc};

#[cfg(feature = "lusterna")]
use solana_program::account_info::{Data, Lamports};
use solana_program::{
    account_info::{AccountInfo, next_account_info},
    program_error::ProgramError,
    pubkey::Pubkey,
};

/// Builds a `Lamports`, which only the stub has.
#[cfg(feature = "lusterna")]
pub fn lamports_of(amount: u64) -> Lamports {
    Lamports(amount)
}

/// Builds a `Data`, which only the stub has.
#[cfg(feature = "lusterna")]
pub fn data_of(bytes: Vec<u8>) -> Data {
    Data(bytes)
}

/// Builds an `AccountInfo` from a value for each field. The fields `lamports`
/// and `data` have these types only in the stub.
#[cfg(feature = "lusterna")]
#[allow(clippy::too_many_arguments)]
pub fn account<'a>(
    key: &'a Pubkey,
    lamports: Rc<RefCell<Lamports>>,
    data: Rc<RefCell<Data>>,
    owner: &'a Pubkey,
    rent_epoch: u64,
    is_signer: bool,
    is_writable: bool,
    executable: bool,
) -> AccountInfo<'a> {
    AccountInfo {
        key,
        lamports,
        data,
        owner,
        rent_epoch,
        is_signer,
        is_writable,
        executable,
    }
}

pub fn clone_account<'a>(account: &AccountInfo<'a>) -> AccountInfo<'a> {
    account.clone()
}

pub fn lamports(account: &AccountInfo) -> u64 {
    account.lamports()
}

pub fn data_len(account: &AccountInfo) -> usize {
    account.data_len()
}

pub fn data_is_empty(account: &AccountInfo) -> bool {
    account.data_is_empty()
}

pub fn borrowed_lamports(account: &AccountInfo) -> Result<u64, ProgramError> {
    Ok(**account.try_borrow_lamports()?)
}

pub fn debit(account: &AccountInfo, amount: u64) -> Result<(), ProgramError> {
    **account.try_borrow_mut_lamports()? -= amount;
    Ok(())
}

pub fn first_byte(account: &AccountInfo) -> Result<Option<u8>, ProgramError> {
    let data = account.try_borrow_data()?;
    if data.len() == 0 {
        return Ok(None);
    }
    Ok(Some(data[0]))
}

pub fn set_first_byte(account: &AccountInfo, byte: u8) -> Result<(), ProgramError> {
    let mut data = account.try_borrow_mut_data()?;
    if data.len() > 0 {
        data[0] = byte;
    }
    Ok(())
}

pub fn lamports_field(account: &AccountInfo) -> u64 {
    **account.lamports.borrow()
}

pub fn data_field_len(account: &AccountInfo) -> usize {
    account.data.borrow().len()
}

pub fn key(account: &AccountInfo) -> Pubkey {
    *account.key
}

pub fn is_owned_by(account: &AccountInfo, owner: &Pubkey) -> bool {
    account.owner == owner
}

pub fn can_write(account: &AccountInfo) -> bool {
    account.is_signer && account.is_writable && !account.executable
}

pub fn rent_epoch(account: &AccountInfo) -> u64 {
    account.rent_epoch
}

pub fn reassign(account: &AccountInfo, owner: &Pubkey) {
    account.assign(owner)
}

pub fn resize(account: &AccountInfo, new_len: usize) -> Result<(), ProgramError> {
    account.realloc(new_len, true)
}

pub fn second_key(accounts: &[AccountInfo]) -> Result<Pubkey, ProgramError> {
    let accounts = &mut accounts.iter();
    next_account_info(accounts)?;
    let account = next_account_info(accounts)?;
    Ok(*account.key)
}

pub fn key_through_as_ref(account: &AccountInfo) -> Pubkey {
    let account: &AccountInfo = account.as_ref();
    *account.key
}
