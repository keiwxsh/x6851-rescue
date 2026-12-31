#!/usr/bin/env bash
# Unduh DA_BR.bin (MT6855) dari attachment MrAnimo! / XDA + verifikasi SHA256.
set -euo pipefail
cd "$(dirname "$0")/.."
URL="https://github.com/user-attachments/files/26334774/DA_BR.bin.zip"
EXPECTED_ZIP="b6af31a91da6808b3afc5e41cbcaee48abe97e2bbf0eacbeb66bc6b6e512a076"
EXPECTED_BIN="5020b1e7e1cf663a0958af67d62158470065cea0a4a03bfdcbaeadeabbcde0ff"
if [ ! -f DA_BR.bin.zip ]; then
  echo "Downloading DA_BR.bin.zip..."
  curl -LfsS --retry 3 -o DA_BR.bin.zip "$URL"
fi
echo "$EXPECTED_ZIP  DA_BR.bin.zip" | sha256sum -c -
unzip -o DA_BR.bin.zip DA_BR.bin >/dev/null
echo "$EXPECTED_BIN  DA_BR.bin" | sha256sum -c -
ls -lh DA_BR.bin
cat <<'MSG'
CATATAN: DA_BR.bin berasal dari attachment publik GitHub/XDA. Hash di atas hanya
memastikan file sama dengan yang diuji komunitas, BUKAN jaminan dari MediaTek.
Kalau ragu, cari DA_BR.bin MT6855 dari mtkclient issue #164 dan bandingkan hash.
MSG
