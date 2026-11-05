import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincos/views/login/login_page.dart';
import 'package:sincos/views/user/dashboard/user_dashboard_page.dart';
import 'package:sincos/views/user/presensi/user_presensi_page.dart';
import 'package:sincos/views/user/logbook/user_logbook_page.dart';
import 'package:sincos/views/user/cuti_izin/user_cuti_izin_page.dart';
import 'package:sincos/views/user/aduan/user_aduan_page.dart';
import 'package:sincos/views/user/arsip_nilai/user_arsip_nilai_page.dart';
import 'package:sincos/views/user/info_perusahaan/user_info_perusahaan_page.dart';
import 'package:sincos/views/user/profil/user_profil_page.dart';

void main() {
  testWidgets(
    'Login with rian.pratama@pltu.com / mhs123 navigates to UserDashboardPage',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pumpAndSettle();

      final emailFields = find.byType(TextField);
      expect(emailFields, findsNWidgets(2));

      // Input kredensial Rian Pratama
      await tester.enterText(emailFields.at(0), 'rian.pratama@pltu.com');
      await tester.enterText(emailFields.at(1), 'mhs123');
      await tester.pumpAndSettle();

      final loginBtn = find.widgetWithText(
        ElevatedButton,
        'Masuk ke Dashboard',
      );
      await tester.ensureVisible(loginBtn);
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      expect(find.byType(UserDashboardPage), findsOneWidget);
      expect(find.text('Selamat Datang, Rian Pratama!'), findsOneWidget);
    },
  );

  testWidgets(
    'UserDashboardPage renders PLN logo, greeting, cards, and floating chatbot (Image #1 & #2)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserDashboardPage()));
      await tester.pumpAndSettle();

      // Verifikasi Topbar & Header
      expect(find.text('Portal Peserta Magang'), findsOneWidget);
      expect(find.text('Selamat Datang, Rian Pratama!'), findsOneWidget);
      expect(find.text('NIM 2311102001 • Telkom University • Sistem Informasi'), findsOneWidget);
      expect(find.text('Presensi'), findsOneWidget);
      expect(find.text('Status Kegiatan Hari Ini'), findsOneWidget);
      expect(find.text('Belum Check-in'), findsOneWidget);
      expect(find.text('Belum Pulang'), findsOneWidget);
      expect(find.text('Kang Cihuy'), findsOneWidget);
      expect(find.text('Tanya Kami'), findsOneWidget);

      // Scroll sedikit ke bawah untuk melihat card rekap & pengumuman
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Rekap Kehadiran'), findsOneWidget);
      expect(find.text('Pengumuman'), findsOneWidget);

      // Scroll lebih lanjut untuk melihat Logbook, Aduan, dan Aksi Cepat
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Logbook'), findsOneWidget);
      expect(find.text('Aduan Aktif'), findsOneWidget);
      expect(find.text('Aksi Cepat'), findsOneWidget);
    },
  );

  testWidgets(
    'User drawer navigates to all 7 sub-menus',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserDashboardPage()));
      await tester.pumpAndSettle();

      // Buka drawer
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();

      expect(find.text('MENU UTAMA'), findsOneWidget);
      expect(find.text('AKTIVITAS & EVALUASI'), findsOneWidget);
      expect(find.text('INFORMASI & PENGATURAN'), findsOneWidget);

      // 1. Navigasi ke Presensi
      await tester.tap(find.text('Presensi & Koreksi'));
      await tester.pumpAndSettle();
      expect(find.byType(UserPresensiPage), findsOneWidget);

      // 2. Navigasi ke Logbook
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logbook Harian'));
      await tester.pumpAndSettle();
      expect(find.byType(UserLogbookPage), findsOneWidget);

      // 3. Navigasi ke Cuti & Izin
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuti & Izin'));
      await tester.pumpAndSettle();
      expect(find.byType(UserCutiIzinPage), findsOneWidget);

      // 4. Navigasi ke Aduan Masalah
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aduan Masalah'));
      await tester.pumpAndSettle();
      expect(find.byType(UserAduanPage), findsOneWidget);

      // 5. Navigasi ke Arsip Nilai
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arsip Nilai'));
      await tester.pumpAndSettle();
      expect(find.byType(UserArsipNilaiPage), findsOneWidget);

      // 6. Navigasi ke Info Perusahaan
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Info Perusahaan'));
      await tester.pumpAndSettle();
      expect(find.byType(UserInfoPerusahaanPage), findsOneWidget);

      // 7. Navigasi ke Profil Saya
      await tester.tap(find.byTooltip('Menu Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil Saya'));
      await tester.pumpAndSettle();
      expect(find.byType(UserProfilPage), findsOneWidget);
    },
  );

  testWidgets(
    'UserPresensiPage renders metrics, riwayat, and opens Ajukan Koreksi and Detail modals (Images 1, 2, 3, 4)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserPresensiPage()));
      await tester.pumpAndSettle();

      // Verifikasi Topbar & Metrik (Gambar 1)
      expect(find.text('Presensi & Kehadiran'), findsOneWidget);
      expect(find.text('TOTAL HADIR'), findsOneWidget);
      expect(find.text('TERLAMBAT'), findsOneWidget);
      expect(find.text('IZIN / SAKIT'), findsOneWidget);
      expect(find.text('TANPA KETERANGAN'), findsOneWidget);
      expect(find.text('Riwayat Presensi'), findsOneWidget);
      expect(find.text('Senin, 02 Nov 2026'), findsOneWidget);
      expect(find.text('Hadir'), findsOneWidget);

      // Buka modal "Ajukan Koreksi" (Gambar 2)
      await tester.tap(find.text('Ajukan Koreksi'));
      await tester.pumpAndSettle();
      expect(find.text('Ajukan Koreksi Presensi'), findsOneWidget);
      expect(find.text('Tanggal yang Dikoreksi *'), findsOneWidget);
      expect(find.text('Jenis Koreksi *'), findsOneWidget);
      expect(find.text('Jam Masuk Seharusnya *'), findsOneWidget);
      expect(find.text('Jam Pulang Seharusnya *'), findsOneWidget);
      expect(find.text('Alasan Pengajuan Koreksi *'), findsOneWidget);
      expect(find.text('Kirim Pengajuan'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Ajukan Koreksi Presensi'), findsNothing);

      // Scroll ke bawah untuk memastikan tombol "Detail" masuk viewport
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();

      // Buka modal "Detail Presensi" (Gambar 3)
      await tester.tap(find.text('Detail'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Presensi'), findsOneWidget);
      expect(find.text('CHECK-IN MASUK'), findsOneWidget);
      expect(find.text('CHECK-OUT PULANG'), findsOneWidget);
      expect(find.text('Total Waktu Kerja:'), findsOneWidget);
      expect(find.text('8 Jam 20 Menit'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Presensi'), findsNothing);
    },
  );

  testWidgets(
    'UserLogbookPage renders tabs, approved logbook, switches to Draft empty state, and opens Isi Logbook modal (Images 5-11)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserLogbookPage()));
      await tester.pumpAndSettle();

      // Verifikasi Header & Tabs (Gambar 5 - 9)
      expect(find.text('Logbook Kegiatan Harian'), findsOneWidget);
      expect(find.text('Semua Logbook'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('Menunggu Review'), findsOneWidget);
      expect(find.text('Perlu Revisi'), findsOneWidget);
      expect(find.text('Disetujui'), findsOneWidget);

      // Verifikasi kartu logbook disetujui (Gambar 9)
      expect(find.text('Implementasi Modul Pemantauan Jaringan & Telemetry PLTU'), findsOneWidget);
      expect(find.text('AKTIVITAS:'), findsOneWidget);
      expect(find.text('HASIL / OUTPUT:'), findsOneWidget);
      expect(find.text('KENDALA & SOLUSI:'), findsOneWidget);

      // Pindah ke tab Draft -> tampilkan empty state (Gambar 6)
      await tester.tap(find.text('Draft'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Logbook Pada Kategori Ini'), findsOneWidget);

      // Buka modal "Buat Logbook Baru" / "Isi Logbook Harian" (Gambar 10 & 11)
      await tester.tap(find.text('Buat Logbook Baru').first);
      await tester.pumpAndSettle();

      expect(find.text('Isi Logbook Harian'), findsOneWidget);
      expect(find.text('Pilih dari Riwayat Absensi Anda:'), findsOneWidget);
      expect(find.text('Tanggal Kegiatan *'), findsOneWidget);
      expect(find.text('Judul Kegiatan *'), findsOneWidget);
      // Scroll modal sedikit ke bawah untuk melihat Waktu Mulai & Selesai
      await tester.drag(find.byType(ListView).last, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.text('Waktu Mulai *'), findsOneWidget);
      expect(find.text('Waktu Selesai *'), findsOneWidget);

      // Scroll modal lebih lanjut untuk melihat input aktivitas & tombol
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Rincian Aktivitas Kegiatan *'), findsOneWidget);
      expect(find.text('Hasil Pekerjaan / Output'), findsOneWidget);
      expect(find.text('Simpan Draft'), findsOneWidget);
      expect(find.text('Kirim ke Pembimbing'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Isi Logbook Harian'), findsNothing);
    },
  );

  testWidgets(
    'UserCutiIzinPage renders 3 summary cards, filter, empty state, and opens Form Pengajuan (Images 1, 2, 3)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserCutiIzinPage()));
      await tester.pumpAndSettle();

      // Verifikasi Topbar, Summary Cards & Empty State (Gambar 1)
      expect(find.text('Pengajuan Cuti & Izin'), findsWidgets);
      expect(find.text('Total Pengajuan'), findsOneWidget);
      expect(find.text('Menunggu'), findsOneWidget);
      expect(find.text('Disetujui'), findsOneWidget);
      expect(find.text('Belum Ada Pengajuan Izin / Cuti'), findsOneWidget);

      // Buka modal "Form Pengajuan Cuti & Izin" (Gambar 2 & 3)
      await tester.tap(find.text('Ajukan Izin Baru').first);
      await tester.pumpAndSettle();

      expect(find.text('Form Pengajuan Cuti & Izin'), findsOneWidget);
      expect(find.text('Jenis Pengajuan Ketidakhadiran *'), findsOneWidget);
      expect(find.text('Tanggal Mulai Izin / Cuti *'), findsOneWidget);
      expect(find.text('Tanggal Selesai Izin / Cuti *'), findsOneWidget);
      expect(find.text('Alasan Lengkap *'), findsOneWidget);
      expect(find.text('Kontak yang Dapat Dihubungi Selama Izin'), findsOneWidget);
      expect(find.text('Ajukan Permohonan'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Form Pengajuan Cuti & Izin'), findsNothing);
    },
  );

  testWidgets(
    'UserAduanPage renders header, empty state, and opens Buat Aduan modal (Images 4 & 5)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserAduanPage()));
      await tester.pumpAndSettle();

      // Verifikasi Header & Empty State (Gambar 4)
      expect(find.text('Aduan Masalah & Kendala'), findsWidgets);
      expect(find.text('Belum Ada Aduan yang Diajukan'), findsOneWidget);
      expect(find.text('Buat Aduan Baru'), findsOneWidget);

      // Buka modal "Buat Aduan Masalah Magang" (Gambar 5)
      await tester.tap(find.text('Buat Aduan Baru'));
      await tester.pumpAndSettle();

      expect(find.text('Buat Aduan Masalah Magang'), findsOneWidget);
      expect(find.text('Kategori Aduan *'), findsOneWidget);
      expect(find.text('Tingkat Prioritas *'), findsOneWidget);
      expect(find.text('Judul Aduan *'), findsOneWidget);
      expect(find.text('Deskripsi Masalah Lengkap *'), findsOneWidget);
      expect(find.text('Tingkat Kerahasiaan *'), findsOneWidget);
      expect(find.text('Kirim Aduan Resmi'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Buat Aduan Masalah Magang'), findsNothing);
    },
  );

  testWidgets(
    'UserArsipNilaiPage renders 3 summary cards and empty state (Image 6)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserArsipNilaiPage()));
      await tester.pumpAndSettle();

      // Verifikasi Header, Summary Cards & Empty State (Gambar 6)
      expect(find.text('Arsip Nilai & Rekapitulasi Evaluasi'), findsOneWidget);
      expect(find.text('Rata-rata Nilai Keseluruhan'), findsOneWidget);
      expect(find.text('Nilai Tertinggi Dicapai'), findsOneWidget);
      expect(find.text('Sesi Penilaian Dipublikasikan'), findsOneWidget);
      expect(find.text('Belum Ada Penilaian yang Dipublikasikan'), findsOneWidget);
    },
  );

  testWidgets(
    'UserInfoPerusahaanPage renders company profile, placement, tata tertib, K3, and documents (Images 1, 2, 3)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserInfoPerusahaanPage()));
      await tester.pumpAndSettle();

      // Verifikasi Header & Profil Perusahaan (Gambar 1)
      expect(find.text('Informasi Perusahaan & Panduan Magang'), findsOneWidget);
      expect(find.text('Profil Perusahaan'), findsOneWidget);
      expect(find.text('PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala'), findsOneWidget);
      expect(find.text('Penempatan & Jadwal Magang'), findsOneWidget);
      expect(find.text('Buka Halaman Presensi'), findsOneWidget);

      // Scroll hingga Tata Tertib terlihat (Gambar 2)
      await tester.scrollUntilVisible(find.text('Tata Tertib Magang'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('Tata Tertib Magang'), findsOneWidget);
      expect(find.text('Pakaian Rapi'), findsOneWidget);
      expect(find.text('Identitas PKL'), findsOneWidget);

      // Scroll hingga K3 terlihat (Gambar 2)
      await tester.scrollUntilVisible(find.text('Prosedur Keselamatan Kerja (K3)'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('Prosedur Keselamatan Kerja (K3)'), findsOneWidget);
      expect(find.text('Alat Pelindung Diri (APD)'), findsOneWidget);

      // Scroll hingga Kontak & Dokumen terlihat (Gambar 3)
      await tester.scrollUntilVisible(find.text('Kontak Penting & Dokumen Panduan'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('Kontak Penting & Dokumen Panduan'), findsOneWidget);
      expect(find.text('Buku Panduan Pelaksanaan PKL.pdf'), findsOneWidget);
      expect(find.text('Format Laporan Akhir PKL.docx'), findsOneWidget);
    },
  );

  testWidgets(
    'UserProfilPage renders identity card, emergency contact form, and placement details (Image 4)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserProfilPage()));
      await tester.pumpAndSettle();

      // Verifikasi Identitas Peserta Magang (Gambar 4 - Kiri)
      expect(find.text('Profil Saya & Data Penempatan'), findsOneWidget);
      expect(find.text('Identitas Peserta Magang'), findsOneWidget);
      expect(find.text('Rian Pratama'), findsOneWidget);
      expect(find.text('NIM: 2311102001'), findsOneWidget);
      expect(find.text('Aktif Magang'), findsOneWidget);
      expect(find.text('Telkom University'), findsOneWidget);
      expect(find.text('S1 Informatika'), findsOneWidget);

      // Verifikasi Kontak & Kontak Darurat (Gambar 4 - Kanan)
      expect(find.text('Kontak & Kontak Darurat'), findsOneWidget);
      expect(find.text('Nomor Telepon / WhatsApp Saya *'), findsOneWidget);
      expect(find.text('Nama Kontak Darurat (Orang Tua / Wali) *'), findsOneWidget);
      expect(find.text('Simpan Perubahan Kontak'), findsOneWidget);

      // Scroll untuk melihat Rincian Penempatan PKL (Gambar 4 - Bawah)
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Rincian Penempatan PKL di PLTU Adipala'), findsOneWidget);
      expect(find.text('DIVISI MAGANG'), findsOneWidget);
      expect(find.text('PEMBIMBING LAPANGAN'), findsOneWidget);
      expect(find.text('Kang Cihuy'), findsOneWidget);
      expect(find.text('Sedang Magang'), findsOneWidget);
    },
  );

  testWidgets(
    'Tanya Kami floating button opens interactive FAQ bottom sheet with searchable questions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: UserDashboardPage()));
      await tester.pumpAndSettle();

      // Tekan tombol floating Tanya Kami
      final tanyaKamiBtn = find.text('Tanya Kami');
      expect(tanyaKamiBtn, findsOneWidget);
      await tester.tap(tanyaKamiBtn);
      await tester.pumpAndSettle();

      // Verifikasi modal FAQ terbuka
      expect(find.text('Tanya Kami - Pusat Bantuan & FAQ'), findsOneWidget);
      expect(find.text('Apakah PLTU Adipala menerima mahasiswa magang?'), findsOneWidget);
      expect(find.text('Apa saja persyaratan untuk mengajukan magang?'), findsOneWidget);

      // Buka salah satu accordion FAQ untuk melihat jawaban
      await tester.tap(find.text('Apakah PLTU Adipala menerima mahasiswa magang?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala menerima mahasiswa'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tanya Kami - Pusat Bantuan & FAQ'), findsNothing);
    },
  );
}
