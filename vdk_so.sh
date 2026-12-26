#!/bin/sh
set -eu

INP="${1:-contoh/berry_vue_demo/app_warna.vu}"
MODE="${2:-}"
ARCH="$(uname -m)"
CC="./bin/vue-elf64-arm64"
case "$ARCH" in
  x86_64|amd64) CC="./bin/vue-elf64-x86_64" ;;
esac

if [ ! -f "$INP" ]; then
  echo "[eror] Berkas .vu tidak ditemukan: $INP"
  exit 1
fi

mkdir -p sementara hasil
cp "$INP" sementara/vdk_so_masukan.vu
cp arsitek-vu/vue-so-dinamis.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
"$CC"
chmod +x sementara/v5_keluaran.elf
./sementara/v5_keluaran.elf
ls -lh hasil/libvue_x86_64.so hasil/libvue_arm64.so

if [ "$MODE" = "--apk" ]; then
  echo "[proses] Merakit & menandatangani APK dari .so dinamis..."
  for alat in vue-axml vue-apk-pack vue-apk-sign-dyn; do
    cp "arsitek-vu/${alat}.vu" sementara/v5_masukan.vu
    rm -f sementara/v5_keluaran.elf
    "$CC" >/dev/null
    chmod +x sementara/v5_keluaran.elf
    out="$(./sementara/v5_keluaran.elf)"
    echo "[mantap] $alat -> $out"
  done
  cp -f hasil/vueapp-signed-dyn.apk hasil/berry-vue-signed.apk

  if command -v apksigner >/dev/null 2>&1; then
    if ! apksigner verify hasil/berry-vue-signed.apk >/dev/null 2>&1; then
      echo "[info] Penandatangan native belum lolos apksigner; fallback ke apksigner (v2+v3)..."
      KS="sementara/vue_debug.jks"
      if [ ! -f "$KS" ]; then
        keytool -genkeypair -keystore "$KS" -storepass android -keypass android \
          -alias vue -keyalg RSA -keysize 2048 -validity 3650 \
          -dname "CN=Vue Debug, O=Viana Studio, C=ID" >/dev/null 2>&1
      fi
      apksigner sign --ks "$KS" --ks-pass pass:android --key-pass pass:android \
        --out hasil/berry-vue-signed.apk hasil/vueapp-unsigned.apk
    fi
    if apksigner verify --verbose hasil/berry-vue-signed.apk >/dev/null 2>&1; then
      echo "[ok] apksigner verify: Verifies"
    else
      echo "[eror] apksigner verify gagal!"
      exit 1
    fi
  fi
  ls -lh hasil/berry-vue-signed.apk
fi
