# clip

Copy terminal output to two places at once:

1. the local clipboard through OSC 52
2. a user-private buffer on the remote machine

This is useful when working over SSH. The local terminal can receive the
content with its normal paste shortcut, while other SSH sessions or tmux panes
can read the same server buffer with `clip -p`.

## Usage

```bash
command | clip
clip -p
clip -p | another-command
```

`clip` removes ANSI CSI formatting sequences before storing or copying the
input, so colored command output becomes plain text.

`clip -p` prints the server buffer; it does not query the local OS clipboard
and does not insert text into the current shell's readline prompt.

## How it works

The command stores the cleaned input atomically in:

```text
$XDG_RUNTIME_DIR/clip/buffer
```

If `XDG_RUNTIME_DIR` is unavailable, it uses `~/.cache/clip/buffer`. The
directory is mode `700` and the buffer is mode `600`. The buffer is shared by
the same user on the same server, across SSH sessions and tmux panes.

It then emits an OSC 52 clipboard sequence. The local terminal emulator
receives that sequence through SSH and, if supported, writes the decoded
content to the local OS clipboard. OSC 52 support is terminal-specific; it is
not a universal OS clipboard API.

When running inside tmux, the sequence uses tmux passthrough. Recent tmux
versions may require this option:

```tmux
set -g allow-passthrough on
```

## Requirements

- Bash 3.2 or newer
- `base64`, `tr`, `sed`, `mktemp`, `chmod`, `mv`, and `cat`
- a terminal emulator with OSC 52 support for local clipboard integration

The server buffer works even when the terminal does not support OSC 52.

Known terminal support varies by version and configuration. Windows Terminal,
iTerm2, Kitty, WezTerm, and Alacritty support OSC 52 clipboard writes.
macOS Terminal.app and Ubuntu's default GNOME Terminal do not currently
support them.

## Installation

### One-line installation

```bash
tmp="$(mktemp)" && curl -fsSL https://raw.githubusercontent.com/kimtaekkyun/clip/main/clip -o "$tmp" && mkdir -p "$HOME/.local/bin" && install -m 755 "$tmp" "$HOME/.local/bin/clip" && rm -f "$tmp"
```

This installs the latest script from the `main` branch. Review or pin a
release before using it in an automated environment.

### From a checkout

```bash
mkdir -p "$HOME/.local/bin"
install -m 755 clip "$HOME/.local/bin/clip"
```

Make sure `$HOME/.local/bin` is in your `PATH`.

## Testing

```bash
tests/clip_test.sh
```

## License

MIT. See [LICENSE](LICENSE).
