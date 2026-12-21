// The derives of `Pubkey` use `borsh` only under `solana_program_1_18`.
#[cfg(not(solana_program_1_18))]
use borsh as _;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[cfg_attr(
    solana_program_1_18,
    derive(borsh::BorshSerialize, borsh::BorshDeserialize),
    borsh(crate = "borsh")
)]
pub struct Pubkey(pub(crate) [u8; 32]);

impl Pubkey {
    pub const fn new_from_array(pubkey_array: [u8; 32]) -> Self {
        Self(pubkey_array)
    }
    pub const fn to_bytes(self) -> [u8; 32] {
        self.0
    }
    pub fn find_program_address(_seeds: &[&[u8]], _program_id: &Pubkey) -> (Pubkey, u8) {
        unimplemented!()
    }
    pub fn try_find_program_address(
        _seeds: &[&[u8]],
        _program_id: &Pubkey,
    ) -> Option<(Pubkey, u8)> {
        unimplemented!()
    }
    pub fn create_program_address(
        _seeds: &[&[u8]],
        _program_id: &Pubkey,
    ) -> Result<Pubkey, PubkeyError> {
        unimplemented!()
    }
}

impl From<[u8; 32]> for Pubkey {
    fn from(_from: [u8; 32]) -> Self {
        unimplemented!()
    }
}

impl std::str::FromStr for Pubkey {
    type Err = ParsePubkeyError;
    fn from_str(_s: &str) -> Result<Self, Self::Err> {
        unimplemented!()
    }
}

impl AsRef<[u8]> for Pubkey {
    fn as_ref(&self) -> &[u8] {
        unimplemented!()
    }
}

impl borsh0_10::de::BorshDeserialize for Pubkey {
    fn deserialize_reader<R: borsh0_10::maybestd::io::Read>(
        _reader: &mut R,
    ) -> Result<Self, borsh0_10::maybestd::io::Error> {
        unimplemented!()
    }
}

impl borsh0_10::ser::BorshSerialize for Pubkey {
    fn serialize<W: borsh0_10::maybestd::io::Write>(
        &self,
        _writer: &mut W,
    ) -> Result<(), borsh0_10::maybestd::io::Error> {
        unimplemented!()
    }
}

impl borsh0_9::de::BorshDeserialize for Pubkey {
    fn deserialize(_buf: &mut &[u8]) -> Result<Self, borsh0_9::maybestd::io::Error> {
        unimplemented!()
    }
}

impl borsh0_9::ser::BorshSerialize for Pubkey {
    fn serialize<W: borsh0_9::maybestd::io::Write>(
        &self,
        _writer: &mut W,
    ) -> Result<(), borsh0_9::maybestd::io::Error> {
        unimplemented!()
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PubkeyError {
    MaxSeedLengthExceeded,
    InvalidSeeds,
    IllegalOwner,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ParsePubkeyError {
    WrongSize,
    Invalid,
}
