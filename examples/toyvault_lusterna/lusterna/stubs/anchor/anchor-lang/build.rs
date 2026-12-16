//! Sets the cfg `anchor_0_30` if the version of this crate is 0.30. lusterna
//! writes the version of `anchor-lang` in the `Cargo.lock` of the target
//! crate into the `Cargo.toml` of its copy of this crate.

fn main() {
    println!("cargo:rustc-check-cfg=cfg(anchor_0_30)");
    if env!("CARGO_PKG_VERSION").starts_with("0.30.") {
        println!("cargo:rustc-cfg=anchor_0_30");
    }
}
