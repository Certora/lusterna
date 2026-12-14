module
public import LusternaLib.AnchorLang.AccountLoader
public import LusternaLib.AnchorLang.Context
public import LusternaLib.AnchorLang.Error

@[expose] public section

/-- `anchor_lang::Bumps`. `Self_Bumps` is the associated type `Bumps`. -/
structure anchor_lang.Bumps (Self : Type _) (Self_Bumps : Type _) where
