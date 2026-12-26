# Riwayat Perubahan

Seluruh rilis berada dalam jalur **EKSPERIMEN**.

## v1.7.3 — Pembersihan Bahasa Murni dan Dokumentasi GitHub

- Membersihkan repositori dari berkas duplikat lama (`vue-ai/`), folder keluaran build (`hasil/`, `contoh/*/hasil/`), log, model uji, snapshot compiler tahap lama (`elf-arm64-s3..s6.vu`), dan biner cadangan (`*.bak`).
- Menggabungkan biner `ARM64` terbaru dari perangkat uji Termux (`bin/br-ai-arm64`, `bin/br-vu-arm64`, `bin/perify-arm64`, `bin/vue-elf64-arm64`) agar direktori `bin/` simetris antara `x86_64` dan `ARM64`.
- Menambahkan aset visual resmi (`aset/logo-vue.png`, `aset/maskot-berries.png`), badge SVG, diagram arsitektur SVG, dan diagram jaringan SVG tanpa penggunaan emoji.
- Melengkapi dokumentasi teknis Bahasa Indonesia (`dokumentasi/*.md`), `KONTRIBUTOR.md`, `KEAMANAN.md`, `.gitignore`, dan template GitHub di `.github/`.
- Verifikasi `./bin/br uji` pada `x86_64`: `ringkas:14:0` (151 ms).

## v1.7.2 — Perbaikan Kompatibilitas ARM64 Server HTTP/1.1

- Mengganti seluruh escape `\"` pada string JSON di `contoh/server_halo/server_utama.vu` menjadi `q := teks::dari_byte(34)` karena parser string `elf-arm64.vu` belum mendukung escape `\"`.
- Menambahkan blok `rk == "jaringan"` pada statement `:=` di `arsitek-vu/elf-arm64.vu` agar hasil `req := jaringan::baca(klien)` ditandai sebagai `teks` via `tandai_teks`.
- Mengganti karakter non-ASCII pada respons HTML contoh server menjadi ASCII murni (`-`).
- Memastikan keseimbangan kurung kurawal pada `arsitek-vu/elf-arm64.vu` (1002 pasang) dan uji langsung HTTP/1.1 `x86_64` tetap lulus (`RC: 0`).

## v1.7.1 — Paritas Syscall Jaringan Native ke ARM64

- Menambahkan 5 fungsi pemancar kode mesin `ARM64` di `arsitek-vu/elf-arm64.vu`: `emit_rt_jaringan_{server_buka, terima, baca, kirim, tutup}` (syscall Linux `aarch64`: `198`, `208`, `200`, `201`, `202`, `63`, `64`, `57`).
- Menambahkan dispatch ekspresi dan statement `jaringan::` di `arsitek-vu/elf-arm64.vu`.
- Meratakan konkatenasi `log_req` sebelum `arus::baris` pada `contoh/server_halo/server_utama.vu`.
- *Self-host* `bin/vue-elf64-arm64` di Poco X3 Pro Termux menghasilkan `ELF_ARM64_M19:ok`.

## v1.7.0 — Subsistem Jaringan dan Server HTTP/1.1 Native (`x86_64`)

- Menambahkan 5 syscall TCP Linux native pada namespace `jaringan::` di `arsitek-vu/elf-x86_64.vu` (`server_buka`, `terima`, `baca`, `kirim`, `tutup`) tanpa C++ maupun libc.
- Melakukan *self-host* `bin/vue-elf64-x86_64` (`ELF_X86_64:ok`).
- Menambahkan `stdlib/jaringan/rute.vu`, `stdlib/jaringan/server.vu`, dan `contoh/server_halo/server_utama.vu`.
- Uji langsung HTTP/1.1 pada `x86_64`: `GET /sehat` (`200`), `GET /info` (`200`), `GET /` (`200`), `GET /tidak_ada` (`404`), `RC: 0`.
