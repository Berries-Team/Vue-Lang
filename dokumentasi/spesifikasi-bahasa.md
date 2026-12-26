# Spesifikasi Bahasa Vue! dan Aturan Lintas Arsitektur

Dokumen ini merangkum sintaks inti bahasa **Vue!** (`.vu`), mekanisme peminjaman (`gadai`), modul bawaan, serta aturan kompatibilitas agar satu berkas sumber dapat dikompilasi oleh **`vue-elf64-x86_64`** maupun **`vue-elf64-arm64`**.

## 1. Struktur Program

Sebuah berkas Vue! terdiri dari deklarasi modul masukan, fungsi bernama `f`, dan titik masuk utama `fu()`:

```vue
masukan <arus>
masukan <teks>

f sapa(gadai baca nama: teks) hasil teks {
    pesan := "Halo, " + nama
    balik pesan
}

fu() hasil angka {
    hasil_teks := sapa("Vue!")
    arus::baris(gadai baca hasil_teks)
    balik 0
}
```

## 2. Kata Kunci Inti

| Kata Kunci | Makna |
| :--- | :--- |
| `masukan <modul>` | Memasukkan modul standar atau bawaan |
| `f nama(...) hasil tipe` | Mendefinisikan fungsi bernama |
| `fu() hasil angka` | Titik masuk utama program |
| `gadai baca` | Peminjaman baca (*read borrow*), wajib untuk argumen `teks` |
| `gadai ubah` | Peminjaman ubah (*mutable borrow*) |
| `:=` | Deklarasi dan inisialisasi variabel baru |
| `=` | Pengubahan nilai variabel yang sudah ada |
| `kalau (...) { ... } kalau tidak { ... }` | Percabangan kondisional |
| `selama (...) { ... }` | Perulangan berbasis kondisi |
| `dan`, `atau` | Operator logika boolean |
| `benar`, `salah` | Nilai boolean |
| `balik` | Mengembalikan nilai dari fungsi |

## 3. Modul Bawaan Runtime

| Modul | Fungsi Utama |
| :--- | :--- |
| `teks::` | `panjang(gadai baca s)`, `byte_di(gadai baca s, i)`, `dari_byte(b)`, `potong(gadai baca s, awal, akhir)` |
| `arus::` | `baris(pesan)` untuk mencetak baris ke stdout |
| `berkas::` | `baca(path)`, `tulis(path, gadai baca data)` |
| `sistem::` | `arg_jumlah()`, `arg_ambil(i)`, `waktu_ms()`, `buat_dir(p)`, `ada_berkas(p)`, `ukuran_berkas(p)`, `jalankan(cmd)` |
| `kripto::` | `acak_byte(n)`, `banding_aman(...)`, `hex_encode(...)`, `sha256(...)` |
| `jaringan::` | `server_buka(port)`, `terima(srv)`, `baca(fd)`, `kirim(fd, data)`, `tutup(fd)` |

## 4. Aturan Kompatibilitas Dual-Arsitektur (`x86_64` + `ARM64`)

Compiler statis `elf-x86_64.vu` dan `elf-arm64.vu` masih bersifat **EKSPERIMEN**. Patuhi aturan berikut untuk menghindari eror kompilasi silang:

1. **Jangan memakai escape `\"` pada literal string**: parser string `elf-arm64.vu` berhenti pada byte `34` (`"`). Untuk membentuk JSON atau teks bertanda kutip, gunakan:
   ```vue
   q := teks::dari_byte(34)
   json := "{" + q + "status" + q + ":" + q + "hidup" + q + "}"
   ```
2. **Selalu pakai `gadai baca` untuk parameter dan argumen `teks`**.
3. **Ratakan konkatenasi sebelum `arus::baris`**: pada `ARM64`, simpan hasil penggabungan string ke variabel terlebih dahulu, lalu panggil `arus::baris(gadai baca log_req)`.
4. **Hindari panggilan fungsi bersarang** di dalam argumen atau kondisi pada `ARM64`.
5. **Hindari *forward call***: definisikan setiap fungsi `f` sebelum fungsi lain memanggilnya.
6. **Gunakan flag boolean** alih-alih `putus` atau `lanjut` pada `x86_64`.
7. **Gunakan variabel perantara untuk aritmetika majemuk pada `balik`** (misalnya simpan `tmp := (a * b) / c` lalu `balik tmp`).
8. **Gunakan literal path** saat memanggil `berkas::tulis` pada `x86_64`.
9. **Hindari komentar `//`** pada berkas yang ditargetkan ke `vue-elf64-x86_64`.
10. **Pada `ARM64`**, lebih aman memakai `berkas::baca` ditambah pemeriksaan `teks::panjang > 0` daripada `sistem::ada_berkas`.
