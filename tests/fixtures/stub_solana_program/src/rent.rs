use solana_program::rent::Rent;

pub fn clone_rent(rent: &Rent) -> Rent {
    rent.clone()
}

pub fn same_rent(a: &Rent, b: &Rent) -> bool {
    a == b
}

pub fn default_rent() -> Rent {
    Rent::default()
}

pub fn is_rent_exempt(rent: &Rent, lamports: u64, data_len: usize) -> bool {
    lamports >= rent.minimum_balance(data_len)
}
