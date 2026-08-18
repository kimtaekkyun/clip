# clip

Copy terminal output to the local clipboard and a shared server buffer over
SSH.

## Install

```bash
tmp="$(mktemp)" && curl -fsSL https://raw.githubusercontent.com/kimtaekkyun/clip/main/clip -o "$tmp" && mkdir -p "$HOME/.local/bin" && install -m 755 "$tmp" "$HOME/.local/bin/clip" && rm -f "$tmp"
```

This installs the latest script from `main`. Review or pin a release for
automated use.

## Usage

```bash
command | clip
clip -p
clip -p | another-command
```

- `clip` stores the input on the server and sends it to the local clipboard
  through OSC 52.
- `clip -p` prints the shared server buffer; it does not read the local
  clipboard or insert text into the current shell prompt.
- ANSI CSI formatting sequences are removed before storing and copying.

The server buffer is shared by the same user on the same host, across SSH
sessions and tmux panes. It is stored in `$XDG_RUNTIME_DIR/clip/buffer`, or
`~/.cache/clip/buffer` when `XDG_RUNTIME_DIR` is unavailable. The directory
and file are private to the user.

## Requirements

- Bash 3.2+
- `base64`, `tr`, `sed`, `mktemp`, `chmod`, `mv`, and `cat`
- An OSC 52-capable terminal for local clipboard integration

The server buffer works even when OSC 52 is unsupported. Windows Terminal,
iTerm2, Kitty, WezTerm, and Alacritty support OSC 52 clipboard writes.
macOS Terminal.app and Ubuntu's default GNOME Terminal currently do not.

For tmux passthrough, recent versions may require:

```tmux
set -g allow-passthrough on
```

## Test

```bash
tests/clip_test.sh
```

## License

MIT. See [LICENSE](LICENSE).
