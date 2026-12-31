#!/bin/sh
set -eu

BASE_URL="https://github.com/theneotic/rot/releases/latest/download"
INSTALL_DIR="$HOME/.local/bin"
DEST="$INSTALL_DIR/rotc"

os="$(uname -s)"
arch="$(uname -m)"

case "$os" in
  Linux)
    case "$arch" in
      x86_64|amd64)
        asset="rotc-linux-x64"
        ;;
      *)
        printf 'Error: unsupported Linux architecture: %s (expected x86_64)\n' "$arch" >&2
        exit 1
        ;;
    esac
    ;;
  Darwin)
    case "$arch" in
      arm64|aarch64)
        asset="rotc-macos-arm64"
        ;;
      *)
        printf 'Error: unsupported macOS architecture: %s (expected arm64)\n' "$arch" >&2
        exit 1
        ;;
    esac
    ;;
  *)
    printf 'Error: unsupported OS: %s (on Windows, use install.ps1)\n' "$os" >&2
    exit 1
    ;;
esac

url="$BASE_URL/$asset"
tmp_file="$DEST.tmp.$$"

cleanup() {
  rm -f "$tmp_file"
}
trap cleanup EXIT INT TERM

printf '\n  ROT // Unix Installer\n'
printf '  Target: %s\n\n' "$DEST"

mkdir -p "$INSTALL_DIR"

printf '  Downloading %s...\n' "$asset"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$url" -o "$tmp_file"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$tmp_file" "$url"
else
  printf 'Error: curl or wget is required to download rotc.\n' >&2
  exit 1
fi

chmod +x "$tmp_file"
mv "$tmp_file" "$DEST"
trap - EXIT INT TERM

case ":${PATH:-}:" in
  *":$INSTALL_DIR:"*)
    ;;
  *)
    printf '\n  Note: %s is not in your PATH.\n' "$INSTALL_DIR"
    printf '  Add it to your shell profile (~/.bashrc, ~/.zshrc, or ~/.profile):\n'
    printf '    export PATH="$HOME/.local/bin:$PATH"\n'
    ;;
esac

printf '\n  Verifying installation...\n'
printf '  '
"$DEST" --version
printf '\n  Getting Started:\n'
printf '    rotc --help\n'
printf '    rotc build hello.rot --native --run\n'
printf '    rotc build hello.rot --web --html --run\n\n'
