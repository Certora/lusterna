use anchor_lang::prelude::*;

use crate::error::VaultError;

/// Returns `a * b / c` rounded down, or an error if `c` is 0 or the result
/// does not fit in a `u64`.
pub fn mul_div_floor(a: u64, b: u64, c: u64) -> Result<u64> {
    let product = (a as u128) * (b as u128);
    let quotient = product
        .checked_div(c as u128)
        .ok_or(VaultError::MathOverflow)?;
    let result = u64::try_from(quotient).map_err(|_| VaultError::MathOverflow)?;
    Ok(result)
}
