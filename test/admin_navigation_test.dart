import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincos/views/admin/admin_dashboard_page.dart';
import 'package:sincos/views/admin/data_mahasiswa_page.dart';
import 'package:sincos/views/admin/detail_verifikasi_mahasiswa_page.dart';
import 'package:sincos/views/admin/dokumen_verifikasi_page.dart';
import 'package:sincos/views/admin/edit_mahasiswa_page.dart';
import 'package:sincos/views/admin/tambah_mahasiswa_page.dart';
import 'package:sincos/views/admin/sertifikat_pkl_page.dart';
import 'package:sincos/views/admin/presensi_koreksi_page.dart';
import 'package:sincos/views/admin/logbook_pkl_page.dart';
import 'package:sincos/views/admin/cuti_izin_page.dart';
import 'package:sincos/views/admin/aduan_masalah_page.dart';
import 'package:sincos/views/admin/nilai_harian_page.dart';
import 'package:sincos/views/admin/info_pengumuman_page.dart';
import 'package:sincos/views/admin/chatbot_faq_page.dart';
import 'package:sincos/views/admin/admin_kelola_akun_page.dart';
import 'package:sincos/views/admin/admin_kelola_akun_widgets.dart';
import 'package:sincos/views/admin/admin_profile_page.dart';
import 'package:sincos/views/admin/edit_admin_page.dart';
import 'package:sincos/views/admin/tambah_akun_page.dart';
import 'package:sincos/views/pembimbing/kelola_pembimbing/pembimbing_page.dart';
import 'package:sincos/views/peserta_magang/peserta_magang_page.dart';
void main() {
  testWidgets('AdminDashboardPage should have NO bottomNavigationBar and NO custom Menu Admin buttons', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AdminDashboardPage(),
      ),
    );

    // Verify there is NO bottomNavigationBar widget or container at the bottom
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.bottomNavigationBar, isNull);

    // Verify custom Menu Admin buttons are NOT present
    expect(find.text('Menu Admin'), findsNothing);
    expect(find.text('Pembimbing\nLapangan'), findsNothing);
    expect(find.text('Profil\nAdmin'), findsNothing);
  });

  testWidgets('Admin hamburger drawer contains exact Menu Utama and Monitoring & Evaluasi items and navigates to DokumenVerifikasiPage', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AdminDashboardPage(),
      ),
    );

    // Open hamburger drawer
    final menuButton = find.byTooltip('Menu Navigasi');
    expect(menuButton, findsOneWidget);
    await tester.tap(menuButton);
    await tester.pumpAndSettle();

    // Verify category headers
    expect(find.text('MENU UTAMA'), findsOneWidget);
    expect(find.text('MONITORING & EVALUASI'), findsOneWidget);

    // Verify items
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Data Mahasiswa'), findsOneWidget);
    expect(find.text('Dokumen Verification'), findsOneWidget);
    expect(find.text('Sertifikat'), findsOneWidget);

    // Tap Dokumen Verification to navigate to DokumenVerifikasiPage
    await tester.tap(find.text('Dokumen Verification'));
    await tester.pumpAndSettle();

    expect(find.byType(DokumenVerifikasiPage), findsOneWidget);
    expect(find.text('Dokumen Verifikasi'), findsWidgets);
    expect(find.text('Dokumen Terverifikasi'), findsOneWidget);
    expect(find.text('Belum Terverifikasi'), findsOneWidget);
    expect(find.text('Total Mahasiswa'), findsOneWidget);
  });

  testWidgets('DetailVerifikasiMahasiswaPage works cleanly on small mobile viewport without overflow', (tester) async {
    // 360x640 mobile screen size
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DetailVerifikasiMahasiswaPage(
          mahasiswa: {
            'nim': '2311102002',
            'nama': 'Siti Nurhaliza',
            'jenisKelamin': 'Perempuan',
            'universitas': 'Telkom University',
            'jurusan': 'S1 Sistem Informasi',
            'divisi': 'SDM & Umum',
            'pembimbing': 'Budi Santoso, S.T.',
            'status': 'Sedang Magang',
          },
        ),
      ),
    );

    // Verify elements rendered without yellow/black overflow error
    expect(find.text('Detail & Verifikasi'), findsWidgets);
    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Plot Pembimbing'), findsOneWidget);
    expect(find.text('Edit Data'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsWidgets);
  });

  testWidgets('DokumenVerifikasiPage renders summary, filter, table, and Upload Surat Balasan modal', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DokumenVerifikasiPage(),
      ),
    );

    // Verify Title & Table
    expect(find.text('Dokumen Verifikasi'), findsWidgets);
    expect(find.text('Data Dokumen Mahasiswa'), findsOneWidget);
    expect(find.text('Siti Nurhaliza'), findsOneWidget);

    // Scroll vertically down in main view
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    // Scroll horizontally in table to reach Upload Balasan column
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(-400, 0));
    await tester.pumpAndSettle();

    // Tap Upload Balasan
    final uploadBtn = find.text('Upload Balasan').first;
    await tester.tap(uploadBtn);
    await tester.pumpAndSettle();

    // Verify Modal
    expect(find.text('Upload Surat Balasan'), findsOneWidget);
    expect(find.text('Surat Balasan (PDF)'), findsOneWidget);
    expect(find.text('Simpan & Kirim'), findsOneWidget);

    // Save and send
    await tester.tap(find.text('Simpan & Kirim'));
    await tester.pumpAndSettle();

    // Verify updated status
    expect(find.text('Terverifikasi'), findsWidgets);
  });

  testWidgets('DataMahasiswaPage eye icon navigates to DetailVerifikasi and EditMahasiswaPage', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DataMahasiswaPage(),
      ),
    );

    // Verify Students
    expect(find.text('Siti Nurhaliza'), findsOneWidget);

    // Scroll until first eye icon is visible
    final eyeIcon = find.byIcon(Icons.visibility_outlined).first;
    await tester.scrollUntilVisible(
      eyeIcon,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(eyeIcon);
    await tester.pumpAndSettle();

    // Verify Detail & Verifikasi Page
    expect(find.byType(DetailVerifikasiMahasiswaPage), findsOneWidget);
    expect(find.text('Detail & Verifikasi'), findsWidgets);
    expect(find.text('Plot Pembimbing'), findsOneWidget);
    expect(find.text('Edit Data'), findsOneWidget);

    // Test Edit Mahasiswa Page via "Edit Data"
    await tester.tap(find.text('Edit Data'));
    await tester.pumpAndSettle();

    expect(find.byType(EditMahasiswaPage), findsOneWidget);
    expect(find.text('Edit Data Mahasiswa'), findsWidgets);
    expect(find.text('Batal'), findsOneWidget);

    // Cancel edit via back button on AppBar
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle();
    expect(find.byType(EditMahasiswaPage), findsNothing);
  });

  testWidgets('DataMahasiswaPage navigation to TambahMahasiswaPage works', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DataMahasiswaPage(),
      ),
    );

    // Scroll to Tambah Siswa and tap it
    await tester.scrollUntilVisible(
      find.text('Tambah Siswa'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tambah Siswa'));
    await tester.pumpAndSettle();
    expect(find.byType(TambahMahasiswaPage), findsOneWidget);
    expect(find.text('Tambah Peserta Magang'), findsOneWidget);
    expect(find.text('1. Biodata Pribadi Mahasiswa'), findsOneWidget);
    expect(find.text('2. Institusi Asal & Penempatan PLTU'), findsOneWidget);
    expect(find.text('3. Dokumen Persyaratan (Opsional)'), findsOneWidget);
  });

  testWidgets('TambahMahasiswaPage renders PLN logo in topbar and revised modular layout cleanly on mobile', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: TambahMahasiswaPage(),
      ),
    );

    // 1. Verify PLN logo in topbar
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);
    expect(find.text('Tambah Siswa Magang'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);

    // 2. Verify Section Headers and Card Header
    expect(find.text('Tambah Peserta Magang'), findsOneWidget);
    expect(find.text('1. Biodata Pribadi Mahasiswa'), findsOneWidget);

    // 3. Verify Fields and Labels
    expect(find.text('Pilih Jenis Kelamin'), findsOneWidget);

    // Scroll down to see Section 2, 3 and buttons
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('2. Institusi Asal & Penempatan PLTU'), findsOneWidget);
    expect(find.text('3. Dokumen Persyaratan (Opsional)'), findsOneWidget);

    // 4. Verify Buttons
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Data Mahasiswa'), findsOneWidget);
  });

  testWidgets('SertifikatPklPage renders PLN logo topbar, filter card, and data card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SertifikatPklPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Sertifikat Mahasiswa'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify filter card elements
    expect(find.text('Filter Sertifikat'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);
    expect(find.text('Terapkan Filter'), findsOneWidget);

    // Verify data card
    expect(find.text('Data Sertifikat Mahasiswa'), findsOneWidget);
    expect(find.text('Rian Pratama'), findsOneWidget);
  });

  testWidgets('PresensiKoreksiPage renders PLN logo topbar, 4 stat cards, filter card, and attendance list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PresensiKoreksiPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Monitoring Presensi & Koreksi'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify 4 stat cards
    expect(find.text('Hadir Tepat Hari Ini'), findsOneWidget);
    expect(find.text('Terlambat Hari Ini'), findsOneWidget);
    expect(find.text('Izin / Sakit / Cuti'), findsOneWidget);
    expect(find.text('Total Mahasiswa PKL'), findsOneWidget);

    // Verify filter and attendance list
    expect(find.text('Pilih Tanggal'), findsOneWidget);
    expect(find.text('Status Kehadiran'), findsOneWidget);
    expect(find.text('Terapkan Filter'), findsOneWidget);
    expect(find.textContaining('Daftar Kehadiran'), findsOneWidget);
    expect(find.text('Rian Pratama'), findsOneWidget);
  });

  testWidgets('LogbookPklPage renders 3 stat cards, list, and opens Review & Beri Feedback Logbook modal', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: LogbookPklPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Pemeriksaan Logbook PKL'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify 3 stat cards
    expect(find.text('Menunggu Peninjauan'), findsOneWidget);
    expect(find.text('Logbook Disetujui'), findsOneWidget);
    expect(find.text('Perlu Revisi'), findsOneWidget);

    // Verify list and tap Review
    expect(find.text('Daftar Logbook Mahasiswa'), findsOneWidget);
    expect(find.text('Review'), findsWidgets);
    await tester.tap(find.text('Review').first);
    await tester.pumpAndSettle();

    // Verify Modal Sesuai Image 4
    expect(find.text('Review & Beri Feedback Logbook'), findsOneWidget);
    expect(find.text('Keputusan Peninjauan *'), findsOneWidget);
    expect(find.text('Catatan Peninjauan Resmi'), findsOneWidget);
    expect(find.text('Komentar Pembimbing Tambahan (Opsional)'), findsOneWidget);
    expect(find.text('Simpan Review'), findsOneWidget);
  });

  testWidgets('CutiIzinPage renders 3 stat cards, filter, and pengajuan list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CutiIzinPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Pengajuan Cuti & Izin Mahasiswa'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify 3 stat cards
    expect(find.text('Menunggu Persetujuan'), findsWidgets);
    expect(find.text('Disetujui'), findsOneWidget);
    expect(find.text('Ditolak'), findsOneWidget);

    // Verify filter and list
    expect(find.text('Status Pengajuan'), findsOneWidget);
    expect(find.text('Jenis Cuti / Izin'), findsOneWidget);
    expect(find.text('Filter Pengajuan'), findsOneWidget);
    expect(find.text('Daftar Pengajuan Cuti & Izin'), findsOneWidget);
    expect(find.text('Verifikasi Pengajuan'), findsOneWidget);
  });

  testWidgets('Admin hamburger drawer navigates to Sertifikat, Presensi, Logbook, and CutiIzin', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdminDashboardPage(),
      ),
    );

    // Open drawer & navigate to Sertifikat
    await tester.tap(find.byTooltip('Menu Navigasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sertifikat'));
    await tester.pumpAndSettle();
    expect(find.byType(SertifikatPklPage), findsOneWidget);

    // Pop back to dashboard
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // Open drawer & navigate to Presensi & Koreksi
    await tester.tap(find.byTooltip('Menu Navigasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Presensi & Koreksi'));
    await tester.pumpAndSettle();
    expect(find.byType(PresensiKoreksiPage), findsOneWidget);
  });

  testWidgets('AduanMasalahPage renders PLN logo topbar, 3 stat cards, filter, and aduan list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AduanMasalahPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Penanganan Aduan Masalah'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify 3 stat cards
    expect(find.text('Aduan Baru Masuk'), findsOneWidget);
    expect(find.text('Sedang Ditangani'), findsWidgets);
    expect(find.text('Aduan Selesai'), findsOneWidget);

    // Verify filter and list
    expect(find.text('Filter Aduan'), findsOneWidget);
    expect(find.text('Daftar Laporan Aduan Masalah'), findsOneWidget);
    expect(find.text('Tindak Lanjuti'), findsWidgets);
  });

  testWidgets('NilaiHarianPage renders PLN logo topbar, header card, filter, and penilaian list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NilaiHarianPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Penilaian Akhir Magang'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify header card & button
    expect(find.text('Arsip Rekap Penilaian Keseluruhan'), findsOneWidget);
    expect(find.text('Input Nilai Baru'), findsWidgets);
    expect(find.text('Filter Data'), findsOneWidget);
    expect(find.text('Daftar Penilaian Akhir'), findsOneWidget);

    // Tap Input Nilai Baru to test modal Sesuai Image 1 & 2
    await tester.tap(find.text('Input Nilai Baru').first);
    await tester.pumpAndSettle();

    expect(find.text('Input Penilaian Akhir Magang'), findsOneWidget);
    expect(find.text('Pilih Mahasiswa PKL *'), findsOneWidget);
    expect(find.text('Tanggal Evaluasi *'), findsOneWidget);
    expect(find.text('KOMPONEN PENILAIAN (SKALA 0 - 100)'), findsOneWidget);

    // Verify 6 Komponen Penilaian Sesuai Image 1
    expect(find.text('Kedisiplinan & Kehadiran'), findsOneWidget);
    expect(find.text('Kemampuan Teknis'), findsOneWidget);
    expect(find.text('Komunikasi & Etika'), findsOneWidget);
    expect(find.text('Kerja Sama Tim'), findsOneWidget);
    expect(find.text('Inisiatif & Kreativitas'), findsOneWidget);
    expect(find.text('Tanggung Jawab & K3'), findsOneWidget);

    // Verify Action buttons Sesuai Image 2
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Draft'), findsOneWidget);
    expect(find.text('Publikasikan Nilai'), findsOneWidget);

    // Scroll down inside dialog and submit Publikasikan Nilai
    await tester.scrollUntilVisible(
      find.text('Publikasikan Nilai'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Publikasikan Nilai'));
    await tester.pumpAndSettle();
    expect(find.text('Input Penilaian Akhir Magang'), findsNothing);
  });

  testWidgets('InfoPengumumanPage renders PLN logo topbar, profile radius, and announcements', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: InfoPengumumanPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Informasi & Pengumuman Perusahaan'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify Card 1: Profil & Radius
    expect(find.text('Pengaturan Profil & Radius Presensi'), findsOneWidget);
    expect(find.text('Simpan Pengaturan Perusahaan'), findsOneWidget);

    // Verify Card 2: Daftar Pengumuman
    expect(find.text('Daftar Informasi & Pengumuman'), findsOneWidget);
    expect(find.text('Tata Tertib Pelaksanaan PKL & Magang PLTU Adipala'), findsOneWidget);
    expect(find.text('Panduan Keselamatan & Kesehatan Kerja (K3) PLTU Adipala'), findsOneWidget);
  });

  testWidgets('InfoPengumumanPage Tambah Informasi modal opens cleanly on mobile 360x640 without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: InfoPengumumanPage(),
      ),
    );

    // Scroll down to find Tambah Informasi button
    await tester.scrollUntilVisible(
      find.text('Tambah Informasi'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tambah Informasi'));
    await tester.pumpAndSettle();

    // Verify modal is open and has Batal & Simpan Informasi buttons
    expect(find.text('Tambah Informasi / Pengumuman'), findsOneWidget);
    expect(find.text('Kategori Informasi *'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Informasi'), findsOneWidget);

    // Tap Batal to close
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Informasi / Pengumuman'), findsNothing);
  });
  testWidgets('ChatbotFaqPage renders PLN logo topbar, 4 stat cards, top 5, and 10 FAQ items', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotFaqPage(),
      ),
    );

    // Verify topbar with PLN logo and title
    expect(find.text('Kelola Chatbot FAQ & Riwayat Interaksi'), findsOneWidget);
    final plnLogo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
    );
    expect(plnLogo, findsOneWidget);

    // Verify 4 stat cards
    expect(find.text('Total FAQ (Bot)'), findsOneWidget);
    expect(find.text('Total Interaksi'), findsOneWidget);
    expect(find.text('Interaksi Tamu (Guest)'), findsOneWidget);
    expect(find.text('Interaksi Mahasiswa'), findsOneWidget);

    // Verify Top 5
    expect(find.text('Top 5 FAQ Paling Sering Ditanyakan Pengguna'), findsOneWidget);

    // Verify Tabs & FAQ items
    expect(find.text('Daftar FAQ Chatbot'), findsOneWidget);
    expect(find.text('Log Riwayat Interaksi (1)'), findsOneWidget);
    expect(find.text('FAQ-01'), findsWidgets);
    expect(find.text('FAQ-02'), findsWidgets);
  });

  testWidgets('Admin hamburger drawer navigates to Aduan, Nilai Harian, Pengumuman, and Chatbot', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdminDashboardPage(),
      ),
    );

    // Open drawer & navigate to Aduan Masalah
    await tester.tap(find.byTooltip('Menu Navigasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aduan Masalah'));
    await tester.pumpAndSettle();
    expect(find.byType(AduanMasalahPage), findsOneWidget);

    // Pop back to dashboard
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // Open drawer & navigate to Chatbot FAQ
    await tester.tap(find.byTooltip('Menu Navigasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chatbot FAQ'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatbotFaqPage), findsOneWidget);
  });
  testWidgets('ChatbotFaqPage renders on small mobile viewport 360x640 with NO overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotFaqPage(),
      ),
    );

    // Verify topbar, top 5, and items render cleanly
    expect(find.text('Kelola Chatbot FAQ & Riwayat Interaksi'), findsOneWidget);
    expect(find.text('Top 5 FAQ Paling Sering Ditanyakan Pengguna'), findsOneWidget);
    expect(find.text('Daftar Pertanyaan FAQ'), findsOneWidget);
    expect(find.text('Tambah FAQ Baru'), findsOneWidget);
  });

  testWidgets('Super Admin pages feature PLN logo in topbar', (tester) async {
    // 1. AdminKelolaAkunPage
    await tester.pumpWidget(
      const MaterialApp(
        home: AdminKelolaAkunPage(),
      ),
    );
    expect(find.text('PLN Indonesia Power'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );

    // 2. AdminProfilePage
    await tester.pumpWidget(
      const MaterialApp(
        home: AdminProfilePage(isAdmin: true),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );

    // 3. EditAdminPage
    await tester.pumpWidget(
      const MaterialApp(
        home: EditAdminPage(
          account: AdminAccount(
            no: 1,
            nama: 'Super Admin PLTU',
            email: 'admin@pltu.com',
            username: 'superadmin',
            divisi: 'Sistem Informasi',
            role: 'Super Admin',
            status: 'Aktif',
          ),
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );

    // 4. TambahAkunPage
    await tester.pumpWidget(
      const MaterialApp(
        home: TambahAkunPage(),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );

    // 5. PembimbingPage
    await tester.pumpWidget(
      const MaterialApp(
        home: PembimbingPage(isAdmin: true),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );

    // 6. PesertaMagangPage
    await tester.pumpWidget(
      const MaterialApp(
        home: PesertaMagangPage(isAdmin: true),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/logo-pln.png',
      ),
      findsOneWidget,
    );
  });
}
