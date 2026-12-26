# Kontributor

Repositori **Vue-Lang** (label **EKSPERIMEN**) dibangun dan didukung oleh para kontributor berikut:

| Nama | Email | Peran dan Kontribusi |
| :--- | :--- | :--- |
| **Rasya Ardiansyah** | `rasyaoi933@gmail.com` | Pencipta bahasa Vue!, arsitek compiler statis ELF64 (`x86_64` dan `ARM64`), alat bangun Berries (`br`), perangkat keamanan Perify, pipeline APK native, dan subsistem jaringan TCP `jaringan::`. |
| **Reviana** | *(tanpa email)* | Kontributor proyek Vue-Lang. |
| **Bunda Rasya** | *(tanpa email)* | Kontributor dan dukungan penuh pengembangan ekosistem Vue-Lang. |
| **VieCygni** | *(tanpa email)* | Kontributor proyek Vue-Lang. |

## Cara Berkontribusi

1. Fork repositori ini dan buat cabang baru untuk perbaikan atau fitur yang dikerjakan.
2. Pastikan seluruh perubahan mematuhi aturan kompatibilitas dual-arsitektur (`x86_64` dan `ARM64`) di [dokumentasi/spesifikasi-bahasa.md](dokumentasi/spesifikasi-bahasa.md).
3. Gunakan Bahasa Indonesia yang jelas dan istilah `eror` secara konsisten pada pesan, komentar, dan dokumentasi.
4. Jalankan `./bin/br uji` dan pastikan seluruh pengujian lulus (`ringkas:14:0`) sebelum mengirim Pull Request.
5. Jelaskan dengan jujur bagian mana yang sudah diuji langsung pada `x86_64` dan/atau `ARM64` Termux.
