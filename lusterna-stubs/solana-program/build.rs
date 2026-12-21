//! Sets the cfg `solana_program_1_18` if the version of this crate is 1.18.
//! lusterna writes the version of `solana-program` in the `Cargo.lock` of the
//! target crate into the `Cargo.toml` of its copy of this crate.

fn main() {
    println!("cargo:rustc-check-cfg=cfg(solana_program_1_18)");
    if env!("CARGO_PKG_VERSION").starts_with("1.18.") {
        println!("cargo:rustc-cfg=solana_program_1_18");
    }
}
