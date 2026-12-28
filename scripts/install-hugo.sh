#!/usr/bin/env bash
# Bootstraps Hugo Extended into ~/.local/bin/hugo on Ubuntu/Debian Linux (no sudo required).
set -euo pipefail

HUGO_VERSION="${HUGO_VERSION:-0.173.2}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64)  HUGO_ARCH="amd64" ;;
  aarch64|arm64) HUGO_ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: $ARCH" >&2
    exit 1
    ;;
esac

TARBALL="hugo_extended_${HUGO_VERSION}_linux-${HUGO_ARCH}.tar.gz"
URL="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/${TARBALL}"

if command -v hugo >/dev/null 2>&1; then
  CURRENT="$(hugo version)"
  if [[ "$CURRENT" == *"v${HUGO_VERSION}"* ]]; then
    echo "Hugo v${HUGO_VERSION} is already installed: $(command -v hugo)"
    echo "$CURRENT"
    exit 0
  fi
fi

echo "Downloading Hugo Extended v${HUGO_VERSION} (${HUGO_ARCH})..."
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP_DIR/$TARBALL" "$URL"
elif command -v curl >/dev/null 2>&1; then
  curl -fsSL "$URL" -o "$TMP_DIR/$TARBALL"
else
  echo "Error: neither wget nor curl is installed." >&2
  exit 1
fi

tar -xzf "$TMP_DIR/$TARBALL" -C "$TMP_DIR" hugo
mkdir -p "$INSTALL_DIR"
install -m 0755 "$TMP_DIR/hugo" "$INSTALL_DIR/hugo"

echo "Installed Hugo to $INSTALL_DIR/hugo"
"$INSTALL_DIR/hugo" version

if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  echo "Note: add '$INSTALL_DIR' to your PATH (e.g. export PATH=\"\$HOME/.local/bin:\$PATH\" in ~/.bashrc)."
fi
