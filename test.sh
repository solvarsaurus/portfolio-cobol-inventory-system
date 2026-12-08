#!/bin/sh
# Compile the program, run it, and diff the report against expected_output.txt.
# Usage: ./test.sh [source.cob]   (needs GnuCOBOL 3.x: cobc)
set -e
cd "$(dirname "$0")"
src=${1:-CAT_LOGISTICS.cob}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cobc -x -free "$src" -o "$tmp/prog"
"$tmp/prog" > "$tmp/out.txt"
diff -u expected_output.txt "$tmp/out.txt" && echo "PASS: report matches expected_output.txt"
