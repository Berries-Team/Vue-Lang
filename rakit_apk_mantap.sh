#!/bin/sh
set -eu

HJ="$(printf '\033[1;38;5;78m')"
BR="$(printf '\033[1;38;5;39m')"
RS="$(printf '\033[0m')"
if [ -n "${NO_COLOR:-}" ]; then HJ=""; BR=""; RS=""; fi

ARCH="$(uname -m)"
CC="./bin/vue-elf64-arm64"
case "$ARCH" in
  x86_64|amd64) CC="./bin/vue-elf64-x86_64" ;;
esac

mkdir -p sementara hasil
printf "%s[proses]%s Merakit APK dengan compiler native Vue (%s)...\n" "$BR" "$RS" "$ARCH"

for alat in vue-axml vue-so vue-apk-pack vue-apk-sign-dyn; do
  cp "arsitek-vu/${alat}.vu" sementara/v5_masukan.vu
  rm -f sementara/v5_keluaran.elf
  "$CC" >/dev/null
  chmod +x sementara/v5_keluaran.elf
  out="$(./sementara/v5_keluaran.elf)"
  printf "%s[mantap]%s %s -> %s\n" "$HJ" "$RS" "$alat" "$out"
done

cp -f hasil/vueapp-signed-dyn.apk hasil/mantap-signed.apk
sz=$(wc -c < hasil/mantap-signed.apk)
printf "%s[mantap]%s APK siap: hasil/mantap-signed.apk (%s B)\n" "$HJ" "$RS" "$sz"
