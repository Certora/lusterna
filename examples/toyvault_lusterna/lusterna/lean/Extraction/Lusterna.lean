module
public import LusternaLib.Fixed
public import LusternaLib.Uint
@[expose] public section

instance : LusternaLib.OverflowSettings := { overflowChecks := false, debugAssertions := false }
