# Berries (`br`) dan Perify

## 1. Berries (`bin/br`)

**Berries** (`berries-vu/sumber/utama.vu`) adalah alat bangun, penguji, dan pengelola proyek resmi untuk **Vue-Lang**. Skrip peluncur `bin/br` mendeteksi arsitektur mesin (`uname -m`) secara otomatis dan menjalankan biner yang sesuai (`bin/br-vu-x86_64` atau `bin/br-vu-arm64`).

### Perintah Inti

| Perintah | Deskripsi |
| :--- | :--- |
| `br bantuan` | Menampilkan daftar perintah cepat |
| `br versi` | Menampilkan versi Berries (`1.4.2`) dan tema warna aktif |
| `br warna [tema]` | Mengatur tema warna terminal (`pink`, `biru`, `ungu`, `hijau`, `kuning`, `mati`) |
| `br diagnosa` | Memeriksa arsitektur, compiler, dan modul kriptografi |
| `br mulai <nama>` | Membuat proyek Vue! baru |
| `br cek` | Memvalidasi `berries.vue` dan menghitung sidik SHA-256 |
| `br kunci` | Mengunci `berries.kunci` v2 berbasis Merkle root |
| `br periksa-kunci` | Memeriksa integritas berkas `berries.kunci` |
| `br sha256 <berkas>` | Menghitung hash SHA-256 sebuah berkas |
| `br bangun` | Menyusun proyek menjadi biner native |
| `br bangun --vdk` | Merakit dan menandatangani APK Android melalui VDK |
| `br vdk <opsi>` | Utilitas Vue Development Kit (`--version`, `--tandatangan`, `--periksa`) |
| `br ai --mode` | Membuka mode terisolasi Berries (`berries-vu/sumber/mode_ai.vu`) |
| `br jalan` | Menyusun jika ada perubahan lalu menjalankan biner |
| `br audit` | Menjalankan audit keamanan ketat proyek |
| `br uji` | Menjalankan 14 berkas uji di folder `uji/` |
| `br daftar` | Menampilkan isi dan status proyek |
| `br bersih` | Membersihkan folder `hasil/` dan `sementara/` |

## 2. Perify (`bin/perify-*`)

**Perify** (`arsitek-vu/perify.vu` dan `arsitek-vu/perify-sec.vu`) menyediakan pemeriksaan statis dan aturan keamanan tambahan dalam ekosistem Vue-Lang. Biner tersedia untuk dua arsitektur:

- `bin/perify-x86_64` (Linux `x86_64`)
- `bin/perify-arm64` (Android/Termux `ARM64`)

## 3. Rangkaian Uji (`uji/`)

Seluruh pengujian otomatis dijalankan melalui `./bin/br uji` dan terverifikasi lulus **`ringkas:14:0`**:

1. `uji/tes_ai_pipeline_v145.vu`
2. `uji/tes_ai_transformer_xor.vu`
3. `uji/tes_ai_v143.vu`
4. `uji/tes_ai_v144.vu`
5. `uji/tes_ekosistem.vu`
6. `uji/tes_kripto_tier1.vu`
7. `uji/tes_modul_ekspresi.vu`
8. `uji/tes_modul_json.vu`
9. `uji/tes_modul_koleksi.vu`
10. `uji/tes_modul_lengkap.vu`
11. `uji/tes_nana_vue.vu`
12. `uji/tes_regresi_v142.vu`
13. `uji/tes_stres_benchmark.vu`
14. `uji/tes_vue_ai_framework.vu`
