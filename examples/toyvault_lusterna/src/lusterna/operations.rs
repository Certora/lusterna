use super::*;

/// `Vault::is_blocked` without the iterator chain: counts the entries among
/// the first `num_blocked` (at most `MAX_BLOCKED`) that equal `address`.
pub(crate) fn is_blocked_lusterna(vault: &Vault, address: Pubkey) -> bool {
    let n = vault.num_blocked as usize;
    let mut count: usize = 0;
    let mut i: usize = 0;
    while i < n && i < MAX_BLOCKED {
        if vault.blocked[i] == address {
            count += 1;
        }
        i += 1;
    }
    count > 0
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

    fn check(v: &Vault, address: Pubkey) {
        assert_eq!(v.is_blocked(address), is_blocked_lusterna(v, address));
    }

    #[test]
    fn is_blocked_edge_cases() {
        let nums = [0, 1, 7, 8, 9, u32::MAX as u64, u64::MAX];
        let blocked = [1, 2, 3, 4, 5, 6, 7, 8];
        for &n in &nums {
            for b in 0..=9u8 {
                check(&vault(blocked, n), key(b));
                check(&vault([b; MAX_BLOCKED], n), key(b));
                check(&vault([0; MAX_BLOCKED], n), key(b));
            }
        }
        // An empty vault blocks nobody, also not the default key.
        let v = Vault::new(key(0));
        check(&v, Pubkey::default());
        check(&v, key(1));
    }

    proptest! {
        #![proptest_config(ProptestConfig::with_cases(2000))]
        #[test]
        fn is_blocked_matches(
            blocked in prop::array::uniform8(0u8..6),
            num_blocked in prop_oneof![0u64..12, any::<u64>()],
            address in 0u8..6,
        ) {
            check(&vault(blocked, num_blocked), key(address));
        }

        #[test]
        fn is_blocked_matches_random_keys(
            blocked in prop::array::uniform8(any::<[u8; 32]>()),
            num_blocked in 0u64..10,
            pick in 0usize..9,
            other in any::<[u8; 32]>(),
        ) {
            let mut v = Vault::new(key(0));
            for i in 0..MAX_BLOCKED {
                v.blocked[i] = Pubkey::new_from_array(blocked[i]);
            }
            v.num_blocked = num_blocked;
            let address = if pick < MAX_BLOCKED { v.blocked[pick] } else { Pubkey::new_from_array(other) };
            check(&v, address);
        }
    }
}
