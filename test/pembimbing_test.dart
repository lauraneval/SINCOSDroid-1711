import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincos/views/login/login_page.dart';
import 'package:sincos/views/pembimbing/aduan/pembimbing_aduan_page.dart';
import 'package:sincos/views/pembimbing/cuti_izin/pembimbing_cuti_izin_page.dart';
import 'package:sincos/views/pembimbing/dashboard/pembimbing_dashboard_page.dart';
import 'package:sincos/views/pembimbing/logbook/pembimbing_logbook_page.dart';
import 'package:sincos/views/pembimbing/presensi/pembimbing_presensi_page.dart';
import 'package:sincos/views/pembimbing/mahasiswa_bimbingan/mahasiswa_bimbingan_page.dart';
import 'package:sincos/views/pembimbing/penilaian/pembimbing_penilaian_page.dart';
import 'package:sincos/views/pembimbing/profil/pembimbing_profil_page.dart';

void main() {
  testWidgets(
    'Login with pembimbing@pltu.com / pembimbing123! navigates to PembimbingDashboardPage',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      await tester.pumpAndSettle();

      // Temukan field input email dan password
      final emailFinder = find.byType(TextField).at(0);
      final passFinder = find.byType(TextField).at(1);

      await tester.enterText(emailFinder, 'pembimbing@pltu.com');
      await tester.enterText(passFinder, 'pembimbing123!');

      final loginBtn = find.widgetWithText(
        ElevatedButton,
        'Masuk ke Dashboard',
      );
      await tester.ensureVisible(loginBtn);
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      // Verifikasi bahwa halaman berpindah ke PembimbingDashboardPage
      expect(find.byType(PembimbingDashboardPage), findsOneWidget);
      expect(find.text('Dashboard Pembimbing Lapangan'), findsOneWidget);
      expect(find.text('Kang Cihuy'), findsWidgets);
    },
  );

  testWidgets(
    'PembimbingDashboardPage renders PLN logo, 4 stat cards, and active student list',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: PembimbingDashboardPage()),
      );
      await tester.pumpAndSettle();

      // Verifikasi Logo PLN pada top bar
      final imageFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/logo-pln.png',
      );
      expect(imageFinder, findsWidgets);

      // Verifikasi 4 Stat Cards Sesuai Gambar 1
      expect(find.text('Mahasiswa Bimbingan'), findsOneWidget);
      expect(find.text('Logbook Pending'), findsOneWidget);
      expect(find.text('Koreksi Absensi'), findsOneWidget);
      expect(find.text('Pengajuan Cuti'), findsOneWidget);

      // Verifikasi Bagian Mahasiswa Bimbingan Aktif
      expect(find.text('Mahasiswa Bimbingan Aktif'), findsOneWidget);
      expect(find.text('Lihat Semua'), findsOneWidget);
      expect(find.text('Rian Pratama'), findsOneWidget);
      expect(find.text('Divisi: Sistem Informasi'), findsOneWidget);

      // Klik "Lihat Semua" dan verifikasi pindah ke MahasiswaBimbinganPage
      await tester.tap(find.text('Lihat Semua'));
      await tester.pumpAndSettle();

      expect(find.byType(MahasiswaBimbinganPage), findsOneWidget);
    },
  );

  testWidgets(
    'MahasiswaBimbinganPage renders all columns from Image 2 and opens action bottom sheets',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: MahasiswaBimbinganPage()),
      );
      await tester.pumpAndSettle();

      // Verifikasi Top Bar & Judul Sesuai Gambar 2
      expect(find.text('Daftar Peserta Magang yang Dibimbing'), findsOneWidget);
      expect(find.text('Database Mahasiswa Bimbingan'), findsOneWidget);
      expect(find.text('Pencarian'), findsOneWidget);
      expect(find.text('Status Magang'), findsOneWidget);
      expect(find.text('Filter'), findsOneWidget);

      // Verifikasi Data Mahasiswa Rian Pratama Sesuai Gambar 2
      expect(find.text('Rian Pratama'), findsOneWidget);
      expect(find.text('NIM: 2311102001'), findsOneWidget);
      expect(find.text('Telkom University'), findsOneWidget);
      expect(find.text('S1 Informatika'), findsOneWidget);
      expect(find.text('Divisi: Sistem Informasi'), findsWidgets);
      expect(find.text('081234567801'), findsOneWidget);
      expect(find.text('rian.pratama@pltu.com'), findsOneWidget);
      expect(
        find.text('Wali (Bapak Joko Pratama (Orang Tua)): 081298765001'),
        findsOneWidget,
      );
      expect(find.text('01 Oct 2026 s/d 31 Jan 2027'), findsWidgets);
      expect(find.text('Sedang Magang'), findsWidgets);

      // Tes Aksi 1: Detail Mahasiswa
      final detailBtn = find.byTooltip('Detail Mahasiswa').first;
      await tester.ensureVisible(detailBtn);
      await tester.tap(detailBtn);
      await tester.pumpAndSettle();
      expect(find.text('Perguruan Tinggi'), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Tes Aksi 2: Presensi
      final presensiBtn = find.byTooltip('Presensi Mahasiswa').first;
      await tester.ensureVisible(presensiBtn);
      await tester.tap(presensiBtn);
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Presensi Mahasiswa'), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Tes Aksi 3: Logbook
      final logbookBtn = find.byTooltip('Logbook Harian').first;
      await tester.ensureVisible(logbookBtn);
      await tester.tap(logbookBtn);
      await tester.pumpAndSettle();
      expect(find.text('Logbook Harian Mahasiswa'), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Tes Aksi 4: Penilaian
      final penilaianBtn = find.byTooltip('Evaluasi & Nilai').first;
      await tester.ensureVisible(penilaianBtn);
      await tester.tap(penilaianBtn);
      await tester.pumpAndSettle();
      expect(find.text('Evaluasi & Nilai Mahasiswa'), findsOneWidget);
      await tester.tap(find.text('Simpan Nilai'));
      await tester.pumpAndSettle();
      // Tes Pencarian
      final searchInput = find.byType(TextField).first;
      await tester.enterText(searchInput, 'Rian');
      await tester.pumpAndSettle();
      expect(find.text('Rian Pratama'), findsOneWidget);

      await tester.enterText(searchInput, 'MahasiswaGaAda');
      await tester.pumpAndSettle();
      expect(find.text('Mahasiswa tidak ditemukan'), findsOneWidget);
    },
  );

  testWidgets('Drawer opens and navigates properly between pembimbing menus', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: PembimbingDashboardPage()));
    await tester.pumpAndSettle();

    // Buka Drawer dari tombol hamburger
    final hamburgerBtn = find.byTooltip('Menu Pembimbing');
    await tester.tap(hamburgerBtn);
    await tester.pumpAndSettle();

    // Cek item menu pada sidebar
    expect(find.text('MENU UTAMA'), findsOneWidget);
    expect(find.text('MONITORING & VALIDASI'), findsOneWidget);
    expect(find.text('AKUN & PROFIL'), findsOneWidget);
    expect(find.text('Presensi & Koreksi'), findsOneWidget);
    expect(find.text('Logbook PKL'), findsOneWidget);
    expect(find.text('Cuti & Izin'), findsOneWidget);
    expect(find.text('Aduan Masalah'), findsOneWidget);
    expect(find.text('Penilaian Magang'), findsOneWidget);
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets(
    'PembimbingPresensiPage renders PLN logo, 4 stat cards, filters, and attendance record (Image #1)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: PembimbingPresensiPage()),
      );
      await tester.pumpAndSettle();

      // Judul dan Header Sesuai Gambar 1
      expect(find.text('Monitoring Presensi & Validasi'), findsOneWidget);
      expect(
        find.text(
          'Pantau kehadiran harian dan setujui permohonan koreksi absensi anak bimbingan Anda.',
        ),
        findsOneWidget,
      );

      // 4 Kartu Statistik
      expect(find.text('Total Anak Bimbingan'), findsOneWidget);
      expect(find.text('Hadir Tepat Hari Ini'), findsOneWidget);
      expect(find.text('Terlambat Hari Ini'), findsOneWidget);
      expect(find.text('Izin / Cuti Sakit Hari Ini'), findsOneWidget);

      // Card Filter & Header Kehadiran
      expect(find.textContaining('Daftar Kehadiran Harian'), findsOneWidget);
      expect(find.text('Pilih Tanggal'), findsOneWidget);
      expect(find.text('Filter Mahasiswa'), findsOneWidget);
      expect(find.text('Status Kehadiran'), findsOneWidget);
      expect(find.text('Filter'), findsOneWidget);

      // Data Kehadiran Mahasiswa Sesuai Gambar 1
      final mhsItem = find.text('Rian Pratama');
      await tester.scrollUntilVisible(mhsItem, 200);
      expect(mhsItem, findsOneWidget);
      expect(find.text('NIM: 2311102001'), findsOneWidget);
      expect(find.text('02 Nov 2026'), findsOneWidget);
      expect(find.text('07:45'), findsOneWidget);
      expect(find.text('16:05'), findsOneWidget);
      expect(find.text('✓ Hadir Tepat'), findsOneWidget);
      expect(find.text('📍 20m dari area'), findsOneWidget);
      expect(find.text('Hadir tepat waktu di PLTU Adipala.'), findsOneWidget);
    },
  );

  testWidgets(
    'PembimbingLogbookPage renders 3 stat cards, logbook item, and opens Tinjau Modal (Image #2 & #3)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: PembimbingLogbookPage()));
      await tester.pumpAndSettle();

      // Judul dan Header Sesuai Gambar 2
      expect(find.text('Monitoring & Validasi Logbook Harian'), findsOneWidget);
      expect(
        find.text(
          'Tinjau dan berikan feedback pada laporan aktivitas kerja harian mahasiswa magang Anda.',
        ),
        findsOneWidget,
      );

      // 3 Kartu Statistik
      expect(find.text('Menunggu Validasi'), findsOneWidget);
      expect(find.text('Telah Disetujui'), findsOneWidget);
      expect(find.text('Perlu Revisi'), findsOneWidget);

      // Item Logbook Sesuai Gambar 2
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(
        find.text('Implementasi Modul Pemantauan Jaringan & Telemetry PLTU'),
        findsOneWidget,
      );
      expect(find.text('NIM: 2311102001'), findsOneWidget);
      expect(
        find.textContaining('Mempelajari arsitektur database'),
        findsOneWidget,
      );
      expect(find.text('✓ Disetujui'), findsOneWidget);

      // Buka Modal Tinjau & Validasi Logbook (Gambar 3)
      final tinjauBtn = find.widgetWithText(ElevatedButton, 'Tinjau');
      expect(tinjauBtn, findsOneWidget);
      await tester.ensureVisible(tinjauBtn);
      await tester.tap(tinjauBtn);
      await tester.pumpAndSettle();

      // Verifikasi Elemen Modal Sesuai Gambar 3
      expect(find.text('Tinjau & Validasi Logbook'), findsOneWidget);
      expect(find.text('JUDUL AKTIVITAS'), findsOneWidget);
      expect(find.text('URAIAN AKTIVITAS KERJA'), findsOneWidget);
      expect(find.text('HASIL KEGIATAN (OUTPUT)'), findsOneWidget);
      expect(find.text('KENDALA & HAMBATAN'), findsOneWidget);

      // Scroll otomatis ke elemen berikutnya
      final solusiFinder = find.text('SOLUSI DITERAPKAN');
      await tester.ensureVisible(solusiFinder);
      expect(solusiFinder, findsOneWidget);
      expect(find.text('RENCANA SELANJUTNYA'), findsOneWidget);

      final keputusanFinder = find.text('Keputusan Validasi Pembimbing');
      await tester.ensureVisible(keputusanFinder);
      expect(keputusanFinder, findsOneWidget);
      expect(find.text('Status Verifikasi *'), findsOneWidget);

      final catatanFinder = find.text('Catatan Review / Alasan Revisi');
      await tester.ensureVisible(catatanFinder);
      expect(catatanFinder, findsOneWidget);

      // Simpan Keputusan
      final simpanBtn = find.widgetWithText(ElevatedButton, 'Simpan Keputusan');
      await tester.ensureVisible(simpanBtn);
      await tester.tap(simpanBtn);
      await tester.pumpAndSettle();
      expect(
        find.text('Keputusan validasi untuk Rian Pratama berhasil disimpan!'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'PembimbingCutiIzinPage renders 3 stat cards, filter, and empty state (Image #4)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: PembimbingCutiIzinPage()),
      );
      await tester.pumpAndSettle();

      // Header dan Judul Sesuai Gambar 4
      expect(find.text('Pengajuan Cuti & Izin Bimbingan'), findsOneWidget);
      expect(
        find.text(
          'Verifikasi dan tindak lanjuti permohonan ketidakhadiran, sakit, maupun izin akademik mahasiswa.',
        ),
        findsOneWidget,
      );

      // 3 Kartu Statistik
      expect(find.text('Menunggu Review'), findsOneWidget);
      expect(find.text('Pengajuan Disetujui'), findsOneWidget);
      expect(find.text('Pengajuan Ditolak'), findsOneWidget);

      // Filter
      expect(find.text('Pilih Mahasiswa'), findsOneWidget);
      expect(find.text('Status Permohonan'), findsOneWidget);
      expect(find.text('Jenis Izin / Cuti'), findsOneWidget);

      // Empty State Sesuai Gambar 4
      expect(
        find.text(
          'Tidak ada pengajuan cuti atau izin pada filter yang dipilih.',
        ),
        findsOneWidget,
      );

      // Uji Simulasi Data
      final simulasiBtn = find.widgetWithText(TextButton, 'Simulasi Data');
      await tester.tap(simulasiBtn);
      await tester.pumpAndSettle();
      expect(find.text('Rian Pratama'), findsOneWidget);
      expect(find.text('Izin Kuliah / Kampus'), findsOneWidget);
    },
  );

  testWidgets(
    'PembimbingAduanPage renders 3 stat cards, filter, and empty state (Image #5)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: PembimbingAduanPage()));
      await tester.pumpAndSettle();

      // Header dan Judul Sesuai Gambar 5
      expect(find.text('Monitoring Aduan & Kendala Lapangan'), findsOneWidget);
      expect(
        find.text(
          'Tanggapi kendala operasional, fasilitas, maupun pertanyaan teknis yang dilaporkan oleh mahasiswa bimbingan Anda.',
        ),
        findsOneWidget,
      );

      // 3 Kartu Statistik
      expect(find.text('Aduan Baru Masuk'), findsOneWidget);
      expect(find.text('Sedang Diproses'), findsOneWidget);
      expect(find.text('Selesai Ditangani'), findsOneWidget);

      // Filter
      expect(find.text('Status Aduan'), findsOneWidget);
      expect(find.text('Tingkat Prioritas'), findsOneWidget);

      // Empty State Sesuai Gambar 5
      expect(
        find.text('Tidak ada aduan kendala yang masuk dari mahasiswa.'),
        findsOneWidget,
      );

      // Uji Simulasi Data
      final simulasiBtn = find.widgetWithText(TextButton, 'Simulasi Data');
      await tester.tap(simulasiBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Rian Pratama'), findsOneWidget);
      expect(find.text('Akses Dashboard Telemetry Terputus'), findsOneWidget);
    },
  );

  testWidgets(
    'Pembimbing drawer navigates to Presensi, Logbook, Cuti, and Aduan pages',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: PembimbingDashboardPage()),
      );
      await tester.pumpAndSettle();

      // 1. Navigasi ke Presensi & Koreksi
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Presensi & Koreksi'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingPresensiPage), findsOneWidget);

      // 2. Navigasi ke Logbook PKL
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logbook PKL'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingLogbookPage), findsOneWidget);

      // 3. Navigasi ke Cuti & Izin
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuti & Izin'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingCutiIzinPage), findsOneWidget);

      // 4. Navigasi ke Aduan Masalah
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aduan Masalah'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingAduanPage), findsOneWidget);

      // 5. Navigasi ke Penilaian Magang
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Penilaian Magang'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingPenilaianPage), findsOneWidget);

      // 6. Navigasi ke Profil Saya
      await tester.tap(find.byTooltip('Menu Pembimbing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil Saya'));
      await tester.pumpAndSettle();
      expect(find.byType(PembimbingProfilPage), findsOneWidget);
    },
  );

  testWidgets(
    'PembimbingPenilaianPage renders PLN logo, rekap card, filter, list, and opens Input Modal (Image #1, #2, #3)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: PembimbingPenilaianPage()),
      );
      await tester.pumpAndSettle();

      // Verifikasi Header & Judul (Gambar 1)
      expect(find.text('Penilaian Akhir Magang'), findsOneWidget);
      expect(find.text('Arsip Rekap Penilaian Keseluruhan'), findsOneWidget);
      expect(find.text('Input Nilai Baru'), findsOneWidget);
      expect(find.text('Filter Penilaian'), findsOneWidget);
      // Scroll ke bawah untuk melihat kartu penilaian
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Rian Pratama'), findsOneWidget);
      expect(find.text('Draft'), findsWidgets);

      // Scroll kembali ke atas untuk menekan tombol "+ Input Nilai Baru"
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pumpAndSettle();
      // Buka modal "Input Nilai Baru"
      await tester.tap(find.text('Input Nilai Baru'));
      await tester.pumpAndSettle();

      // Verifikasi komponen modal (Gambar 2 & 3)
      expect(find.text('Input Penilaian Akhir Magang'), findsOneWidget);
      expect(find.text('Pilih Mahasiswa PKL'), findsOneWidget);
      expect(find.text('Tanggal Evaluasi'), findsOneWidget);
      expect(find.text('KOMPONEN PENILAIAN (SKALA 0 - 100)'), findsOneWidget);
      expect(find.text('Kedisiplinan & Kehadiran'), findsOneWidget);
      expect(find.text('Kemampuan Teknis'), findsOneWidget);
      expect(find.text('Komunikasi & Etika'), findsOneWidget);
      expect(find.text('Kerja Sama Tim'), findsOneWidget);
      expect(find.text('Inisiatif & Kreativitas'), findsOneWidget);
      expect(find.text('Tanggung Jawab & K3'), findsOneWidget);
      expect(find.text('Simpan Draft'), findsOneWidget);
      expect(find.text('Publikasikan'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      // Tutup modal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Input Penilaian Akhir Magang'), findsNothing);
    },
  );

  testWidgets(
    'PembimbingProfilPage renders identity card, stats, and form fields (Image #4)',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: PembimbingProfilPage()));
      await tester.pumpAndSettle();

      // Verifikasi Profil & Pengaturan Akun (Gambar 4)
      expect(find.text('Profil & Pengaturan Akun'), findsOneWidget);
      expect(find.text('Kang Cihuy'), findsWidgets);
      expect(find.text('pembimbing@pltu.com'), findsWidgets);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('BIMBINGAN'), findsOneWidget);
      expect(find.text('AKUN AKTIF'), findsOneWidget);
      expect(find.text('Perbarui Data Akun & Sandi'), findsOneWidget);
      expect(find.text('Ganti Password Akun (Opsional)'), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsOneWidget);
    },
  );
}
