use super::*;

impl Vault {
    pub(crate) fn count_blocked_lusterna(&self, address: Pubkey) -> usize {
        let n = self.num_blocked as usize;
        let mut count = 0;
        let mut i = 0;
        while i < n && i < self.blocked.len() {
            if self.blocked[i] == address {
                count += 1;
            }
            i += 1;
        }
        count
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    fn vault(keys: [u8; MAX_BLOCKED], num_blocked: u64) -> Vault {
        let mut v = Vault::new(Pubkey::default());
        for i in 0..MAX_BLOCKED {
            v.blocked[i] = Pubkey::new_from_array([keys[i]; 32]);
        }
        v.num_blocked = num_blocked;
        v
    }

    fn check(v: &Vault, address: Pubkey) {
        assert_eq!(v.count_blocked(address), v.count_blocked_lusterna(address));
    }

    #[test]
    fn count_blocked_edge_cases() {
        let keys = [0, 1, 1, 2, 0, 3, 1, 4];
        for n in [0, 1, 3, 7, 8, 9, 100, u32::MAX as u64, u64::MAX - 1, u64::MAX] {
            let v = vault(keys, n);
            for k in 0..6u8 {
                check(&v, Pubkey::new_from_array([k; 32]));
            }
            check(&v, Pubkey::default());
        }
        check(&Vault::new(Pubkey::default()), Pubkey::default());
    }

    proptest! {
        #[test]
        fn count_blocked_equivalent(
            keys in proptest::array::uniform8(0u8..4),
            n in prop_oneof![0u64..12, any::<u64>()],
            k in 0u8..5,
        ) {
            let v = vault(keys, n);
            check(&v, Pubkey::new_from_array([k; 32]));
        }
    }
}
