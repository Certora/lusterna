#!/usr/bin/env bash
# Usage: delete-stub-types <file> [<crate>...]
#
# Deletes from the Lean file each definition that Aeneas marks with
# `rust_type "<crate>::...` or `rust_trait "<crate>::...` for one of the
# crates. Fails, and leaves the file as it is, if such a definition is in a
# `mutual` group.
set -eo pipefail

file=$1
shift
if [ $# -eq 0 ]; then
    exit 0
fi

awk -v crates="$*" -v file="$file" '
BEGIN {
    # A record is a block of lines up to the next blank line: a definition
    # with its doc comment and attributes
    RS = ""
    n = split(crates, names, " ")
}
# The lines `mutual` and `end` are blocks of their own around the group
$0 == "mutual" { in_mutual = 1 }
$0 == "end" { in_mutual = 0 }
{
    # Whether the block defines an item of one of the crates
    of_crate = 0
    for (i = 1; i <= n; i++) {
        if ($0 ~ ("rust_(type|trait) \"" names[i] "::")) {
            of_crate = 1
        }
    }
    if (of_crate && in_mutual) {
        print file ": a type of the crates `" crates "` is in a `mutual` group" > "/dev/stderr"
        exit 1
    }
    # Skip the block
    if (of_crate) {
        next
    }
    # Print the block, after a blank line if it is not the first one
    if (kept++) {
        printf "\n"
    }
    print
}
' "$file" >"$file.tmp" || {
    rm -f "$file.tmp"
    exit 1
}
mv "$file.tmp" "$file"
