# Panduan Pengembangan di Android Termux (`ARM64`)

Repositori **Vue-Lang** dirancang agar dapat dikompilasi dan diuji langsung di perangkat Android `ARM64` (`aarch64`) menggunakan **Termux**, tanpa memerlukan Android SDK, NDK, Gradle, Java, Kotlin, atau C++.

## 1. Persiapan Awal

Pastikan izin akses penyimpanan sudah diberikan dan beri hak eksekusi pada folder `bin/`:

```sh
termux-setup-storage
cd ~/Vue-Lang
chmod +x bin/*
```

Paket opsional untuk pengujian HTTP dan pengemasan arsip:

```sh
pkg install curl zip unzip -y
```

## 2. *Self-Host* Compiler `ARM64`

Setiap kali `arsitek-vu/elf-arm64.vu` diperbarui, lakukan *self-host* ulang agar biner `bin/vue-elf64-arm64` memuat fitur terbaru:

```sh
mkdir -p sementara
cp arsitek-vu/elf-arm64.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf bin/vue-elf64-arm64
chmod +x bin/vue-elf64-arm64
```

Keluaran berhasil adalah `ELF_ARM64_M19:ok`.

## 3. Membangun dan Menguji Server HTTP/1.1 Native

```sh
cp contoh/server_halo/server_utama.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/server_halo/server_arm64
chmod +x contoh/server_halo/server_arm64
rm -rf sementara

./contoh/server_halo/server_arm64 &
sleep 1
curl -s http://127.0.0.1:18080/sehat; echo
curl -s http://127.0.0.1:18080/info; echo
curl -s http://127.0.0.1:18080/; echo
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:18080/tidak_ada
wait
```

## 4. Pemecahan Masalah Umum

| Gejala | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| `not executable: 64-bit ELF file` | Mencoba menjalankan biner `x86_64` di Termux `ARM64` | Kompilasi ulang berkas `.vu` menggunakan `./bin/vue-elf64-arm64` |
| `ELF_ARM64_GALAT` dengan kode `1` | Ada escape `\"`, panggilan bersarang, atau sintaks yang belum didukung `elf-arm64.vu` | Periksa aturan di [spesifikasi-bahasa.md](spesifikasi-bahasa.md) |
| `Permission denied` pada `./bin/br` | Bit eksekusi hilang setelah ekstrak arsip | Jalankan `chmod +x bin/*` |
| `cannot stat 'sementara/v5_keluaran.elf'` | Kompilasi berhenti sebelum menulis keluaran | Perbaiki kode sumber berdasarkan baris angka `ELF_ARM64_GALAT` |
