//! Sets the cfg `account_info_2_3` if the version of this crate is 2.3 or
//! later. lusterna writes the version of `solana-account-info` in the
//! `Cargo.lock` of the target crate into the `Cargo.toml` of its copy of this
//! crate.

fn main() {
    println!("cargo:rustc-check-cfg=cfg(account_info_2_3)");
    let version = env!("CARGO_PKG_VERSION");
    if !version.starts_with("2.1.") && !version.starts_with("2.2.") {
        println!("cargo:rustc-cfg=account_info_2_3");
    }
}
