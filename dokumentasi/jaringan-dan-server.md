# Jaringan dan Server HTTP/1.1 Native

Subsistem **`jaringan::`** menyediakan primitif soket TCP Linux langsung dari kernel tanpa C++, tanpa libc, dan tanpa dependensi eksternal.

## 1. Antarmuka Syscall `jaringan::`

| Fungsi | Parameter | Nilai Balik | Keterangan |
| :--- | :--- | :--- | :--- |
| `jaringan::server_buka(port)` | `port: angka` | `angka` (`fd >= 0` atau `-1`) | Membuka soket TCP `AF_INET`, menyetel `SO_REUSEADDR`, melakukan `bind` ke `0.0.0.0:<port>`, lalu `listen(fd, 16)`. |
| `jaringan::terima(srv)` | `srv: angka` | `angka` (`fd >= 0` atau `< 0`) | Menerima satu koneksi klien masuk (`accept`). |
| `jaringan::baca(fd)` | `fd: angka` | `teks` | Membaca hingga `4096` bita dari koneksi ke heap Vue! dan mengembalikan header `teks`. |
| `jaringan::kirim(fd, data)` | `fd: angka`, `data: teks` | `angka` | Menulis seluruh isi `data` ke soket klien (`write`). |
| `jaringan::tutup(fd)` | `fd: angka` | `angka` | Menutup deskriptor soket (`close`). |

## 2. Pustaka Pendukung

### `stdlib/jaringan/rute.vu`

- `rute_cocok(gadai baca metode, gadai baca path, gadai baca t_metode, gadai baca t_path) hasil angka` — mengembalikan `1` jika metode dan path cocok persis, selain itu `0`.
- `rute_adalah_get(gadai baca metode) hasil angka` — mengembalikan `1` untuk metode `"GET"`.
- `rute_adalah_post(gadai baca metode) hasil angka` — mengembalikan `1` untuk metode `"POST"`.

### `stdlib/jaringan/server.vu`

- `server_tulis_http(fd, kode, gadai baca tipe, gadai baca isi) hasil angka`
- `server_tulis_json(fd, kode, gadai baca isi_json) hasil angka`
- `server_tulis_html(fd, kode, gadai baca isi_html) hasil angka`

### `stdlib/web/http.vu`

Menyediakan pembentuk dan pengurai HTTP/1.1 murni: `http_angka_teks`, `http_crlf`, `http_status_teks`, `http_bersih_header` (anti-CRLF), `http_respons`, `http_respons_json`, `http_respons_html`, `http_ambil_metode`, `http_ambil_path`, dan `http_cocok_rute`.

## 3. Hasil Uji Langsung Server HTTP/1.1 (`contoh/server_halo/server_utama.vu`)

Pengujian langsung pada **`x86_64` Linux** (melayani 4 permintaan pada port `18080`, kode keluar `0`):

| Permintaan | Status HTTP | Content-Type | Isi Respons |
| :--- | :---: | :--- | :--- |
| `GET /sehat` | `200 OK` | `application/json; charset=utf-8` | `{"status":"hidup","mesin":"Vue-Lang native 0% C++"}` |
| `GET /info` | `200 OK` | `application/json; charset=utf-8` | `{"nama":"Server Halo Vue!","versi":"1.0.0","bahasa":"id"}` |
| `GET /` | `200 OK` | `text/html; charset=utf-8` | `<!doctype html><html><body><h1>Server Vue-Lang Native</h1><p>0% C++ - 100% pure Vue!</p></body></html>` |
| `GET /tidak_ada` | `404 Not Found` | `application/json; charset=utf-8` | `{"eror":"rute tidak ditemukan"}` |

Catatan: pada `v1.7.2`–`v1.7.3`, contoh server sudah bebas escape `\"` dan menggunakan karakter ASCII murni agar siap diuji langsung setelah *self-host* `ARM64` di Termux.

## 4. Rencana Pengembangan Berikutnya

- Klien TCP native `jaringan::sambung(ip, port)` pada `stdlib/jaringan/klien.vu`.
- Pemantauan multi-koneksi non-blocking berbasis syscall `poll`.
- Pembacaan body permintaan `POST` berdasarkan `Content-Length`.
