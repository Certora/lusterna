pub type ProgramResult = Result<(), crate::program_error::ProgramError>;

#[macro_export]
macro_rules! entrypoint {
    ($process_instruction:ident) => {};
}
