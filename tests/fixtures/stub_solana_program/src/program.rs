use solana_program::{
    account_info::AccountInfo,
    entrypoint::ProgramResult,
    instruction::Instruction,
    program::{invoke, invoke_signed},
};

pub fn call(instruction: &Instruction, accounts: &[AccountInfo]) -> ProgramResult {
    invoke(instruction, accounts)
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
