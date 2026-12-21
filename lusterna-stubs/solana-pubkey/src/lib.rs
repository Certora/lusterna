//! Stub of the `solana-pubkey` crate, versions 2.1 to 2.4, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-pubkey`. The types are written out. The functions have no body,
//! and the Lean model gives them their meaning. The exceptions are
//! `Pubkey::new_from_array`, `Pubkey::from_str_const` and `Pubkey::to_bytes`,
//! which rustc runs in the constants that call them, such as the one that
//! `declare_id!` defines.
//!
//! # Items
//!
//! The stub has these items of `solana_pubkey`:
//!
//! - `Pubkey` with `new_from_array`, `from_str_const`, `to_bytes`,
//!   `find_program_address`, `try_find_program_address`,
//!   `create_program_address`, `From<[u8; 32]>`, `FromStr` and `AsRef<[u8]>`
//! - behind the feature `borsh`: `BorshSerialize` and `BorshDeserialize` of
//!   borsh 1 and of borsh 0.10 for `Pubkey`. They have no Lean model.
//! - behind the feature `bytemuck`: `Pod` and `Zeroable` for `Pubkey`
//! - behind the feature `serde`: `Serialize` and `Deserialize` for `Pubkey`,
//!   and `Serialize` for `PubkeyError` and `ParsePubkeyError`
//! - `PubkeyError` and `ParsePubkeyError`
//! - `declare_id!` and `pubkey!`
//!
//! # Changes
//!
//! These items differ from `solana_pubkey` in more than their bodies:
//!
//! - `Pubkey::find_program_address`, `Pubkey::try_find_program_address` and
//!   `Pubkey::create_program_address` are not behind the feature
//!   `curve25519`. The stub accepts a program that calls them without the
//!   feature, which does not compile against `solana_pubkey` for a target
//!   other than `solana`.

#[repr(transparent)]
#[cfg_attr(
    feature = "borsh",
    derive(borsh::BorshSerialize, borsh::BorshDeserialize),
    borsh(crate = "borsh")
)]
#[cfg_attr(
    feature = "bytemuck",
    derive(bytemuck_derive::Pod, bytemuck_derive::Zeroable)
)]
#[cfg_attr(
    feature = "serde",
    derive(serde_derive::Deserialize, serde_derive::Serialize)
)]
#[derive(Clone, Copy, Debug, Default, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub struct Pubkey(pub(crate) [u8; 32]);

impl Pubkey {
    pub const fn new_from_array(pubkey_array: [u8; 32]) -> Self {
        Self(pubkey_array)
    }
    pub const fn from_str_const(s: &str) -> Self {
        let id_array = five8_const::decode_32_const(s);
        Pubkey::new_from_array(id_array)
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
    pub const fn to_bytes(self) -> [u8; 32] {
        self.0
    }
}

impl std::str::FromStr for Pubkey {
    type Err = ParsePubkeyError;
    fn from_str(_s: &str) -> Result<Self, Self::Err> {
        unimplemented!()
    }
}

impl From<[u8; 32]> for Pubkey {
    fn from(_from: [u8; 32]) -> Self {
        unimplemented!()
    }
}

impl AsRef<[u8]> for Pubkey {
    fn as_ref(&self) -> &[u8] {
        unimplemented!()
    }
}

#[cfg(feature = "borsh")]
impl borsh0_10::de::BorshDeserialize for Pubkey {
    fn deserialize_reader<R: borsh0_10::maybestd::io::Read>(
        _reader: &mut R,
    ) -> Result<Self, borsh0_10::maybestd::io::Error> {
        unimplemented!()
    }
}

#[cfg(feature = "borsh")]
impl borsh0_10::ser::BorshSerialize for Pubkey {
    fn serialize<W: borsh0_10::maybestd::io::Write>(
        &self,
        _writer: &mut W,
    ) -> Result<(), borsh0_10::maybestd::io::Error> {
        unimplemented!()
    }
}

#[cfg_attr(feature = "serde", derive(serde_derive::Serialize))]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PubkeyError {
    MaxSeedLengthExceeded,
    InvalidSeeds,
    IllegalOwner,
}

#[cfg_attr(feature = "serde", derive(serde_derive::Serialize))]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ParsePubkeyError {
    WrongSize,
    Invalid,
}

#[macro_export]
macro_rules! declare_id {
    ($address:expr) => {
        pub const ID: $crate::Pubkey = $crate::Pubkey::from_str_const($address);

        pub fn check_id(id: &$crate::Pubkey) -> bool {
            id == &ID
        }

        pub const fn id() -> $crate::Pubkey {
            ID
        }
    };
}

#[macro_export]
macro_rules! pubkey {
    ($input:literal) => {
        $crate::Pubkey::from_str_const($input)
    };
}
