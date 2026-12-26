#!/bin/sh
set -e

ARCH="$(uname -m)"
if [ "$ARCH" != "aarch64" ] && [ "$ARCH" != "arm64" ]; then
    echo "[eror] Skrip ini untuk Termux / Linux ARM64 (terdeteksi: $ARCH)" >&2
    exit 1
fi

mkdir -p sementara
echo "[info] Mem-backup biner ARM64 lama ke sementara/..."
cp bin/vue-elf64-arm64 sementara/vue-elf64-arm64.bak
cp bin/perify-arm64 sementara/perify-arm64.bak
cp bin/br-vu-arm64 sementara/br-vu-arm64.bak

echo "[info] 1/5 Membangun ulang vue-elf64-arm64..."
cp arsitek-vu/elf-arm64.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./sementara/vue-elf64-arm64.bak
cp sementara/v5_keluaran.elf bin/vue-elf64-arm64 && chmod +x bin/vue-elf64-arm64

echo "[info] 2/5 Membangun ulang perify-arm64..."
cp arsitek-vu/perify-sec.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf bin/perify-arm64 && chmod +x bin/perify-arm64

echo "[info] 3/5 Membangun ulang br-vu-arm64..."
cp berries-vu/sumber/utama.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf bin/br-vu-arm64 && chmod +x bin/br-vu-arm64

echo "[info] 4/5 Membangun br-ai-arm64 (Berries AI Mode Terisolasi)..."
cp berries-vu/sumber/mode_ai.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf bin/br-ai-arm64 && chmod +x bin/br-ai-arm64

echo "[info] 5/5 Membangun biner pelatih & inferensi contoh/proyek_ai..."
mkdir -p contoh/proyek_ai/hasil
cp contoh/proyek_ai/latih_proyek.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/proyek_ai/hasil/latih && chmod +x contoh/proyek_ai/hasil/latih
cp contoh/proyek_ai/infer_proyek.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/proyek_ai/hasil/infer && chmod +x contoh/proyek_ai/hasil/infer
cp contoh/proyek_ai/penyesuaian_proyek.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/proyek_ai/hasil/sesuaikan && chmod +x contoh/proyek_ai/hasil/sesuaikan
cp contoh/proyek_ai/generatif_proyek.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/proyek_ai/hasil/generatif && chmod +x contoh/proyek_ai/hasil/generatif

echo "[info] Menjalankan verifikasi akhir..."
./bin/br diagnosa
./bin/br uji
./uji_sdk_ui.sh
echo "[mantap] Pembangunan ulang & verifikasi ARM64 selesai!"
