#!/bin/sh
set -eu

repository="https://raw.githubusercontent.com/kimtaekkyun/clip/main"
install_dir="${CLIP_INSTALL_DIR:-$HOME/.local/bin}"

mkdir -p "$install_dir"
temporary_file=$(mktemp "$install_dir/clip.XXXXXX")
trap 'rm -f "$temporary_file"' EXIT

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$repository/clip" -o "$temporary_file"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$temporary_file" "$repository/clip"
else
    printf 'clip: curl or wget is required to download\n' >&2
    exit 1
fi

chmod 755 "$temporary_file"
mv -f "$temporary_file" "$install_dir/clip"
trap - EXIT

printf 'Installed %s\n' "$install_dir/clip"

case ":$PATH:" in
    *":$install_dir:"*) ;;
    *)
        printf 'clip: %s is not in PATH, add it to your shell profile:\n' "$install_dir" >&2
        printf '  export PATH="%s:$PATH"\n' "$install_dir" >&2
        ;;
esac
