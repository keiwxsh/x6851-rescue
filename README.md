# X6851 Rescue Kit

Toolkit darurat untuk **Infinix NOTE 40 Pro 5G (`X6851`, MediaTek MT6855 / Dimensity 7020, Android 16)** yang brick / hanya masuk **BROM mode MediaTek V6 (`0e8d:2000`)**.

> ⚠️ **Peringatan**
> - Khusus **X6851**. Jangan pernah flash `lk` / `vbmeta` dari **X6851B** ke X6851.
> - Ini bukan jaminan sembuh total. Preloader X6851 Android 16 `.160` bisa sudah dipatch terhadap exploit V6; kalau stage 2/3 gagal, tetap perlu bantuan servis/box resmi.
> - Jangan pernah flash atau format `nvram`, `nvdata`, `nvcfg` dari HP lain. Baseband/IMEI bisa rusak permanen.
> - Jangan sentuh `preloader` kecuali benar-benar yakin image-nya dari firmware X6851 yang sama.
> - Semua risiko ditanggung sendiri. Backup dulu partisi penting kalau HP masih bisa masuk BROM.

## Metode

Berdasarkan laporan **MrAnimo!** di XDA (post #90586075) yang berhasil unbrick Infinix Note 40 5G / X6855 (MT6855 sama):

1. **Penumbra/Antumbra** (`github.com/shomykohai/penumbra`) — exploit BROM V6 / XML DA2 (HeapBait/Hakujoudai) untuk bypass security.
2. **DA_BR.bin MT6855** — Download Agent dari `bkerler/mtkclient` issue #164, dishare juga di thread XDA.
3. Masuk BROM `0e8d:2000`, lalu baca/tulis partisi lewat Antumbra.

Referensi:
- XDA: https://xdaforums.com/t/bypass-for-x6855-mt6855-mediatek-dimensity-7020-5g-dimensity-930.4736315/
- mtkclient issue #164: https://github.com/bkerler/mtkclient/issues/164
- Penumbra docs: https://penumbra.itssho.my/

## Kebutuhan

- Linux x86_64 (disarankan Ubuntu/Debian). Windows bisa, tapi toolkit ini fokus Linux.
- Rust, Git, `libudev-dev`, `glib`/`libglib2.0-dev`, `pkg-config`, `systemd-dev`
- Kabel USB data yang bagus, langsung ke port USB belakang PC (hindari hub)
- Firmware stock X6851: repo `keiwxsh/x6851-stock-dump` atau OTA `.160`

## Quick start

```bash
git clone https://github.com/keiwxsh/x6851-rescue.git
cd x6851-rescue

./scripts/install-deps.sh       # Debian/Ubuntu; logout/login setelah join grup dialout
./scripts/fetch-da.sh           # ambil DA_BR.bin + cek SHA256
./scripts/build-penumbra.sh     # clone + build antumbra
./scripts/backup-critical.sh ~/x6851-backup
```

Masuk BROM:
1. Matikan HP total.
2. Tekan dan tahan kombinasi tombol (biasanya **Volume Up + Volume Down**, atau **Power + Volume Up + Volume Down**), lalu colok USB.
3. Cek `lsusb | grep -i 0e8d` → harus muncul `0e8d:2000`.
4. Kalau belum terdeteksi, cabut-colok ulang sambil menahan tombol; coba beberapa kali.

Contoh perintah manual:

```bash
DA=./DA_BR.bin
ANT=./penumbra/target/release/antumbra

# lihat daftar partisi
$ANT pgpt --da "$DA"

# baca partisi
$ANT read boot_a boot_a.img --da "$DA"

# tulis partisi
$ANT write boot_a boot_a.img --da "$DA"

# reboot normal
$ANT reboot normal --da "$DA"
```

> Catatan: komentar XDA memakai sintaks lama `--cli -d DA_BR.bin`. Build Penumbra terbaru memakai `--da <file>`; cek `antumbra --help`.
> Kalau muncul `hardware fault or protocol violation` di tengah proses, ulangi dengan timing koneksi USB berbeda.

## Backup wajib sebelum eksperimen

Minimal backup partisi di bawah ini via `scripts/backup-critical.sh`:

- Identitas/radio: `nvram`, `nvdata`, `nvcfg`, `persist`, `protect1`, `protect2`, `proinfo`, `md1img_a/b`, `md1dsp_a/b`, `md3img_a/b`
- Boot: `boot_a/b`, `vendor_boot_a/b`, `init_boot_a/b`, `dtbo_a/b`, `lk_a/b`
- Verified boot: `vbmeta_a/b`, `vbmeta_system_a/b`, `vbmeta_vendor_a/b`
- Keamanan/TEE: `tee1`, `tee2`, `seccfg`, `frp`
- Firmware lain: `scp1/2`, `sspm1/2`, `mcupm1/2`, `gz1/2`, `spmfw`, `mcf_ota`

Jangan backup `super`/`userdata` lewat BROM kalau tidak perlu — besar dan lama; ambil image super dari OTA/repo stock.

## Flash stock

Contoh restore boot yang rusak (pastikan image dari build X6851):

```bash
./scripts/flash-partition.sh boot_a /path/ke/stock/boot.img
./scripts/flash-partition.sh boot_b /path/ke/stock/boot.img
```

Script ini menolak partisi berbahaya (`preloader`, `nvram`, `nvdata`, `nvcfg`) kecuali diset `ALLOW_DANGEROUS=1`, dan selalu minta konfirmasi ketik nama partisi.

Untuk restore penuh, flash image stock yang sesuai (`boot`, `vendor_boot`, `dtbo`, `vbmeta*`, logical `super`, `vendor_dlkm`, `odm_dlkm`, `system_dlkm`) — ikuti urutan firmware SP Flash Tool / scatter X6851.

## File di repo

- `scripts/install-deps.sh` — install dependency Linux
- `scripts/fetch-da.sh` — unduh `DA_BR.bin` dari attachment GitHub + validasi SHA256
- `scripts/build-penumbra.sh` — clone dan compile Penumbra/Antumbra
- `scripts/backup-critical.sh` — backup partisi penting via Antumbra
- `scripts/flash-partition.sh` — wrapper flash aman + konfirmasi

## Kredit

- **shomykohai** — Penumbra/Antumbra
- **bkerler** — mtkclient dan DA_BR.bin
- **MrAnimo!** — laporan recovery X6855 MT6855 di XDA
- Komunitas XDA, MTK-bypass, dan R0rt1z2 untuk riset exploit MediaTek
