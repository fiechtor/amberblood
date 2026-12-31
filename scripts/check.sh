#!/bin/sh
# Everything CI checks. Run it from anywhere; it needs `blood` on PATH.
set -eu
cd "$(dirname "$0")/.."

blood check --all-errors
blood test
# The bloodpool sample is left out: it falls back quietly when a file or git is missing, which the
# linter warns about.
blood lint rexkit
blood lint examples/counter

(cd examples/counter && blood build -o bin/counter)
(cd examples/bloodpool && blood build -o bin/bloodpool)
(cd examples/pi-sessions && blood build -o bin/pisessions)
# Built to prove they link. Neither runs outside Rex.
(cd examples/native && blood build native.main -o bin/native)
(cd examples/poraui && blood build dashboard.main -o bin/dashboard)
counter=$PWD/examples/counter/bin/counter

# One key press through the built program, as the plugin's Lua sends it.
printf '%s\n' \
    '{"op":"init","state":{}}' \
    '{"op":"action","name":"add","args":{},"via":"key"}' \
    '{"op":"view"}' \
    '{"op":"shutdown"}' | "$counter" | grep -q '"value":"1"'

# install and uninstall against a throwaway Rex config directory.
config=$(mktemp -d)
trap 'rm -rf "$config"' EXIT
"$counter" install "$config" >/dev/null
test -f "$config/rexkit_counter/block.lua"
"$counter" uninstall "$config" >/dev/null
test ! -e "$config/rexkit_counter"
test ! -s "$config/init.lua"

echo "all checks passed"
