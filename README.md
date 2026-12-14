# Mobile_TugasPert11: REST API dan JSON pada Flutter

Proyek tugas Pertemuan 11 mata kuliah **Pemrograman Mobile** yang membangun aplikasi pembaca daftar postingan berbasis REST API dan JSON di Flutter secara bertahap dari Tahap 0 hingga Tahap 8. Aplikasi terhubung ke layanan API publik [JSONPlaceholder](https://jsonplaceholder.typicode.com), memvalidasi tipe data melalui kelas model `Post`, menangani status jaringan secara lengkap (*loading*, *error*, *empty*, *success*), menyediakan pencarian serta filter lokal, dan dilengkapi simulasi HTTP 404 beserta unit dan widget test otomatis.

---

## 1. Identitas & Lingkungan Pengembangan

| Keterangan | Detail |
|---|---|
| Nama Mahasiswa | Tegar Rifa'i |
| NIM | 240111014 |
| Program Studi | Informatika, Universitas Harapan Bangsa |
| Mata Kuliah | Pemrograman Mobile (Pertemuan 11: REST API dan JSON pada Flutter) |
| Dosen Pengampu | Pak Ipung |
| Flutter SDK | 3.47.5 (channel stable) |
| Dart SDK | 3.13.4 |
| Dependensi Utama | `http: ^1.7.0` |
| Platform Pengujian | Chrome Web Mobile View (`390x844`, DPR 2x) dan `flutter test` |

---

## 2. Arsitektur & Alur Data

Aplikasi memisahkan lapisan tampilan, akses jaringan, dan model data agar mudah diuji menggunakan `MockClient` tanpa bergantung pada koneksi internet saat pengujian otomatis:

```text
+-------------------------------------------------------+
|  UI Layer (PostPage & Reusable Widgets)               |
|  - PostFilterBar: pencarian teks & filter User ID     |
|  - DataStateView: loading, error + retry, empty state |
|  - PostDetailDialog: modal detail isi postingan       |
+--------------------------+----------------------------+
                           | memanggil fetchPosts() / fetchSinglePost()
                           v
+-------------------------------------------------------+
|  Service Layer (PostApi + http.Client)                |
|  - Timeout 10 detik per permintaan                    |
|  - Validasi statusCode == 200 & format JSON           |
+--------------------------+----------------------------+
                           | HTTPS GET + JSON Array/Object
                           v
+-------------------------------------------------------+
|  JSONPlaceholder REST API                             |
|  - /posts/1       (Tahap 3: satu objek Post)          |
|  - /posts         (Tahap 4-8: 100 objek Post)         |
|  - /posts-invalid (Tahap 7: simulasi HTTP 404)        |
+-------------------------------------------------------+
```

### Pendekatan Antarmuka

Antarmuka memakai pendekatan *Surface-First* berbasis Material 3 dengan tiga warna utama: latar kanvas abu-abu sejuk (`#F4F6F9`), permukaan kartu dan input putih (`#FFFFFF`) tanpa border bawaan, serta warna aksen biru indigo (`#1E40AF`) untuk bilah aplikasi dan tombol aksi utama. Border tipis hanya muncul pada kolom pencarian saat fokus aktif.

---

## 3. Struktur Direktori Proyek

```text
Mobile_TugasPert11/
├── .gitignore
├── README.md
├── pubspec.yaml
├── docs/
│   └── images/                          # 14 screenshot Flutter tiap tahap & state
├── lib/
│   ├── main.dart                        # Entry point (PostApp) dan halaman utama (PostPage)
│   ├── models/
│   │   └── post.dart                    # Model data Post dan factory Post.fromJson()
│   ├── services/
│   │   └── post_api.dart                # Layanan HTTP GET dengan timeout & validasi JSON
│   └── widgets/
│       ├── data_state_view.dart         # Komponen LoadingStateView, ErrorStateView, EmptyStateView
│       ├── post_detail_dialog.dart      # Dialog modal detail post (showPostDetailDialog)
│       └── post_filter_bar.dart         # Kolom pencarian, dropdown User ID, dan penghitung data
└── test/
    └── widget_test.dart                 # 2 unit test dan 6 widget test dengan MockClient
```

---

## 4. Spesifikasi Endpoint & Format Data

Base URL: `https://jsonplaceholder.typicode.com`

| Method | Endpoint | Penggunaan | Status Sukses | Penanganan Galat |
|---|---|---|---|---|
| `GET` | `/posts/1` | Tahap 3 (ambil satu postingan via FAB) | `200 OK` (JSON Object) | `Exception('HTTP <kode>')`, `FormatException` |
| `GET` | `/posts` | Tahap 4 s/d 8 (muat 100 postingan di `initState`) | `200 OK` (JSON Array) | Timeout 10 detik, `Exception('Status HTTP <kode>')` |
| `GET` | `/posts-invalid` | Tahap 7 (simulasi galat lewat tombol AppBar) | Memicu `404 Not Found` | Menampilkan `ErrorStateView` dan tombol `Coba Lagi` |

Contoh objek JSON yang dipetakan ke kelas `Post`:

```json
{
  "userId": 1,
  "id": 1,
  "title": "sunt aut facere repellat provident occaecati excepturi optio reprehenderit",
  "body": "quia et suscipit\nsuscipit recusandae consequuntur expedita et cum..."
}
```

Atribut `id` dan `userId` dikonversi dengan `(json['id'] as num).toInt()` agar tetap aman ketika angka JSON terbaca sebagai `int` maupun `double`.

---

## 5. Ringkasan Implementasi Bertahap (Tahap 0 s/d Tahap 8)

Setiap tahap dikerjakan dan di-commit secara berurutan pada repositori ini:

| Tahap | Fokus Pembelajaran | Perubahan Utama |
|---|---|---|
| Tahap 0 | Kerangka Aplikasi | Menyiapkan `PostApp`, `MaterialApp`, `Scaffold`, `AppBar`, dan teks awal `Belum ada data dari server`. |
| Tahap 1 | Parse JSON Lokal | Mengimpor `dart:convert`, mengurai string JSON statis memakai `jsonDecode()` menjadi `Map<String, dynamic>`, lalu menampilkannya pada `ListTile`. |
| Tahap 2 | Model Data Post | Memisahkan `Post` ke `lib/models/post.dart` dengan properti `final` dan konstruktor `factory Post.fromJson()` agar akses atribut aman tipe data. |
| Tahap 3 | HTTP GET Satu Data | Membuat `PostApi` di `lib/services/post_api.dart`, mengubah `PostPage` menjadi `StatefulWidget`, menambah timeout 10 detik, pengecekan `statusCode`, serta proteksi `if (!mounted) return;` sebelum `setState()`. |
| Tahap 4 | HTTP GET Daftar Data | Menambah `fetchPosts()`, memanggil pengambilan data otomatis di `initState()`, memetakan array JSON ke `List<Post>`, dan merendernya memakai `ListView.separated`. |
| Tahap 5 | Loading, Error, dan Retry | Memisahkan `LoadingStateView`, `ErrorStateView`, dan `EmptyStateView` ke `lib/widgets/data_state_view.dart` untuk menangani proses muat dan pemulihan galat. |
| Tahap 6 | Cari, Filter, dan Detail | Menambah `PostFilterBar` (`TextEditingController`, `DropdownButton<int?>` User ID 1 sampai 10, penghitung jumlah data), getter `hasilFilter` di memori, dialog `PostDetailDialog`, tombol muat ulang, dan `EmptyStateView` dengan aksi reset filter. |
| Tahap 7 | Simulasi Error HTTP 404 | Menambah tombol simulasi di `AppBar` untuk menguji permintaan ke `/posts-invalid` (memicu HTTP 404), memverifikasi `ErrorStateView`, dan mengembalikan endpoint normal `/posts`. |
| Tahap 8 | Pengujian & Verifikasi | Menyusun 8 pengujian otomatis (2 unit test dan 6 widget test) menggunakan `MockClient` dari `package:http/testing.dart` untuk memverifikasi seluruh skenario fungsional. |

---

## 6. Screenshot Aplikasi Flutter (`390x844`)

### A. Tahap 0 sampai Tahap 2 (Kerangka, JSON Lokal, Model Data)

| Tahap 0: Kerangka Awal | Tahap 1: Parse JSON Lokal | Tahap 2: Model Data Post |
| :---: | :---: | :---: |
| ![Tahap 0 Kerangka](docs/images/01_tahap0_kerangka.png) | ![Tahap 1 JSON Lokal](docs/images/02_tahap1_json_lokal.png) | ![Tahap 2 Model Post](docs/images/03_tahap2_model_post.png) |

### B. Tahap 3 sampai Tahap 5 (HTTP GET & Manajemen State)

| Tahap 3: Sebelum GET | Tahap 3: Hasil GET `/posts/1` | Tahap 4: GET Daftar `/posts` |
| :---: | :---: | :---: |
| ![Tahap 3 Awal](docs/images/04_tahap3_awal.png) | ![Tahap 3 GET Satu](docs/images/05_tahap3_get_satu.png) | ![Tahap 4 GET Daftar](docs/images/06_tahap4_get_daftar.png) |

| Tahap 5: Indikator Loading | Tahap 5: Data Berhasil Dimuat |
| :---: | :---: |
| ![Tahap 5 Loading](docs/images/07_tahap5_loading.png) | ![Tahap 5 Sukses](docs/images/08_tahap5_sukses.png) |

### C. Tahap 6 (Pencarian, Filter User ID, Dialog Detail, dan Empty State)

| Tampilan Daftar & Filter Bar | Pencarian + Filter User ID 2 | Dialog Detail Post |
| :---: | :---: | :---: |
| ![Tahap 6 Utama](docs/images/09_tahap6_daftar_utama.png) | ![Tahap 6 Cari Filter](docs/images/10_tahap6_cari_filter.png) | ![Tahap 6 Detail Dialog](docs/images/11_tahap6_detail_dialog.png) |

| Empty State & Reset Filter |
| :---: |
| ![Tahap 6 Empty State](docs/images/12_tahap6_empty_state.png) |

### D. Tahap 7 & Tahap 8 (Simulasi HTTP 404 & Aplikasi Final Pulih)

| Tahap 7: Simulasi Error HTTP 404 | Tahap 8: Aplikasi Final Pulih (`/posts`) |
| :---: | :---: |
| ![Tahap 7 Error 404](docs/images/13_tahap7_simulasi_error_404.png) | ![Tahap 8 Final Pulih](docs/images/14_tahap8_final_pulih.png) |

---

## 7. Menjalankan dan Menguji Proyek

### Prasyarat

- Flutter SDK (diverifikasi dengan versi `3.47.5`) dan Dart SDK (`3.13.4`).
- Koneksi internet aktif untuk mengambil data langsung dari `jsonplaceholder.typicode.com`.

### Langkah Menjalankan Aplikasi

```bash
git clone https://github.com/tgrf-v/Mobile_TugasPert11.git
cd Mobile_TugasPert11
flutter pub get
flutter run -d chrome
```

### Analisis Statis dan Pengujian Otomatis

```bash
flutter analyze
flutter test
```

Hasil verifikasi terakhir pada tahap final:
- `flutter analyze`: `No issues found!`
- `flutter test`: `8/8` pengujian lolos (`2` unit test model & layanan API, `6` widget test mencakup indikator loading, daftar awal, pencarian teks + filter User ID, modal detail, empty state + reset filter, serta simulasi HTTP 404 + coba lagi + pemulihan endpoint).
