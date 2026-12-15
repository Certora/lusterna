use anchor_lang::{prelude::*, system_program};

/// Returns whether the key is the id of the System program, once from
/// `System::id` and once from `system_program::ID`.
pub fn is_system_program(key: &Pubkey) -> (bool, bool) {
    (*key == System::id(), *key == system_program::ID)
}

/// Clones the value.
pub fn clone_system(system: &System) -> System {
    system.clone()
}
