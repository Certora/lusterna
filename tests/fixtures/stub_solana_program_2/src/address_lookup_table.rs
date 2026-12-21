use solana_program::address_lookup_table::state::AddressLookupTable;

/// The number of addresses in the lookup table with the account data `data`.
pub fn address_count(data: &[u8]) -> Option<usize> {
    match AddressLookupTable::deserialize(data) {
        Ok(table) => Some(table.addresses.len()),
        Err(_) => None,
    }
}
