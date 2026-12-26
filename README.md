<div align="center">
  <img src="aset/logo-vue.png" alt="Logo Vue-Lang" width="320" />
  <br />
  <img src="aset/maskot-berries.png" alt="Maskot Berries" width="84" />
  <br /><br />
  <img src="aset/badge-eksperimen.svg" alt="Status: EKSPERIMEN" />
  <img src="aset/badge-arsitektur.svg" alt="Arsitektur: ARM64 + x86_64" />
  <img src="aset/badge-inti.svg" alt="Inti: 100% Vue! / 0% C++" />
  <img src="aset/badge-uji.svg" alt="Uji: 14/14 Lolos" />
  <img src="aset/badge-bahasa.svg" alt="Bahasa: Indonesia" />
</div>

<br />

**Vue-Lang** (**Vue!**) adalah bahasa pemrograman eksperimental berbahasa Indonesia yang dikompilasi langsung ke **biner statis ELF64** untuk **Linux `x86_64`** dan **Android/Termux `ARM64` (`aarch64`)** tanpa dependensi **C**, **C++**, atau **libc**. Compiler, pustaka standar, alat bangun **Berries (`br`)**, perangkat keamanan **Perify**, hingga modul jaringan TCP dan server HTTP/1.1 dibangun secara mandiri dari kode sumber `.vu`.

> **Label Status: EKSPERIMEN**
>
> Proyek ini berada dalam tahap riset dan pengembangan aktif. Antarmuka pustaka, konvensi compiler internal, dan tata letak biner dapat berubah sewaktu-waktu. Jangan gunakan pada sistem produksi kritis tanpa pengujian dan audit mandiri.

---

## Ringkasan Eksekutif

- **0% C++ dan 0% libc**: seluruh keluaran kompilasi berupa biner statis ELF64 yang berbicara langsung ke kernel Linux melalui instruksi `syscall` (`x86_64`) dan `svc #0` (`ARM64`).
- **Mandiri (*self-hosted*)**: `arsitek-vu/elf-x86_64.vu` mengompilasi dirinya sendiri menjadi `bin/vue-elf64-x86_64`, dan `arsitek-vu/elf-arm64.vu` mengompilasi dirinya sendiri menjadi `bin/vue-elf64-arm64`.
- **Dua arsitektur utama**: didukung penuh pada Linux `x86_64` dan perangkat Android `ARM64` (`aarch64`) melalui Termux.
- **Berbahasa Indonesia penuh**: kata kunci bahasa, nama direktori, modul pustaka standar, pesan compiler (`eror`), hingga dokumentasi dirancang dalam Bahasa Indonesia.
- **Jaringan dan server native**: primitif TCP di namespace `jaringan::` dan pustaka `stdlib/jaringan/` serta `stdlib/web/http.vu` memungkinkan pembangunan server HTTP/1.1 murni dari Vue!.

<p align="center">
  <img src="aset/diagram-arsitektur.svg" alt="Diagram Arsitektur Kompilasi Vue-Lang" width="100%" />
</p>

---

## Daftar Isi

1. [Status Verifikasi Lintas Arsitektur](#status-verifikasi-lintas-arsitektur)
2. [Struktur Repositori](#struktur-repositori)
3. [Memulai Cepat (Linux x86_64)](#memulai-cepat-linux-x86_64)
4. [Memulai Cepat (Android Termux ARM64)](#memulai-cepat-android-termux-arm64)
5. [Contoh Kode: Server HTTP/1.1 Native](#contoh-kode-server-http11-native)
6. [Ekosistem Berries dan Perify](#ekosistem-berries-dan-perify)
7. [Dokumentasi Teknis Lengkap](#dokumentasi-teknis-lengkap)
8. [Aturan Kompatibilitas Dual-Arsitektur](#aturan-kompatibilitas-dual-arsitektur)
9. [Kontributor](#kontributor)
10. [Lisensi](#lisensi)

---

## Status Verifikasi Lintas Arsitektur

Seluruh klaim di bawah memisahkan dengan jujur antara fitur yang sudah teruji langsung pada mesin uji (`x86_64` VM), yang sudah lulus *self-host* pada perangkat Android `aarch64` (Poco X3 Pro Termux), dan yang masih menunggu verifikasi lanjutan di perangkat.

| Komponen | Linux `x86_64` | Android Termux `ARM64` (`aarch64`) | Keterangan |
| :--- | :--- | :--- | :--- |
| Compiler *self-hosted* (`vue-elf64-*`) | Teruji (`ELF_X86_64:ok`) | Teruji (`ELF_ARM64_M19:ok`) | Menghasilkan ELF64 statis tanpa libc |
| Rangkaian uji `bin/br uji` | Teruji (`ringkas:14:0`, 151 ms) | Tersedia via `bin/br-vu-arm64` | 14 berkas uji di `uji/` |
| Modul inti (`teks::`, `berkas::`, `arus::`, `sistem::`) | Teruji | Teruji | Perhatikan aturan kompatibilitas ARM64 |
| Kriptografi Tier 1 (`kripto::`, SHA-256) | Teruji | Teruji | Dipakai pula pada penguncian `berries.kunci` |
| Jaringan `jaringan::` (TCP native) | Teruji langsung | Paritas kode mesin & `rk == "jaringan"` siap uji | Menunggu konfirmasi jalan server di Termux |
| Server HTTP/1.1 (`contoh/server_halo/server_utama.vu`) | Teruji (`200 /sehat`, `200 /info`, `200 /`, `404`) | Siap bangun setelah *self-host* v1.7.3 | Bebas escape `\"` untuk keamanan parser ARM64 |
| Alat bangun `bin/br` (`berries-vu/`) | Teruji (`1.4.2`) | Teruji | Launcher otomatis memilih biner sesuai `uname -m` |
| Alat keamanan `bin/perify-*` | Tersedia (`30 KB`) | Tersedia (`47 KB`) | Pemeriksaan dan audit keamanan proyek |

---

## Struktur Repositori

Repositori ini sudah dibersihkan agar hanya memuat kode sumber bahasa, pustaka standar, rangkaian uji, biner *toolchain* dua arsitektur, dan contoh inti bahasa.

```text
Vue-Lang/
├── arsitek-vu/                  # Inti compiler ELF64, lexer, parser, UI-kit, APK packager, Perify
│   ├── elf-x86_64.vu            # Backend & runtime syscall Linux x86_64 (self-hosted)
│   ├── elf-arm64.vu             # Backend & runtime syscall Linux ARM64 (self-hosted)
│   ├── lexer.vu                 # Leksikal bahasa Vue!
│   ├── parser.vu                # Pengurai sintaks bahasa Vue!
│   ├── ir-llvm.vu               # Eksperimen representasi perantara
│   ├── transpiler.vu            # Transpiler eksperimental
│   ├── perify.vu                # Inti alat keamanan Perify
│   ├── perify-sec.vu            # Aturan pemeriksaan keamanan Perify
│   ├── vue-apk-*.vu             # Rakit & tanda tangan APK Android native
│   ├── vue-axml*.vu             # Pembentuk AndroidManifest biner (AXML)
│   ├── vue-sha256.vu            # Implementasi SHA-256 murni Vue!
│   ├── vue-so*.vu               # Pembentuk pustaka dinamis (.so) eksperimental
│   ├── ui-kit/                  # Komponen antarmuka inti Vue!
│   ├── native/                  # Definisi target platform (android, linux, grafis, dll.)
│   └── seed/                    # Ringkasan checksum seed compiler (SHA256SUMS)
├── arsitek/                     # Komponen skema rentang tambahan
├── aset/                        # Logo resmi, maskot Berries, badge & diagram SVG (0 emoji)
├── berries-vu/                  # Kode sumber alat bangun Berries (br) dan mode terisolasi
├── bin/                         # Biner toolchain siap pakai untuk x86_64 dan ARM64
│   ├── br                       # Skrip peluncur lintas arsitektur
│   ├── br-vu-x86_64             # Berries CLI (Linux x86_64)
│   ├── br-vu-arm64              # Berries CLI (Android/Termux ARM64)
│   ├── br-ai-x86_64             # Mode terisolasi Berries (Linux x86_64)
│   ├── br-ai-arm64              # Mode terisolasi Berries (Android/Termux ARM64)
│   ├── perify-x86_64            # Perify (Linux x86_64)
│   ├── perify-arm64             # Perify (Android/Termux ARM64)
│   ├── vue-elf64-x86_64         # Compiler ELF64 native (Linux x86_64)
│   └── vue-elf64-arm64          # Compiler ELF64 native (Android/Termux ARM64)
├── blueprint/                   # Cetak biru struktur proyek (mua.b)
├── contoh/                      # Contoh program bahasa Vue!
│   ├── dasar/                   # Sintaks inti, fungsi, percabangan, gadai baca/ubah
│   ├── server_halo/             # Server HTTP/1.1 native (0% C++)
│   ├── berry_demo/              # Contoh efek antarmuka Berry
│   ├── berry_vue_demo/          # Contoh komponen Berry-Vue
│   ├── Dashboard/               # Contoh struktur proyek aplikasi lengkap
│   ├── mantap/                  # Contoh proyek bangun native & APK
│   └── proyek/                  # Contoh kerangka proyek awal
├── dokumentasi/                 # Dokumentasi teknis mendalam (arsitektur, spesifikasi, jaringan)
├── stdlib/                      # Pustaka standar murni Vue!
│   ├── jaringan/                # Helper rute & respons server TCP/HTTP (rute.vu, server.vu)
│   ├── web/                     # Parser & pembentuk HTTP/1.1 anti-CRLF (http.vu)
│   ├── data/                    # Pembentuk JSON murni (json_buat.vu)
│   ├── kripto_tier1.vu          # Utilitas kriptografi murni Vue!
│   ├── apk/                     # Metadata paket APK (meta.vu)
│   ├── ai/                      # Primitif tensor/tokenisasi eksperimental
│   ├── berry/                   # Token warna, pegas animasi, dan perender
│   └── berry_vue/               # Integrasi font dan komponen Berry-Vue
├── uji/                         # 14 rangkaian pengujian otomatis ekosistem Vue-Lang
├── .github/                     # Template laporan eror, usulan fitur, dan pull request
├── bangun_arm64_termux.sh       # Skrip bantu bangun toolchain di Termux ARM64
├── rakit_apk_mantap.sh          # Skrip bantu perakitan APK contoh
├── uji_sdk_ui.sh                # Skrip bantu pengujian SDK antarmuka
├── vdk_so.sh                    # Skrip bantu eksperimen pustaka dinamis (.so)
├── KEAMANAN.md                  # Kebijakan pelaporan celah keamanan
├── KONTRIBUTOR.md               # Daftar kontributor dan peran
├── RIWAYAT_PERUBAHAN.md         # Catatan evolusi proyek
└── LICENSE                      # Lisensi repositori
```

---

## Memulai Cepat (Linux x86_64)

### 1. Menjalankan Pengujian Ekosistem

```sh
chmod +x bin/*
./bin/br diagnosa
./bin/br uji
```

Keluaran yang diharapkan pada kondisi sehat:

```text
ringkas:14:0
[mantap] semua pengujian di uji/ lolos
```

### 2. Mengompilasi dan Menjalankan Server HTTP/1.1 Native

```sh
mkdir -p sementara
cp contoh/server_halo/server_utama.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-x86_64
chmod +x sementara/v5_keluaran.elf

./sementara/v5_keluaran.elf &
sleep 0.5
curl -s http://127.0.0.1:18080/sehat; echo
curl -s http://127.0.0.1:18080/info; echo
curl -s http://127.0.0.1:18080/; echo
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:18080/tidak_ada
wait
```

### 3. Melakukan *Self-Host* Compiler `x86_64`

```sh
mkdir -p sementara
cp arsitek-vu/elf-x86_64.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-x86_64
cp sementara/v5_keluaran.elf bin/vue-elf64-x86_64
chmod +x bin/vue-elf64-x86_64
rm -rf sementara
```

---

## Memulai Cepat (Android Termux ARM64)

```sh
chmod +x bin/*
mkdir -p sementara

# 1. Self-host compiler ARM64 agar memuat blok jaringan:: terbaru
cp arsitek-vu/elf-arm64.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf bin/vue-elf64-arm64
chmod +x bin/vue-elf64-arm64

# 2. Bangun server HTTP/1.1 native ARM64
cp contoh/server_halo/server_utama.vu sementara/v5_masukan.vu
rm -f sementara/v5_keluaran.elf
./bin/vue-elf64-arm64
cp sementara/v5_keluaran.elf contoh/server_halo/server_arm64
chmod +x contoh/server_halo/server_arm64
rm -rf sementara

# 3. Jalankan dan uji 4 rute HTTP/1.1
./contoh/server_halo/server_arm64 &
sleep 1
curl -s http://127.0.0.1:18080/sehat; echo
curl -s http://127.0.0.1:18080/info; echo
curl -s http://127.0.0.1:18080/; echo
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:18080/tidak_ada
wait
```

Panduan lengkap Termux dan pemecahan masalah tersedia di [dokumentasi/pengembangan-termux.md](dokumentasi/pengembangan-termux.md).

---

## Contoh Kode: Server HTTP/1.1 Native

<p align="center">
  <img src="aset/diagram-jaringan.svg" alt="Diagram Syscall Jaringan Native Vue-Lang" width="100%" />
</p>

Potongan alur inti dari `contoh/server_halo/server_utama.vu` tanpa libc maupun library eksternal:

```vue
masukan <arus>
masukan <teks>
masukan <jaringan>

fu() hasil angka {
    port := 18080
    srv := jaringan::server_buka(port)
    kalau (srv < 0) {
        arus::baris("eror: gagal membuka port server 18080")
        balik 1
    }
    arus::baris("SERVER_VUE_HIDUP:18080")
    layani := 0
    selama (layani < 4) {
        klien := jaringan::terima(srv)
        kalau (klien >= 0) {
            req := jaringan::baca(klien)
            nreq := teks::panjang(gadai baca req)
            kalau (nreq > 0) {
                met := http_ambil_metode(gadai baca req)
                pth := http_ambil_path(gadai baca req)
                q := teks::dari_byte(34)
                c1 := rute_cocok(gadai baca met, gadai baca pth, "GET", "/sehat")
                kalau (c1 == 1) {
                    j := "{" + q
                    j = j + "status" + q
                    j = j + ":" + q
                    j = j + "hidup" + q
                    j = j + "}"
                    server_tulis_json(klien, 200, gadai baca j)
                }
            }
            jaringan::tutup(klien)
            layani = layani + 1
        }
    }
    jaringan::tutup(srv)
    balik 0
}
```

---

## Ekosistem Berries dan Perify

Alat bangun **`bin/br`** memilih biner sesuai arsitektur perangkat secara otomatis. Perintah inti yang tersedia:

| Perintah | Fungsi |
| :--- | :--- |
| `br bantuan` | Menampilkan ringkasan perintah |
| `br versi` | Menampilkan versi Berries dan tema aktif |
| `br diagnosa` | Memeriksa arsitektur mesin, compiler, dan modul kripto |
| `br mulai <nama>` | Membuat kerangka proyek Vue! baru |
| `br cek` | Memvalidasi `berries.vue` dan menghitung sidik SHA-256 |
| `br kunci` | Mengunci `berries.kunci` v2 berbasis Merkle root |
| `br periksa-kunci` | Memeriksa integritas berkas `berries.kunci` |
| `br sha256 <berkas>` | Menghitung hash SHA-256 berkas secara native |
| `br bangun` | Menyusun proyek menjadi biner native |
| `br bangun --vdk` | Merakit dan menandatangani APK Android melalui VDK |
| `br jalan` | Menyusun (jika berubah) lalu menjalankan biner proyek |
| `br audit` | Menjalankan audit keamanan ketat proyek |
| `br uji` | Menjalankan seluruh rangkaian pengujian di folder `uji/` |
| `br daftar` | Menampilkan isi dan status proyek |
| `br bersih` | Membersihkan direktori `hasil/` dan `sementara/` |

---

## Dokumentasi Teknis Lengkap

| Dokumen | Cakupan |
| :--- | :--- |
| [dokumentasi/arsitektur.md](dokumentasi/arsitektur.md) | Desain backend ELF64 `x86_64` & `ARM64`, layout header `teks`, heap bump pointer, tabel syscall Linux |
| [dokumentasi/spesifikasi-bahasa.md](dokumentasi/spesifikasi-bahasa.md) | Sintaks Vue!, aturan `gadai baca`/`gadai ubah`, modul bawaan, dan batasan lintas arsitektur |
| [dokumentasi/jaringan-dan-server.md](dokumentasi/jaringan-dan-server.md) | Referensi 5 syscall `jaringan::`, pustaka `stdlib/jaringan/` & `stdlib/web/http.vu`, hasil uji HTTP/1.1 |
| [dokumentasi/berries-dan-perify.md](dokumentasi/berries-dan-perify.md) | Panduan lengkap `br`, `berries.vue`, `berries.kunci`, dan perangkat keamanan `perify-*` |
| [dokumentasi/pengembangan-termux.md](dokumentasi/pengembangan-termux.md) | Panduan bangun, *self-host*, pengujian, dan penanganan eror di Termux `ARM64` |
| [KONTRIBUTOR.md](KONTRIBUTOR.md) | Daftar kontributor dan bidang kontribusi |
| [RIWAYAT_PERUBAHAN.md](RIWAYAT_PERUBAHAN.md) | Catatan versi dan perubahan arsitektur |
| [KEAMANAN.md](KEAMANAN.md) | Kebijakan pelaporan celah keamanan dan batasan status eksperimen |

---

## Aturan Kompatibilitas Dual-Arsitektur

Agar satu kode sumber `.vu` berjalan konsisten di `vue-elf64-x86_64` maupun `vue-elf64-arm64`, ikuti aturan berikut:

1. **Escape tanda kutip (`\"`)**: parser string di `elf-arm64.vu` belum mendukung escape `\"`. Gunakan `q := teks::dari_byte(34)` saat merangkai JSON atau teks bertanda kutip.
2. **Argumen `teks`**: selalu lewatkan argumen bertipe `teks` menggunakan `gadai baca`.
3. **Konkatenasi pada `arus::baris`**: susun teks gabungan ke dalam variabel sementara terlebih dahulu sebelum memanggil `arus::baris(gadai baca variabel)`.
4. **Panggilan bersarang dan *forward call***: hindari panggilan fungsi bersarang di dalam argumen atau kondisi pada `elf-arm64.vu`, dan definisikan fungsi sebelum dipanggil.
5. **Kontrol perulangan**: gunakan flag boolean daripada `putus` atau `lanjut` untuk kode yang ditargetkan ke `vue-elf64-x86_64`.
6. **Aritmetika pada `balik`**: simpan hasil perhitungan seperti `(a * b) / c` ke variabel perantara sebelum `balik`.
7. **Komentar `//`**: hindari komentar `//` pada berkas yang dikompilasi oleh `vue-elf64-x86_64`.
8. **Istilah eror**: gunakan kata `eror` secara konsisten pada pesan, dokumentasi, dan kode baru.

---

## Kontributor

| Nama | Kontak | Peran |
| :--- | :--- | :--- |
| **Rasya Ardiansyah** | `rasyaoi933@gmail.com` | Pencipta, arsitek compiler ELF64 (`x86_64` & `ARM64`), Berries, Perify, dan subsistem jaringan native |
| **Reviana** | *(tanpa email)* | Kontributor proyek |
| **Bunda Rasya** | *(tanpa email)* | Kontributor & dukungan proyek |
| **VieCygni** | *(tanpa email)* | Kontributor proyek |

Lihat rincian lengkap di [KONTRIBUTOR.md](KONTRIBUTOR.md).

---

## Lisensi

Seluruh kode sumber dalam repositori ini didistribusikan mengikuti berkas [LICENSE](LICENSE).
