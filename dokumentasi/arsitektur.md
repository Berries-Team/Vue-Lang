# Arsitektur Compiler Vue-Lang

Dokumen ini menjelaskan cara kerja backend statis **ELF64** pada **Vue-Lang** untuk **`x86_64` Linux** dan **`ARM64` (`aarch64`) Android/Termux**. Seluruh proses kompilasi hingga pemanggilan kernel berjalan dengan **0% C++** dan **0% libc**.

## 1. Filosofi Desain

- **Satu kode sumber, dua backend native**: berkas `.vu` dikompilasi langsung menjadi instruksi mesin melalui `arsitek-vu/elf-x86_64.vu` atau `arsitek-vu/elf-arm64.vu`.
- **Self-hosting penuh**: masing-masing backend mampu mengompilasi dirinya sendiri menggunakan berkas masukan `sementara/v5_masukan.vu` dan menghasilkan keluaran `sementara/v5_keluaran.elf`.
- **Tanpa tautan eksternal**: tidak ada ketergantungan pada `ld`, `gcc`, `clang`, maupun `glibc`/`bionic`. Header ELF64 (64 bita) dan program header (56 bita) ditulis langsung dari Vue!.

## 2. Konvensi Memori dan Tipe `teks`

Kedua arsitektur memakai *bump allocator* di ruang memori statis yang dipetakan oleh header ELF64 dan representasi header `teks` sepanjang 16 bita:

| Aspek | Linux `x86_64` (`elf-x86_64.vu`) | Android/Termux `ARM64` (`elf-arm64.vu`) |
| :--- | :--- | :--- |
| Register heap bump pointer | `r12` | `x27` |
| Layout header `teks` (16 bita) | `[ptr: 8 bita][len: 8 bita]` | `[ptr: 8 bita][len: 8 bita]` |
| Instruksi panggilan kernel | `syscall` | `svc #0` |
| Register nomor syscall | `rax` | `x8` |
| Register argumen syscall | `rdi`, `rsi`, `rdx`, `r10`, `r8`, `r9` | `x0`, `x1`, `x2`, `x3`, `x4`, `x5` |
| Register nilai balik | `rax` | `x0` |
| Struktur objek compiler | `KeadaanX64` | `KeadaanELF` |

Pada `ARM64`, fungsi pemancar header `emit_buat_teks_header` menempatkan pointer isi teks di `[x27, #0]`, panjang teks di `[x27, #8]`, mengembalikan alamat header di `x0`, lalu memajukan `x27` sebesar 16 bita.

## 3. Tabel Syscall Jaringan Native (`jaringan::`)

| Operasi | Fungsi Vue! | Nomor `x86_64` | Nomor `ARM64` (`aarch64`) |
| :--- | :--- | :---: | :---: |
| Buat soket TCP | `socket(AF_INET=2, SOCK_STREAM=1, 0)` | `41` | `198` |
| Opsi soket | `setsockopt(fd, SOL_SOCKET=1, SO_REUSEADDR=2, &one, 4)` | `54` | `208` |
| Ikat alamat/port | `bind(fd, &sockaddr_in, 16)` | `49` | `200` |
| Mode dengar | `listen(fd, 16)` | `50` | `201` |
| Terima koneksi | `accept(server_fd, NULL, NULL)` | `43` | `202` |
| Baca data | `read(fd, buf, 4096)` | `0` | `63` |
| Kirim data | `write(fd, ptr, len)` | `1` | `64` |
| Tutup deskriptor | `close(fd)` | `3` | `57` |

## 4. Alokasi Buffer pada `jaringan::baca(fd)`

Pada kedua backend, `jaringan::baca(fd)` membaca hingga `4096` bita langsung ke buffer tepat setelah header 16 bita di heap Vue!:

1. Alamat buffer adalah `heap + 16`.
2. Jika kernel mengembalikan `n <= 0`, header ditulis dengan panjang `0` dan pointer dikembalikan sebagai string kosong.
3. Jika `n > 0`, header ditulis dengan `[heap + 0] = heap + 16` dan `[heap + 8] = n`, kemudian pointer heap dimajukan dan disejajarkan (*aligned*) — pada `ARM64` disejajarkan ke kelipatan 16 bita dengan `(heap + 16 + n + 15) & ~15`.

## 5. Penandaan Variabel `teks` (`tandai_teks`)

Di `arsitek-vu/elf-arm64.vu`, beberapa operasi `teks` memerlukan informasi bahwa sebuah variabel menyimpan header `teks` alih-alih bilangan bulat `angka`. Karena itu, `arsitek-vu/elf-arm64.vu` memuat blok `rk == "jaringan"` pada parser statement `:=` agar `req := jaringan::baca(klien)` otomatis memanggil `tandai_teks`.

## 6. Format Keluaran Diagnostik Compiler

Ketika kompilasi gagal pada `elf-arm64.vu`, compiler mencetak:

```text
ELF_ARM64_GALAT
<k.galat>     # jumlah eror kompilasi yang tercatat
<k.nfns>      # jumlah fungsi bernama yang sudah didaftarkan
<k.indeks>    # posisi byte parser saat berhenti
<n>           # panjang total berkas sumber (bita)
<k.dalam>     # kedalaman blok bersarang tersisa
```

Jika seluruh proses berhasil tanpa eror:

- `x86_64` mencetak `ELF_X86_64:ok`.
- `ARM64` mencetak `ELF_ARM64_M19:ok`.
