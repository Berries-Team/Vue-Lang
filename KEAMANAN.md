# Kebijakan Keamanan

## Status Proyek

**Vue-Lang** berstatus **EKSPERIMEN**. Compiler, pustaka jaringan native, dan perangkat pendukung masih dalam tahap riset aktif dan belum melalui audit keamanan pihak ketiga secara formal.

## Perlindungan yang Sudah Diterapkan

- **Pembersihan header HTTP anti-CRLF**: `http_bersih_header` di `stdlib/web/http.vu` (dan `contoh/server_halo/server_utama.vu`) menyaring byte `\r` (`13`), `\n` (`10`), dan `\0` (`0`) dari nilai header sebelum dirangkai ke respons HTTP/1.1.
- **Tanpa libc dinamis**: biner ELF64 yang dihasilkan bersifat statis dan tidak bergantung pada pustaka C dinamis eksternal.
- **Verifikasi integritas berkas**: `bin/br kunci` dan `bin/br periksa-kunci` mendukung penguncian `berries.kunci` v2 berbasis Merkle root dengan SHA-256 native (`arsitek-vu/vue-sha256.vu`).
- **Pemeriksaan proyek**: `bin/br audit` dan `bin/perify-*` membantu mendeteksi pola berisiko sebelum biner didistribusikan.

## Melaporkan Celah Keamanan

Jangan membuka *issue* publik untuk celah keamanan yang berpotensi dieksploitasi. Kirimkan laporan secara langsung ke:

- **Rasya Ardiansyah**: `rasyaoi933@gmail.com`

Sertakan informasi berikut dalam laporan:

1. Arsitektur dan sistem operasi (`x86_64` Linux atau `ARM64` Android/Termux).
2. Versi biner atau commit terkait.
3. Langkah reproduksi minimal atau kode contoh `.vu`.
4. Dampak yang diamati serta usulan perbaikan bila ada.
