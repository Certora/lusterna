//! A native Solana program that holds lamports in vault accounts that it
//! owns.
//!
//! The instruction data is 9 bytes: a tag, then an amount as a little-endian
//! `u64`. The tag selects the instruction: 0 is [`deposit`], 1 is
//! [`withdraw`] and 2 is [`transfer`].
//!
//! The other modules of this fixture call one item of the `solana-program`
//! stub per function. This module uses the items together, as a program
//! does: it reads the instruction data, checks the signer and the owner of
//! accounts, writes lamports through `try_borrow_mut_lamports` and makes a
//! CPI. `tests/stubbing.rs` checks that such a program translates and that
//! its Lean code builds with no definition written for a `solana_program`
//! item.

use solana_program::{
    account_info::{next_account_info, AccountInfo},
    entrypoint::ProgramResult,
    program::invoke,
    program_error::ProgramError,
    pubkey::Pubkey,
    system_instruction,
};

solana_program::entrypoint!(process_instruction);

/// Runs the instruction that `instruction_data` encodes.
///
/// # Errors
///
/// `InvalidInstructionData` if `instruction_data` is not 9 bytes long or its
/// tag is not 0, 1 or 2, or the error of the instruction.
pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    if instruction_data.len() != 9 {
        return Err(ProgramError::InvalidInstructionData);
    }
    let amount = u64::from_le_bytes([
        instruction_data[1],
        instruction_data[2],
        instruction_data[3],
        instruction_data[4],
        instruction_data[5],
        instruction_data[6],
        instruction_data[7],
        instruction_data[8],
    ]);
    match instruction_data[0] {
        0 => deposit(accounts, amount),
        1 => withdraw(program_id, accounts, amount),
        2 => transfer(program_id, accounts, amount),
        _ => Err(ProgramError::InvalidInstructionData),
    }
}

/// Transfers `amount` lamports from the depositor to the vault, with a CPI to
/// the System program.
///
/// # Accounts
///
/// 0. The depositor.
/// 1. The vault.
/// 2. The System program.
///
/// # Errors
///
/// `NotEnoughAccountKeys` if `accounts` has fewer than 2 accounts, or the
/// error of the CPI.
pub fn deposit(accounts: &[AccountInfo], amount: u64) -> ProgramResult {
    let account_iter = &mut accounts.iter();
    let depositor = next_account_info(account_iter)?;
    let vault = next_account_info(account_iter)?;
    let instruction = system_instruction::transfer(depositor.key, vault.key, amount);
    invoke(&instruction, accounts)
}

/// Moves `amount` lamports from the vault to the recipient.
///
/// # Accounts
///
/// 0. The vault, owned by the program.
/// 1. The recipient.
/// 2. The authority, a signer.
///
/// # Errors
///
/// - `NotEnoughAccountKeys` if `accounts` has fewer than 3 accounts.
/// - `MissingRequiredSignature` if the authority did not sign.
/// - `IncorrectProgramId` if the program does not own the vault.
/// - `InsufficientFunds` if the vault has fewer than `amount` lamports.
pub fn withdraw(program_id: &Pubkey, accounts: &[AccountInfo], amount: u64) -> ProgramResult {
    let account_iter = &mut accounts.iter();
    let vault = next_account_info(account_iter)?;
    let recipient = next_account_info(account_iter)?;
    let authority = next_account_info(account_iter)?;
    if !authority.is_signer {
        return Err(ProgramError::MissingRequiredSignature);
    }
    // Compares the keys, not the references: Aeneas fails with "Unreachable"
    // on a function that compares a reference field of an `AccountInfo` and
    // then passes the account to a function.
    if *vault.owner == *program_id {
        move_lamports(vault, recipient, amount)
    } else {
        Err(ProgramError::IncorrectProgramId)
    }
}

/// Moves `amount` lamports from one vault to another.
///
/// # Accounts
///
/// 0. The source vault, owned by the program.
/// 1. The destination vault, owned by the program.
/// 2. The authority, a signer.
///
/// # Errors
///
/// - `NotEnoughAccountKeys` if `accounts` has fewer than 3 accounts.
/// - `MissingRequiredSignature` if the authority did not sign.
/// - `IncorrectProgramId` if the program does not own both vaults.
/// - `InsufficientFunds` if the source vault has fewer than `amount`
///   lamports.
pub fn transfer(program_id: &Pubkey, accounts: &[AccountInfo], amount: u64) -> ProgramResult {
    let account_iter = &mut accounts.iter();
    let from = next_account_info(account_iter)?;
    let to = next_account_info(account_iter)?;
    let authority = next_account_info(account_iter)?;
    if !authority.is_signer {
        return Err(ProgramError::MissingRequiredSignature);
    }
    // Compares the keys, not the references, as in `withdraw`
    if *from.owner == *program_id && *to.owner == *program_id {
        move_lamports(from, to, amount)
    } else {
        Err(ProgramError::IncorrectProgramId)
    }
}

/// Moves `amount` lamports from `from` to `to`.
///
/// # Errors
///
/// `InsufficientFunds` if `from` has fewer than `amount` lamports.
fn move_lamports(from: &AccountInfo, to: &AccountInfo, amount: u64) -> ProgramResult {
    if from.lamports() < amount {
        return Err(ProgramError::InsufficientFunds);
    }
    **from.try_borrow_mut_lamports()? -= amount;
    **to.try_borrow_mut_lamports()? += amount;
    Ok(())
}
