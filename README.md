# SINCOS Mobile — Monitoring Magang PLTU Adipala

Aplikasi mobile (Flutter) **SINCOS – Smart Internship Ecosystem** untuk memantau kegiatan Magang / PKL mahasiswa di **PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala**. Aplikasi ini terhubung ke backend web Laravel **SINCOS-0311** melalui REST API (Laravel Sanctum), sehingga web dan mobile memakai **satu database yang sama**.

---

## ✨ Fitur per Role

Semua role memakai header yang sama: **logo PLN · lonceng notifikasi · avatar profil · menu samping (hamburger)**. Tombol keluar ada di menu samping.

| Role | Fitur |
|---|---|
| **Peserta** | Dashboard, Presensi (Kehadiran) dengan GPS geofence + selfie berwatermark, koreksi presensi, Logbook Harian, Ketidakhadiran (izin/sakit/cuti), Aduan Masalah, Arsip Nilai (penilaian akhir, grade & predikat) + unduh **sertifikat magang**, Info Perusahaan (termasuk media sosial), export PDF/Excel, notifikasi. Setelah magang selesai (alumni) fitur pengajuan dikunci — hanya bisa melihat arsip. |
| **Pembimbing Lapangan** | Dashboard, daftar & detail mahasiswa bimbingan, validasi presensi & koreksi, review logbook, persetujuan ketidakhadiran, tanggapan aduan, Penilaian Akhir. Menerima notifikasi saat peserta bimbingan mengirim logbook/koreksi/ketidakhadiran/aduan. |
| **Admin** | Dashboard statistik, Data Mahasiswa (verifikasi, terima/tolak pengajuan), Dokumen Verifikasi (surat balasan + akun portal), Sertifikat, monitoring presensi/logbook/ketidakhadiran/aduan, Penilaian Akhir + **terbitkan sertifikat** (pratinjau PDF), Info & Pengumuman, Chatbot FAQ, notifikasi pengajuan baru. |
| **Super Admin** | Kelola akun, Pembimbing Lapangan, Peserta Magang (buat akun / reset password), profil. |
| **Publik** | Login, **Ajukan Magang Baru** (formulir + unggah CV, proposal, surat permohonan), chatbot "Tanya Kami". |

---

## 🛠️ Kebutuhan

| Komponen | Versi |
|---|---|
| Flutter SDK | 3.41 (stable) atau lebih baru, Dart `^3.11` |
| Android Studio / Android SDK | Emulator Android atau HP Android (USB debugging aktif) |
| Backend | Repo web **SINCOS-0311** berjalan (lihat README repo web) |

---

## 🚀 Menjalankan Aplikasi

### 1. Clone & install dependensi
```bash
git clone <URL_REPO_MOBILE_INI>
cd SINCOS
flutter pub get
```

### 2. Jalankan backend web terlebih dahulu
Di folder repo web:
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

### 3. Jalankan aplikasi
**Android Emulator** — alamat API bawaan `http://10.0.2.2:8000/api` (= localhost laptop):
```bash
flutter run
```

**HP fisik** — laptop & HP di Wi-Fi yang sama, ganti IP dengan IP laptop (`ipconfig`):
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.15:8000/api
```

**Server / hosting**:
```bash
flutter run --dart-define=API_BASE_URL=https://domain-anda.com/api
```

> Alamat API diatur di `lib/config/api_config.dart` (dibaca dari `--dart-define=API_BASE_URL`, bawaan `10.0.2.2`).

### 4. Build APK
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://domain-anda.com/api
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🔑 Akun Uji (dari seeder backend)

| Role | Login | Password |
|---|---|---|
| Super Admin | `superadmin` | `admin123` |
| Admin | `admin` | `admin123` |
| Pembimbing (Rian) | `cihuy` | `pembimbing123` |
| Pembimbing (Siti) | `budisantoso` | `pembimbing123` |
| Peserta | `2311102001` / `2311102002` (NIM) | `mhs123` |

---

## 📁 Struktur Folder `lib/`

```
lib/
├── config/        # api_config.dart — alamat API
├── constants/     # warna & tema (AppColors)
├── models/        # model data dari API (akun, peserta, admin)
├── services/      # pemanggilan API: auth, peserta, pembimbing, admin, pendaftaran, lokasi
├── utils/         # formatter tanggal/skor, pemilih lampiran
├── views/
│   ├── common/    # header bersama semua role (AppHeaderBar, lonceng notifikasi)
│   ├── login/     # login & role router
│   ├── register/  # Ajukan Magang Baru
│   ├── user/      # portal peserta
│   ├── pembimbing/
│   ├── admin/     # admin & super admin
│   └── peserta_magang/  # kelola peserta (super admin)
└── main.dart
```

Kontrak API lengkap (endpoint, parameter, format respons) ada di file **`api.ini`** pada repo web.

---

## ❓ Troubleshooting

1. **"Tidak dapat terhubung ke server" di emulator** — jangan pakai `127.0.0.1` (itu emulator sendiri). Pakai bawaan `10.0.2.2`, atau jalankan `adb reverse tcp:8000 tcp:8000` bila ingin memakai `127.0.0.1`. Pastikan backend dijalankan dengan `--host=0.0.0.0`.
2. **Login gagal "Too Many Attempts" (429)** — terlalu banyak percobaan login dalam satu menit; tunggu ±1 menit.
3. **`INSTALL_FAILED_INSUFFICIENT_STORAGE` di emulator** — hapus aplikasi lama (`adb uninstall com.example.sincos`) atau bersihkan cache (`adb shell pm trim-caches 3G`), lalu install ulang.
4. **Presensi ditolak karena di luar radius** — check-in hanya dalam radius kantor PLTU Adipala (diatur admin). Di emulator, atur lokasi lewat *Extended controls → Location* atau `adb emu geo fix 109.1367 -7.68085`.
5. **File PDF (export / sertifikat) tidak terbuka** — tautan unduhan berlaku 10 menit; ketuk ulang tombol unduh untuk membuat tautan baru.

> Catatan: berkas di `test/` masih berasal dari versi UI mock (data contoh & login hardcode) dan belum disesuaikan dengan integrasi API.
