use crate::{account_info::AccountInfo, entrypoint::ProgramResult, instruction::Instruction};

pub fn invoke(_instruction: &Instruction, _account_infos: &[AccountInfo]) -> ProgramResult {
    unimplemented!()
}

pub fn invoke_signed(
    _instruction: &Instruction,
    _account_infos: &[AccountInfo],
    _signers_seeds: &[&[&[u8]]],
) -> ProgramResult {
    unimplemented!()
}
