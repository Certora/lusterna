#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Rent(());

impl Rent {
    pub fn minimum_balance(&self, _data_len: usize) -> u64 {
        unimplemented!()
    }
}
