#!/usr/bin/env bash
set -euo pipefail

root_dir=$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
clip="$root_dir/clip"
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT

mkdir -p "$test_dir/home" "$test_dir/runtime"

run_clip() {
    XDG_RUNTIME_DIR="$test_dir/runtime" \
        HOME="$test_dir/home" \
        "$@"
}

assert_file_equals() {
    local expected="$1"
    local actual="$2"
    printf '%s' "$expected" > "$test_dir/expected"
    cmp "$test_dir/expected" "$actual"
}

bash -n "$clip"

printf '\033[01;31m\033[Kclip\033[m\033[K\n' |
    env -u TMUX XDG_RUNTIME_DIR="$test_dir/runtime" HOME="$test_dir/home" \
    "$clip" > "$test_dir/direct-osc"
run_clip "$clip" -p > "$test_dir/direct-buffer"
assert_file_equals $'clip\n' "$test_dir/direct-buffer"

direct_osc=$(cat "$test_dir/direct-osc")
[[ "$direct_osc" == $'\033]52;c;'* ]]
[[ "$direct_osc" == *$'\007' ]]

printf 'tmux copy\n' |
    TMUX=1 XDG_RUNTIME_DIR="$test_dir/runtime" HOME="$test_dir/home" \
    "$clip" > "$test_dir/tmux-osc"
tmux_osc=$(cat "$test_dir/tmux-osc")
[[ "$tmux_osc" == $'\033Ptmux;\033\033]52;c;'* ]]
[[ "$tmux_osc" == *$'\007\033\\' ]]
run_clip "$clip" -p > "$test_dir/tmux-buffer"
assert_file_equals $'tmux copy\n' "$test_dir/tmux-buffer"

mkdir -p "$test_dir/fallback-home"
printf 'fallback copy\n' |
    env -u TMUX -u XDG_RUNTIME_DIR HOME="$test_dir/fallback-home" \
    "$clip" > /dev/null
env -u XDG_RUNTIME_DIR HOME="$test_dir/fallback-home" "$clip" -p > "$test_dir/fallback-buffer"
assert_file_equals $'fallback copy\n' "$test_dir/fallback-buffer"

if run_clip "$clip" --server-only >/dev/null 2>&1; then
    printf 'unexpected option accepted: --server-only\n' >&2
    exit 1
fi

printf 'clip tests passed\n'
