#!/usr/bin/env bash
# Backup partisi penting X6851 via Antumbra (mode BROM 0e8d:2000).
set -uo pipefail
cd "$(dirname "$0")/.."
OUT="${1:-$PWD/backups/x6851-$(date +%Y%m%d-%H%M%S)}"
DA="${DA:-$PWD/DA_BR.bin}"
ANT="${ANT:-$PWD/penumbra/target/release/antumbra}"
if [ ! -f "$DA" ]; then echo "DA tidak ada: $DA (jalankan scripts/fetch-da.sh)" >&2; exit 1; fi
if [ ! -x "$ANT" ]; then echo "antumbra tidak ada: $ANT (jalankan scripts/build-penumbra.sh)" >&2; exit 1; fi
mkdir -p "$OUT"
PARTS=(
  nvram nvdata nvcfg persist protect1 protect2 proinfo
  md1img_a md1img_b md1dsp_a md1dsp_b md3img_a md3img_b
  boot_a boot_b vendor_boot_a vendor_boot_b init_boot_a init_boot_b
  dtbo_a dtbo_b lk_a lk_b
  vbmeta_a vbmeta_b vbmeta_system_a vbmeta_system_b vbmeta_vendor_a vbmeta_vendor_b
  tee1 tee2 seccfg frp
  scp1 scp2 sspm1 sspm2 mcupm1 mcupm2 gz1 gz2 spmfw mcf_ota
)
echo "Output: $OUT"
echo "Membaca GPT..."
if ! "$ANT" pgpt --da "$DA" > "$OUT/gpt.txt" 2> "$OUT/gpt.err"; then
  echo "Gagal baca GPT / device belum di BROM / exploit gagal:" >&2
  cat "$OUT/gpt.err" >&2
  exit 1
fi
FAIL=0
for p in "${PARTS[@]}"; do
  f="$OUT/$p.img"
  if [ -s "$f" ]; then echo "SKIP $p (sudah ada)"; continue; fi
  echo "== backup $p =="
  if "$ANT" read "$p" "$f" --da "$DA" >"$OUT/$p.log" 2>&1; then
    if [ -s "$f" ]; then echo "OK $p ($(du -h "$f" | cut -f1))"; else echo "GAGAL $p (file kosong)"; FAIL=$((FAIL+1)); fi
  else
    echo "GAGAL $p (lihat $OUT/$p.log)"; FAIL=$((FAIL+1))
  fi
done
echo "Selesai. Gagal: $FAIL. Output: $OUT"
[ "$FAIL" -eq 0 ]
