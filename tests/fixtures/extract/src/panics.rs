pub fn panic_msg(x: u64) -> u64 {
    if x == 0 {
        panic!("zero");
    }
    x
}

pub fn panic_fmt(x: u64) -> u64 {
    if x == 0 {
        panic!("zero: {}", x);
    }
    x
}

pub fn assert_plain(a: u64, b: u64) -> u64 {
    assert!(b != 0);
    a / b
}

pub fn assert_msg(a: u64, b: u64) -> u64 {
    assert!(b != 0, "b is {}", b);
    a / b
}

pub fn unwrap_opt(a: Option<u64>) -> u64 {
    a.unwrap()
}

pub fn expect_opt(a: Option<u64>) -> u64 {
    a.expect("none")
}
