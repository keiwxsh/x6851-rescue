#!/usr/bin/env bash
# Wrapper flash partisi via Antumbra dengan konfirmasi.
# Usage: scripts/flash-partition.sh <partition> <image>
set -euo pipefail
cd "$(dirname "$0")/.."
if [ $# -ne 2 ]; then echo "Usage: $0 <partition> <image>" >&2; exit 1; fi
PART="$1"; IMG="$2"
DA="${DA:-$PWD/DA_BR.bin}"
ANT="${ANT:-$PWD/penumbra/target/release/antumbra}"
[ -f "$DA" ] || { echo "DA tidak ada: $DA" >&2; exit 1; }
[ -x "$ANT" ] || { echo "antumbra tidak ada: $ANT" >&2; exit 1; }
[ -f "$IMG" ] || { echo "Image tidak ada: $IMG" >&2; exit 1; }
case "$PART" in
  preloader|preloader_backup|nvram|nvdata|nvcfg)
    if [ "${ALLOW_DANGEROUS:-0}" != "1" ]; then
      echo "DITOLAK: $PART termasuk partisi berbahaya."
      echo "Kalau benar-benar yakin, jalankan ulang dengan ALLOW_DANGEROUS=1" >&2
      exit 2
    fi ;;
esac
if [ "$PART" = "lk_a" ] || [ "$PART" = "lk_b" ] || [[ "$PART" == vbmeta* ]]; then
  echo "PERINGATAN: pastikan $IMG berasal dari X6851, BUKAN X6851B!"
fi
echo "Target : $PART"
echo "Image  : $IMG ($(du -h "$IMG" | cut -f1), sha256 $(sha256sum "$IMG" | cut -d' ' -f1))"
read -r -p "Ketik nama partisi '$PART' untuk konfirmasi: " ans
[ "$ans" = "$PART" ] || { echo "Dibatalkan."; exit 1; }
"$ANT" write "$PART" "$IMG" --da "$DA"
echo "Selesai tulis $PART. Verifikasi dengan: $ANT read $PART /tmp/cek.img --da $DA"
