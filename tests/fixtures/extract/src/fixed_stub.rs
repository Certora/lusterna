use fixed::types::U68F60;

pub fn fee(amount: U68F60, rate: U68F60) -> Option<U68F60> {
    amount.checked_mul(rate)
}

pub fn total(a: U68F60, b: U68F60) -> U68F60 {
    a + b
}
