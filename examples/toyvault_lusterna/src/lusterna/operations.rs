use super::*;

/// `Vault::is_blocked` without the iterator chain: whether one of the first
/// `num_blocked` entries of `blocked` (at most all of them) equals `address`.
pub(crate) fn is_blocked_lusterna(vault: &Vault, address: Pubkey) -> bool {
    let n = vault.num_blocked as usize;
    let mut found = false;
    let mut i: usize = 0;
    while i < n && i < MAX_BLOCKED {
        if vault.blocked[i] == address {
            found = true;
        }
        i += 1;
    }
    found
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    fn key(b: u8) -> Pubkey {
        Pubkey::new_from_array([b; 32])
    }

    fn vault(blocked: [u8; MAX_BLOCKED], num_blocked: u64) -> Vault {
        let mut v = Vault::new(key(0));
        for i in 0..MAX_BLOCKED {
            v.blocked[i] = key(blocked[i]);
        }
        v.num_blocked = num_blocked;
        v
    }

    fn check(v: &Vault, a: Pubkey) {
        assert_eq!(v.is_blocked(a), is_blocked_lusterna(v, a));
    }

    #[test]
    fn is_blocked_edge_cases() {
        let all = [1, 2, 3, 4, 5, 6, 7, 8];
        for n in [0u64, 1, 7, 8, 9, 100, u32::MAX as u64, u64::MAX] {
            let v = vault(all, n);
            for b in 0u8..=9 {
                check(&v, key(b));
            }
        }
        let empty = Vault::new(key(0));
        check(&empty, Pubkey::default());
        check(&empty, key(1));
        let mut zero = vault([0; MAX_BLOCKED], MAX_BLOCKED as u64);
        check(&zero, Pubkey::default());
        zero.num_blocked = 0;
        check(&zero, Pubkey::default());
    }

    proptest! {
        #![proptest_config(ProptestConfig::with_cases(5000))]
        #[test]
        fn is_blocked_matches(
            blocked in proptest::array::uniform8(0u8..6),
            num_blocked in prop_oneof![0u64..12, any::<u64>()],
            addr in 0u8..6,
        ) {
            let v = vault(blocked, num_blocked);
            prop_assert_eq!(v.is_blocked(key(addr)), is_blocked_lusterna(&v, key(addr)));
        }
    }
}
