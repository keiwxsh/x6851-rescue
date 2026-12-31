#!/usr/bin/env bash
# Install dependency build Penumbra/Antumbra di Debian/Ubuntu.
set -euo pipefail
if ! command -v apt-get >/dev/null 2>&1; then
  echo "Script ini untuk Debian/Ubuntu. Install manual: rust, git, libudev-dev, libglib2.0-dev, pkg-config, systemd-dev" >&2
  exit 1
fi
sudo apt-get update
sudo apt-get install -y build-essential git curl unzip pkg-config libudev-dev libglib2.0-dev systemd-dev ca-certificates
if ! command -v cargo >/dev/null 2>&1; then
  echo "Rust belum ada. Install via rustup:"
  echo "  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y"
  echo "  source \"\$HOME/.cargo/env\""
  echo "Atau: sudo apt-get install -y cargo rustc"
else
  cargo --version
fi
if getent group dialout >/dev/null 2>&1; then
  sudo usermod -aG dialout "$USER" || true
  echo "User $USER ditambahkan ke grup dialout (logout/login ulang agar aktif)."
fi
