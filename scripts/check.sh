#!/bin/sh
# Everything CI checks. Run it from anywhere; it needs `blood` on PATH.
set -eu
cd "$(dirname "$0")/.."

blood check --all-errors
blood test
blood lint .

(cd examples/counter && blood build -o bin/counter)
counter=$PWD/examples/counter/bin/counter

# One event through the built program, as the plugin's Lua sends it.
printf '%s\n' \
    '{"op":"init","state":{},"size":[40,8]}' \
    '{"op":"key","event":{"key":"space"}}' \
    '{"op":"draw","width":40,"height":8}' \
    '{"op":"shutdown"}' | "$counter" | grep -q 'Count: 1'

# install and uninstall against a throwaway Rex config directory.
config=$(mktemp -d)
trap 'rm -rf "$config"' EXIT
"$counter" install "$config" >/dev/null
test -f "$config/rexkit_counter/block.lua"
"$counter" uninstall "$config" >/dev/null
test ! -e "$config/rexkit_counter"
test ! -s "$config/init.lua"

echo "all checks passed"
