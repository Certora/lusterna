use solana_program::{
    account_info::AccountInfo,
    entrypoint::ProgramResult,
    instruction::Instruction,
    program::{
        invoke, invoke_signed, invoke_signed_unchecked, invoke_unchecked, set_return_data,
        MAX_RETURN_DATA,
    },
};

pub fn call(instruction: &Instruction, accounts: &[AccountInfo]) -> ProgramResult {
    invoke(instruction, accounts)
}

pub fn call_unchecked(instruction: &Instruction, accounts: &[AccountInfo]) -> ProgramResult {
    invoke_unchecked(instruction, accounts)
}

pub fn call_signed(
    instruction: &Instruction,
    accounts: &[AccountInfo],
    seed: &[u8],
    bump: u8,
) -> ProgramResult {
    let bump = [bump];
    let seeds: &[&[u8]] = &[seed, &bump];
    invoke_signed(instruction, accounts, &[seeds])
}

pub fn call_signed_unchecked(
    instruction: &Instruction,
    accounts: &[AccountInfo],
    seed: &[u8],
    bump: u8,
) -> ProgramResult {
    let bump = [bump];
    let seeds: &[&[u8]] = &[seed, &bump];
    invoke_signed_unchecked(instruction, accounts, &[seeds])
}

pub fn return_data(data: &[u8]) {
    if data.len() <= MAX_RETURN_DATA {
        set_return_data(data);
    }
}
