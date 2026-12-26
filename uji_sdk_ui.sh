#!/bin/sh
set -u

HJ="$(printf '\033[1;38;5;78m')"
MR="$(printf '\033[1;38;5;203m')"
BR="$(printf '\033[1;38;5;39m')"
RS="$(printf '\033[0m')"
if [ -n "${NO_COLOR:-}" ]; then HJ=""; MR=""; BR=""; RS=""; fi

lolos=0
gagal=0
ok()  { printf "%s[mantap] LOLOS:%s %s\n" "$HJ" "$RS" "$1"; lolos=$((lolos+1)); }
err() { printf "%s[eror] GAGAL:%s %s\n" "$MR" "$RS" "$1"; gagal=$((gagal+1)); }

ROOT="$(pwd)"
ARCH="$(uname -m)"
printf "%s[info]%s Menguji Vue-Lang SDK UI & Software Renderer di %s...\n" "$BR" "$RS" "$ARCH"

# 1. Uji br uji
if ./bin/br uji >/dev/null 2>&1; then
  ok "1. Pengujian unit ./bin/br uji lolos"
else
  err "1. Pengujian unit ./bin/br uji gagal"
fi

# 2. Uji komentar // di impor modul (contoh/proyek/main.vu)
TMP_M="sementara/uji_modul_komentar_sh"
rm -rf "$TMP_M"
mkdir -p "$TMP_M/sumber" "$TMP_M/hasil"
cp -r contoh/proyek/apkgokil "$TMP_M/sumber/"
cp contoh/proyek/main.vu "$TMP_M/sumber/utama.vu"
printf '#identitas\n    nama "uji_modul"\n    versi "1.0.0"\n    jenis "biner"\n#pembangunan\n    sumber "sumber/utama.vu"\n    backend "elf64"\n    hasil "hasil"\n' > "$TMP_M/berries.vue"
if (cd "$TMP_M" && "$ROOT/bin/br" bangun >/dev/null 2>&1 && "$ROOT/bin/br" jalan | grep -q "Halo dari modul bertingkat!"); then
  ok "2. Impor modul dengan komentar sejajar // lolos"
else
  err "2. Impor modul dengan komentar sejajar // gagal"
fi
rm -rf "$TMP_M"

# 3. Uji build & render software contoh/mantap
if (cd contoh/mantap && "$ROOT/bin/br" bangun >/dev/null 2>&1 && "$ROOT/bin/br" jalan >/dev/null 2>&1); then
  ok "3. Kompilasi & eksekusi contoh/mantap (perangkat lunak) lolos"
else
  err "3. Kompilasi & eksekusi contoh/mantap gagal"
fi

rgba_sz=$(wc -c < contoh/mantap/hasil/mantap.rgba 2>/dev/null || echo 0)
ppm_sz=$(wc -c < contoh/mantap/hasil/mantap.ppm 2>/dev/null || echo 0)
if [ "$rgba_sz" -eq 76800 ]; then
  ok "4. Buffer RGBA mentah valid (76800 B = 160x120x4)"
else
  err "4. Ukuran buffer RGBA tidak sesuai: $rgba_sz"
fi
if [ "$ppm_sz" -eq 57615 ]; then
  ok "5. Berkas gambar PPM P6 valid (57615 B)"
else
  err "5. Ukuran berkas PPM tidak sesuai: $ppm_sz"
fi

printf "%s[info]%s Ringkasan uji SDK UI (%s): lolos=%d gagal=%d\n" "$BR" "$RS" "$ARCH" "$lolos" "$gagal"
[ "$gagal" -eq 0 ]
