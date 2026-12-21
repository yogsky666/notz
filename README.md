# Notz

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13.4-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase&logoColor=white)
![License](https://img.shields.io/badge/License-Private-red)
![Version](https://img.shields.io/badge/Version-1.0.0-blue)

**Satu tempat untuk tugas harian.** Aplikasi catatan tugas harian dengan pengingat lokal, filter tanggal, dan export CSV.

</div>

---

## 📱 Tentang Notz

Notz adalah aplikasi manajemen tugas pribadi yang dirancang untuk pengguna yang sibuk, terutama pekerja lapangan yang membutuhkan pengingat tugas tanpa harus terus-menerus membuka aplikasi. Aplikasi ini dibangun dengan prinsip **antislop** — setiap keputusan desain dan teknis memiliki alasan yang jelas, tanpa fitur berlebihan, tanpa klaim kosong, dan tanpa pola desain yang dipinjam dari template AI.

### Filosofi Desain

- **Jujur pada state**: Setiap layar menampilkan keadaan sebenarnya (loading, kosong, error) dengan pesan yang menjelaskan penyebab dan aksi selanjutnya.
- **Aksesibilitas pertama**: Kontras teks minimal 4.5:1, kontras elemen interaktif minimal 3:1, target sentuh minimal 44px.
- **Palet terbatas**: Dua warna inti (tinta dan off-white) dengan satu aksen hijau pada momen kunci. Kategori memakai palet data terverifikasi.
- **Tanpa emoji dekoratif**: Ikon berasal dari Material Icons dengan makna fungsional.

---

## ✨ Fitur Utama

### Autentikasi & Akun

- Registrasi dan login dengan email & password via Supabase Auth
- Konfirmasi email otomatis
- Lupa password dengan tautan reset via email
- Jalur penghapusan akun sesuai kebijakan Google Play

### Manajemen Tugas

- **Today**: Daftar tugas hari ini dengan progress ring
- **Upcoming**: Tugas 7 hari ke depan, dikelompokkan per tanggal
- **Lists**: Kategori tugas dengan warna dan ikon kustom
- **Done**: Riwayat tugas selesai dan terlewat dengan paginasi

### Filter & Pencarian

- Filter rentang tanggal (dari/sampai)
- Filter status (Semua / Selesai / Tidak Selesai)
- Ikon filter berubah bentuk saat aktif

### Pengingat Lokal

- Notifikasi tepat waktu untuk tugas berjadwal
- Pengingat pukul 08:00 untuk tugas sepanjang hari
- Sinkronisasi otomatis saat aplikasi dibuka
- Izin alarm presisi untuk Android 12+

### Export & Report

- Export CSV dengan BOM UTF-8 (kompatibel Excel)
- Escape koma, tanda kutip, dan baris baru
- Share sheet Android untuk memilih tujuan (Drive, Files, Email)
- Unduhan browser untuk platform web

### Profil Pengguna

- Edit nama, nomor telepon, pekerjaan, tentang
- Upload foto avatar ke Supabase Storage
- Tombol hapus akun dengan instruksi email

---

## 🛠️ Stack Teknologi

| Kategori          | Teknologi                          | Versi                 |
| ----------------- | ---------------------------------- | --------------------- |
| Framework         | Flutter                            | 3.47.5                |
| Bahasa            | Dart                               | 3.13.4                |
| Backend           | Supabase (Auth, Database, Storage) | 2.18.5                |
| State Management  | Riverpod                           | 3.5.0                 |
| Notifikasi        | flutter_local_notifications        | 23.2.0                |
| Berbagi File      | share_plus                         | 13.3.1                |
| Penyimpanan Lokal | path_provider                      | 2.1.7                 |
| Zona Waktu        | timezone + flutter_timezone        | 0.11.2 / 5.1.1        |
| Font              | Roboto (Google Fonts)              | Regular, Medium, Bold |

---

---

## 🚀 Instalasi & Setup

### Prasyarat

- Flutter SDK 3.47.5+
- Dart SDK 3.13.4+
- Akun Supabase (gratis)
- Android Studio / VS Code dengan Flutter extension

### Clone Repository

```bash
git clone https://github.com/yogsky666/notz.git
cd notz
```

#### Instal Dependensi

Jalankan di akar proyek untuk mengunduh semua paket yang diperlukan:
flutter pub get

### Proses Pengembangan

Proyek ini dikembangkan dengan bantuan asisten AI sebagai pelaksana teknis. Seluruh keputusan produk, desain palet, prioritas fitur, dan pengujian manual dilakukan oleh [yogaarbi0402@gmail.com]. Pendekatan ini dipilih untuk mempercepat siklus iterasi sambil menjaga standar kualitas melalui audit antislop di setiap fase.

## 📄 Lisensi

Proyek ini dilisensikan di bawah [MIT License](LICENSE). Anda bebas menggunakan, memodifikasi, dan mendistribusikan kode ini, namun tidak ada garansi yang diberikan.

Kebijakan privasi aplikasi tersedia di [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).

---

<div align="center">

**Dibuat dengan Flutter & Supabase** • **v1.0.0** • **Desember 2026**

</div>
