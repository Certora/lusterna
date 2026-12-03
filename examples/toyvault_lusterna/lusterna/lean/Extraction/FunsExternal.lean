-- [toyvault]: external functions.
module
public import Aeneas
public import LusternaLib
public import Extraction.Types
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
set_option linter.dupNamespace false
set_option linter.hashCommand false
set_option linter.unusedVariables false
set_option linter.style.whitespace false
set_option linter.style.setOption false
set_option linter.style.longLine false
set_option linter.internalConstructors false

set_option maxHeartbeats 1000000

set_option maxRecDepth 2048
open toyvault

/-- [core::fmt::{impl core::fmt::Display for str}::fmt]:
    Source: '/rustc/library/core/src/fmt/mod.rs', lines 2965:4-2965:50
    Name pattern: [core::fmt::{core::fmt::Display<str>}::fmt]
    Visibility: public -/
@[rust_fun "core::fmt::{core::fmt::Display<str>}::fmt"]
axiom Str.Insts.CoreFmtDisplay.fmt
  :
  Str → core.fmt.Formatter → Result ((core.result.Result Unit
    core.fmt.Error) × core.fmt.Formatter)

/-- [alloc::string::{impl alloc::string::ToString for T}::to_string]:
    Source: '/rustc/library/alloc/src/string.rs', lines 2965:4-2965:33
    Name pattern: [alloc::string::{alloc::string::ToString<@T>}::to_string]
    Visibility: public -/
@[rust_fun "alloc::string::{alloc::string::ToString<@T>}::to_string"]
axiom alloc.string.ToString.Blanket.to_string
  {T : Type _} (corefmtDisplayInst : core.fmt.Display T) : T → Result String

/-- [solana_program::pubkey::{impl core::clone::Clone for solana_program::pubkey::Pubkey}::clone]:
    Source: '/cargo/registry/src/index.crates.io-1949cf8c6b5b557f/solana-program-1.18.26/src/pubkey.rs', lines 74:4-74:9
    Name pattern: [solana_program::pubkey::{core::clone::Clone<solana_program::pubkey::Pubkey>}::clone]
    Visibility: public -/
@[rust_fun
  "solana_program::pubkey::{core::clone::Clone<solana_program::pubkey::Pubkey>}::clone"]
def solana_program.pubkey.Pubkey.Insts.CoreCloneClone.clone
  (self : solana_program.pubkey.Pubkey) : Result solana_program.pubkey.Pubkey :=
  -- `#[derive(Clone, Copy)]` on `Pubkey([u8; 32])`: the clone is `*self`.
  ok self

/-- [toyvault::error::{impl core::fmt::Display for toyvault::error::VaultError}::fmt]:
    Source: 'src/error.rs', lines 3:0-3:13
    Visibility: public -/
axiom error.VaultError.Insts.CoreFmtDisplay.fmt
  :
  error.VaultError → core.fmt.Formatter → Result ((core.result.Result Unit
    core.fmt.Error) × core.fmt.Formatter)
