module
public import Aeneas
public import LusternaLib
public import Extraction.Types

/-!
# Functions over the `transparent` types of the `anchor-lang` stub

Aeneas generates the types that `transparent` in `lusterna-stubs/stubs.toml`
lists into `Extraction/Types.lean`, inside the namespace of the crate, so
`LusternaLib` cannot define the functions over them.
-/

@[expose] public section

open Aeneas Aeneas.Std WP
open stub_anchor_lang
