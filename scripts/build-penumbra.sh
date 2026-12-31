#!/usr/bin/env bash
# Clone dan build Penumbra/Antumbra.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ ! -d penumbra/.git ]; then
  git clone https://github.com/shomykohai/penumbra.git penumbra
fi
cd penumbra
git fetch --depth 1 origin main || true
git checkout -B rescue-build FETCH_HEAD 2>/dev/null || git checkout -B rescue-build origin/main 2>/dev/null || true
if ! command -v cargo >/dev/null 2>&1; then
  echo "cargo tidak ditemukan. Jalankan scripts/install-deps.sh lalu install Rust." >&2
  exit 1
fi
export PKG_CONFIG_PATH="/usr/lib/x86_64-linux-gnu/pkgconfig:/usr/share/pkgconfig:${PKG_CONFIG_PATH:-}"
cargo build --release
ls -lh target/release/antumbra
./target/release/antumbra --help | head -40 || true
