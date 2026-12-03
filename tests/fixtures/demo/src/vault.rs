pub struct Vault {
    total: u64,
    shares: u64,
}

impl Vault {
    pub fn new() -> Self {
        Vault {
            total: 0,
            shares: 0,
        }
    }

    pub fn load(data: &[u8; 16]) -> Self {
        Vault {
            total: u64::from_le_bytes(data[0..8].try_into().unwrap()),
            shares: u64::from_le_bytes(data[8..16].try_into().unwrap()),
        }
    }

    pub fn shares(&self) -> u64 {
        self.shares
    }

    pub fn deposit(&mut self, amount: u64) -> bool {
        match (self.total.checked_add(amount), self.shares.checked_add(amount)) {
            (Some(total), Some(shares)) => {
                self.set(total, shares);
                true
            }
            _ => false,
        }
    }

    pub fn withdraw(&mut self, shares: u64) -> bool {
        if shares > self.shares {
            return false;
        }
        self.set(self.total - shares, self.shares - shares);
        true
    }

    pub fn reset(&mut self) -> u64 {
        let total = self.total;
        self.total = 0;
        self.shares = 1;
        total
    }

    fn set(&mut self, total: u64, shares: u64) {
        self.total = total;
        self.shares = shares;
    }
}
