#[macro_export]
macro_rules! msg {
    ($fmt:expr $(, $($rest:tt)*)?) => {{
        let _ = $fmt;
        $crate::__msg_args!($($($rest)*)?);
    }};
}

/// Evaluates each argument of `msg!` after the format string. An argument is
/// an expression or `name = expression`.
#[doc(hidden)]
#[macro_export]
macro_rules! __msg_args {
    () => {};
    ($name:ident = $arg:expr $(, $($rest:tt)*)?) => {
        let _ = $arg;
        $crate::__msg_args!($($($rest)*)?);
    };
    ($arg:expr $(, $($rest:tt)*)?) => {
        let _ = $arg;
        $crate::__msg_args!($($($rest)*)?);
    };
}
