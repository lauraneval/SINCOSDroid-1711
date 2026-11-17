import 'akun.dart';

// Model data Portal Peserta (bentuk JSON dari Api\Concerns\FormatsMonitoringData di backend).

class KonfigurasiKantor {
  final String nama;
  final double latitude;
  final double longitude;
  final int radiusMeter;
  final String jamMulai;
  final String jamSelesai;
  final int toleransiMenit;
  final bool wajibSelfie;
  final String hariKerja;

  KonfigurasiKantor({
    required this.nama,
    required this.latitude,
    required this.longitude,
    required this.radiusMeter,
    required this.jamMulai,
    required this.jamSelesai,
    required this.toleransiMenit,
    required this.wajibSelfie,
    required this.hariKerja,
  });

  /// Batas tepat waktu, mis. "08:15".
  String get batasTerlambat {
    final p = jamMulai.split(':');
    final total = (int.tryParse(p.first) ?? 8) * 60 + (int.tryParse(p.length > 1 ? p[1] : '0') ?? 0) + toleransiMenit;
    return '${(total ~/ 60).toString().padLeft(2, '0')}:${(total % 60).toString().padLeft(2, '0')}';
  }

  factory KonfigurasiKantor.fromJson(Map<String, dynamic> j) => KonfigurasiKantor(
        nama: j['name'] as String? ?? 'PLTU Adipala',
        latitude: parseAngka(j['latitude']) ?? -7.6808102,
        longitude: parseAngka(j['longitude']) ?? 109.1366922,
        radiusMeter: (j['radius_meters'] as num?)?.toInt() ?? 150,
        jamMulai: j['work_start_time'] as String? ?? '08:00',
        jamSelesai: j['work_end_time'] as String? ?? '16:00',
        toleransiMenit: (j['late_tolerance_minutes'] as num?)?.toInt() ?? 15,
        wajibSelfie: j['require_selfie'] as bool? ?? false,
        hariKerja: j['work_days'] as String? ?? 'Senin,Selasa,Rabu,Kamis,Jumat',
      );
}

class Absensi {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final DateTime? tanggal;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final String status;
  final String statusLabel;
  final int menitTerlambat;
  final int totalMenitKerja;
  final double? jarakMasuk;
  final String? selfieMasukUrl;
  final String? selfiePulangUrl;
  final String? catatan;

  Absensi({
    this.pemilik,
    required this.id,
    this.tanggal,
    this.checkInAt,
    this.checkOutAt,
    required this.status,
    required this.statusLabel,
    this.menitTerlambat = 0,
    this.totalMenitKerja = 0,
    this.jarakMasuk,
    this.selfieMasukUrl,
    this.selfiePulangUrl,
    this.catatan,
  });

  bool get terlambat => menitTerlambat > 0;

  /// "8 jam 5 menit"
  String get totalKerja => '${totalMenitKerja ~/ 60} jam ${totalMenitKerja % 60} menit';

  static Absensi? dari(dynamic j) => j is Map<String, dynamic> ? Absensi.fromJson(j) : null;

  factory Absensi.fromJson(Map<String, dynamic> j) => Absensi(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        tanggal: parseTanggal(j['date']),
        checkInAt: parseWaktu(j['check_in_at']),
        checkOutAt: parseWaktu(j['check_out_at']),
        status: j['check_in_status'] as String? ?? '',
        statusLabel: j['check_in_status_label'] as String? ?? '',
        menitTerlambat: (j['late_minutes'] as num?)?.toInt() ?? 0,
        totalMenitKerja: (j['total_work_minutes'] as num?)?.toInt() ?? 0,
        jarakMasuk: parseAngka(j['distance_in_meters']),
        selfieMasukUrl: j['selfie_in_url'] as String?,
        selfiePulangUrl: j['selfie_out_url'] as String?,
        catatan: j['notes'] as String?,
      );
}

class AbsensiHariIni {
  final DateTime tanggal;
  final Absensi? absensi;
  final bool bisaCheckIn;
  final bool bisaCheckOut;
  final KonfigurasiKantor kantor;

  /// Masa magang selesai (alumni) → presensi dikunci.
  final bool alumni;
  final String? statusMagang;

  /// Sedang cuti/izin yang disetujui hari ini → presensi tidak diperlukan.
  final bool sedangCuti;
  final Cuti? cutiAktif;

  AbsensiHariIni({
    required this.tanggal,
    this.absensi,
    required this.bisaCheckIn,
    required this.bisaCheckOut,
    required this.kantor,
    this.alumni = false,
    this.statusMagang,
    this.sedangCuti = false,
    this.cutiAktif,
  });

  factory AbsensiHariIni.fromJson(Map<String, dynamic> j) => AbsensiHariIni(
        tanggal: parseTanggal(j['today']) ?? DateTime.now(),
        absensi: Absensi.dari(j['attendance']),
        bisaCheckIn: j['can_check_in'] as bool? ?? false,
        bisaCheckOut: j['can_check_out'] as bool? ?? false,
        kantor: KonfigurasiKantor.fromJson(j['company'] as Map<String, dynamic>),
        alumni: j['is_alumni'] as bool? ?? false,
        statusMagang: j['status_magang_label'] as String?,
        sedangCuti: j['on_leave'] as bool? ?? false,
        cutiAktif: Cuti.dari(j['active_leave']),
      );
}

class KoreksiAbsensi {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final DateTime? tanggal;
  final String jenis;
  final String jenisLabel;
  final String? jamMasuk;
  final String? jamPulang;
  final String alasan;
  final String? lampiranUrl;
  final String status;
  final String statusLabel;
  final String? catatanReview;
  final DateTime? dibuat;

  KoreksiAbsensi({
    this.pemilik,
    required this.id,
    this.tanggal,
    required this.jenis,
    required this.jenisLabel,
    this.jamMasuk,
    this.jamPulang,
    required this.alasan,
    this.lampiranUrl,
    required this.status,
    required this.statusLabel,
    this.catatanReview,
    this.dibuat,
  });

  factory KoreksiAbsensi.fromJson(Map<String, dynamic> j) => KoreksiAbsensi(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        tanggal: parseTanggal(j['date']),
        jenis: j['type'] as String? ?? '',
        jenisLabel: j['type_label'] as String? ?? '',
        jamMasuk: j['requested_check_in'] as String?,
        jamPulang: j['requested_check_out'] as String?,
        alasan: j['reason'] as String? ?? '',
        lampiranUrl: j['attachment_url'] as String?,
        status: j['status'] as String? ?? '',
        statusLabel: j['status_label'] as String? ?? '',
        catatanReview: j['review_note'] as String?,
        dibuat: parseWaktu(j['created_at']),
      );
}

class KomentarLogbook {
  final String komentar;
  final String penulis;
  final DateTime? waktu;

  KomentarLogbook({required this.komentar, required this.penulis, this.waktu});
}

class Logbook {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final DateTime? tanggal;
  final String judul;
  final String? jamMulai;
  final String? jamSelesai;
  final String aktivitas;
  final String? hasil;
  final String? kendala;
  final String? solusi;
  final String? rencana;
  final String? lampiranUrl;
  final String? lampiranNama;
  final String status;
  final String statusLabel;
  final bool bisaDiubah;
  final DateTime? dikirimAt;
  final String? catatanReview;
  final UserRingkas? reviewer;
  final List<KomentarLogbook> komentar;

  Logbook({
    this.pemilik,
    required this.id,
    this.tanggal,
    required this.judul,
    this.jamMulai,
    this.jamSelesai,
    required this.aktivitas,
    this.hasil,
    this.kendala,
    this.solusi,
    this.rencana,
    this.lampiranUrl,
    this.lampiranNama,
    required this.status,
    required this.statusLabel,
    required this.bisaDiubah,
    this.dikirimAt,
    this.catatanReview,
    this.reviewer,
    this.komentar = const [],
  });

  String get jamKerja => jamMulai != null && jamSelesai != null ? '$jamMulai - $jamSelesai' : '-';

  static Logbook? dari(dynamic j) => j is Map<String, dynamic> ? Logbook.fromJson(j) : null;

  factory Logbook.fromJson(Map<String, dynamic> j) => Logbook(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        tanggal: parseTanggal(j['date']),
        judul: j['title'] as String? ?? '',
        jamMulai: j['start_time'] as String?,
        jamSelesai: j['end_time'] as String?,
        aktivitas: j['activity'] as String? ?? '',
        hasil: j['result'] as String?,
        kendala: j['obstacle'] as String?,
        solusi: j['solution'] as String?,
        rencana: j['next_plan'] as String?,
        lampiranUrl: j['attachment_url'] as String?,
        lampiranNama: j['attachment_name'] as String?,
        status: j['status'] as String? ?? 'draft',
        statusLabel: j['status_label'] as String? ?? '',
        bisaDiubah: j['can_edit'] as bool? ?? false,
        dikirimAt: parseWaktu(j['submitted_at']),
        catatanReview: j['review_note'] as String?,
        reviewer: UserRingkas.dari(j['reviewer']),
        komentar: ((j['comments'] as List?) ?? [])
            .map((c) => KomentarLogbook(
                  komentar: c['comment'] as String? ?? '',
                  penulis: (c['author'] as Map?)?['nama_lengkap'] as String? ?? '-',
                  waktu: parseWaktu(c['created_at']),
                ))
            .toList(),
      );
}

class LogbookPreset {
  final DateTime? tanggal;
  final bool dariAbsensi;
  final Absensi? absensi;
  final String jamMulai;
  final String jamSelesai;
  final Logbook? existing;

  LogbookPreset({this.tanggal, required this.dariAbsensi, this.absensi, required this.jamMulai, required this.jamSelesai, this.existing});

  factory LogbookPreset.fromJson(Map<String, dynamic> j) => LogbookPreset(
        tanggal: parseTanggal(j['date']),
        dariAbsensi: j['from_attendance'] as bool? ?? false,
        absensi: Absensi.dari(j['attendance']),
        jamMulai: j['start_time'] as String? ?? '08:00',
        jamSelesai: j['end_time'] as String? ?? '16:00',
        existing: Logbook.dari(j['existing']),
      );
}

class Cuti {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final String jenis;
  final String jenisLabel;
  final DateTime? mulai;
  final DateTime? selesai;
  final int hari;
  final String alasan;
  final String? kontakDarurat;
  final String? lampiranUrl;
  final String status;
  final String statusLabel;
  final bool bisaDibatalkan;
  final String? catatanReview;
  final UserRingkas? reviewer;
  final DateTime? diajukan;

  Cuti({
    this.pemilik,
    required this.id,
    required this.jenis,
    required this.jenisLabel,
    this.mulai,
    this.selesai,
    this.hari = 1,
    required this.alasan,
    this.kontakDarurat,
    this.lampiranUrl,
    required this.status,
    required this.statusLabel,
    required this.bisaDibatalkan,
    this.catatanReview,
    this.reviewer,
    this.diajukan,
  });

  static Cuti? dari(dynamic j) => j is Map<String, dynamic> ? Cuti.fromJson(j) : null;

  factory Cuti.fromJson(Map<String, dynamic> j) => Cuti(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        jenis: j['type'] as String? ?? '',
        jenisLabel: j['type_label'] as String? ?? '',
        mulai: parseTanggal(j['start_date']),
        selesai: parseTanggal(j['end_date']),
        hari: (j['days'] as num?)?.toInt() ?? 1,
        alasan: j['reason'] as String? ?? '',
        kontakDarurat: j['emergency_contact'] as String?,
        lampiranUrl: j['attachment_url'] as String?,
        status: j['status'] as String? ?? '',
        statusLabel: j['status_label'] as String? ?? '',
        bisaDibatalkan: j['can_cancel'] as bool? ?? false,
        catatanReview: j['review_note'] as String?,
        reviewer: UserRingkas.dari(j['reviewer']),
        diajukan: parseWaktu(j['submitted_at']),
      );
}

class BalasanAduan {
  final int id;
  final String pesan;
  final bool milikSaya;
  final bool catatanInternal;
  final String penulis;
  final String? rolePenulis;
  final DateTime? waktu;

  BalasanAduan({
    required this.id,
    required this.pesan,
    required this.milikSaya,
    this.catatanInternal = false,
    required this.penulis,
    this.rolePenulis,
    this.waktu,
  });

  factory BalasanAduan.fromJson(Map<String, dynamic> j) => BalasanAduan(
        id: j['id'] as int,
        pesan: j['message'] as String? ?? '',
        milikSaya: j['is_mine'] as bool? ?? false,
        catatanInternal: j['is_internal_note'] as bool? ?? false,
        penulis: (j['author'] as Map?)?['nama_lengkap'] as String? ?? 'Petugas',
        rolePenulis: (j['author'] as Map?)?['role'] as String?,
        waktu: parseWaktu(j['created_at']),
      );
}

class Aduan {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final int? mahasiswaId;
  final String nomor;
  final String judul;
  final String kategori;
  final String kategoriLabel;
  final String deskripsi;
  final String prioritas;
  final String prioritasLabel;
  final String kerahasiaan;
  final String kerahasiaanLabel;
  final String? lampiranUrl;
  final String status;
  final String statusLabel;
  final bool bisaDibalas;
  final DateTime? diajukan;
  final List<BalasanAduan> balasan;

  Aduan({
    this.pemilik,
    required this.id,
    this.mahasiswaId,
    required this.nomor,
    required this.judul,
    required this.kategori,
    required this.kategoriLabel,
    required this.deskripsi,
    required this.prioritas,
    required this.prioritasLabel,
    required this.kerahasiaan,
    required this.kerahasiaanLabel,
    this.lampiranUrl,
    required this.status,
    required this.statusLabel,
    required this.bisaDibalas,
    this.diajukan,
    this.balasan = const [],
  });

  factory Aduan.fromJson(Map<String, dynamic> j) => Aduan(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        mahasiswaId: j['mahasiswa_id'] as int?,
        nomor: j['number'] as String? ?? '',
        judul: j['title'] as String? ?? '',
        kategori: j['category'] as String? ?? '',
        kategoriLabel: j['category_label'] as String? ?? '',
        deskripsi: j['description'] as String? ?? '',
        prioritas: j['priority'] as String? ?? 'medium',
        prioritasLabel: j['priority_label'] as String? ?? '',
        kerahasiaan: j['confidentiality'] as String? ?? '',
        kerahasiaanLabel: j['confidentiality_label'] as String? ?? '',
        lampiranUrl: j['attachment_url'] as String?,
        status: j['status'] as String? ?? '',
        statusLabel: j['status_label'] as String? ?? '',
        bisaDibalas: j['can_reply'] as bool? ?? false,
        diajukan: parseWaktu(j['submitted_at']),
        balasan: ((j['responses'] as List?) ?? []).map((r) => BalasanAduan.fromJson(r as Map<String, dynamic>)).toList(),
      );
}

class DetailNilai {
  final String kriteria;
  final double nilai;
  final double? maksimal;
  final int? bobot;
  final String? catatan;

  DetailNilai({required this.kriteria, required this.nilai, this.maksimal, this.bobot, this.catatan});
}

class Evaluasi {
  /// Mahasiswa pemilik data (hanya terisi di portal pembimbing/admin).
  final MhsRingkas? pemilik;

  final int id;
  final DateTime? tanggal;
  final double totalNilai;
  final String? catatan;
  final String? catatanInternal;
  final String status;
  final UserRingkas? evaluator;
  final List<DetailNilai> detail;

  /// Grade (A–D) & predikat (Sangat Baik/Baik/Cukup/Kurang) dari server; fallback dihitung lokal.
  final String grade;
  final String predikatTeks;

  Evaluasi({
    this.pemilik,
    required this.id,
    this.tanggal,
    required this.totalNilai,
    this.catatan,
    this.catatanInternal,
    required this.status,
    this.evaluator,
    this.detail = const [],
    String? grade,
    String? predikatTeks,
  })  : grade = grade ?? predikat(totalNilai),
        predikatTeks = predikatTeks ?? keterangan(totalNilai);

  /// Grade dari nilai 0–100 (sama dengan DailyEvaluation::grade di web).
  static String predikat(double nilai) {
    if (nilai >= 85) return 'A';
    if (nilai >= 75) return 'B';
    if (nilai >= 60) return 'C';
    return 'D';
  }

  /// Predikat teks (sama dengan DailyEvaluation::predicate di web).
  static String keterangan(double nilai) {
    if (nilai >= 85) return 'Sangat Baik';
    if (nilai >= 75) return 'Baik';
    if (nilai >= 60) return 'Cukup';
    return 'Kurang';
  }

  static Evaluasi? dari(dynamic j) => j is Map<String, dynamic> ? Evaluasi.fromJson(j) : null;

  factory Evaluasi.fromJson(Map<String, dynamic> j) => Evaluasi(
        pemilik: MhsRingkas.dari(j['mahasiswa']),
        id: j['id'] as int,
        tanggal: parseTanggal(j['date']),
        totalNilai: parseAngka(j['total_score']) ?? 0,
        catatan: j['participant_note'] as String?,
        catatanInternal: j['internal_note'] as String?,
        status: j['status'] as String? ?? '',
        evaluator: UserRingkas.dari(j['evaluator']),
        grade: j['grade'] as String?,
        predikatTeks: j['predicate'] as String?,
        detail: ((j['details'] as List?) ?? [])
            .map((d) => DetailNilai(
                  kriteria: d['criterion'] as String? ?? '-',
                  nilai: parseAngka(d['score']) ?? 0,
                  maksimal: parseAngka(d['maximum_score']),
                  bobot: (d['weight'] as num?)?.toInt(),
                  catatan: d['notes'] as String?,
                ))
            .toList(),
      );
}

class Informasi {
  final int id;
  final String judul;
  final String kategori;
  final String kategoriLabel;
  final String konten;
  final String? lampiranUrl;
  final bool terbit;
  final DateTime? terbitAt;

  Informasi({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.kategoriLabel,
    required this.konten,
    this.lampiranUrl,
    this.terbit = true,
    this.terbitAt,
  });

  factory Informasi.fromJson(Map<String, dynamic> j) => Informasi(
        id: j['id'] as int,
        judul: j['title'] as String? ?? '',
        kategori: j['category'] as String? ?? 'general',
        kategoriLabel: j['category_label'] as String? ?? 'Umum',
        konten: j['content'] as String? ?? '',
        lampiranUrl: j['attachment_url'] as String?,
        terbit: j['is_published'] as bool? ?? true,
        terbitAt: parseWaktu(j['published_at']),
      );
}

class Notifikasi {
  final int id;

  /// success | info | warning | danger
  final String type;
  final String judul;
  final String pesan;

  /// Halaman tujuan: absensi, logbook, aduan, cuti, nilai, informasi, profil, dashboard (atau null).
  final String? target;
  final bool dibaca;
  final DateTime? waktu;

  Notifikasi({required this.id, required this.type, required this.judul, required this.pesan, this.target, required this.dibaca, this.waktu});

  Notifikasi sudahDibaca() => Notifikasi(id: id, type: type, judul: judul, pesan: pesan, target: target, dibaca: true, waktu: waktu);

  factory Notifikasi.fromJson(Map<String, dynamic> j) => Notifikasi(
        id: j['id'] as int,
        type: j['type'] as String? ?? 'info',
        judul: j['title'] as String? ?? '',
        pesan: j['message'] as String? ?? '',
        target: j['target'] as String?,
        dibaca: j['is_read'] as bool? ?? false,
        waktu: parseWaktu(j['created_at']),
      );
}

class RingkasanPeserta {
  final int totalHadir;
  final int totalTerlambat;
  final int totalIzin;
  final int totalLogbook;
  final int logbookDisetujui;
  final int logbookRevisi;
  final int aduanAktif;
  final double rataRataNilai;

  RingkasanPeserta({
    required this.totalHadir,
    required this.totalTerlambat,
    required this.totalIzin,
    required this.totalLogbook,
    required this.logbookDisetujui,
    required this.logbookRevisi,
    required this.aduanAktif,
    required this.rataRataNilai,
  });

  factory RingkasanPeserta.fromJson(Map<String, dynamic> j) => RingkasanPeserta(
        totalHadir: (j['total_hadir'] as num?)?.toInt() ?? 0,
        totalTerlambat: (j['total_terlambat'] as num?)?.toInt() ?? 0,
        totalIzin: (j['total_izin'] as num?)?.toInt() ?? 0,
        totalLogbook: (j['total_logbook'] as num?)?.toInt() ?? 0,
        logbookDisetujui: (j['logbook_disetujui'] as num?)?.toInt() ?? 0,
        logbookRevisi: (j['logbook_revisi'] as num?)?.toInt() ?? 0,
        aduanAktif: (j['aduan_aktif'] as num?)?.toInt() ?? 0,
        rataRataNilai: parseAngka(j['rata_rata_nilai']) ?? 0,
      );
}

class DashboardPeserta {
  final Mahasiswa? mahasiswa;
  final Absensi? absensiHariIni;
  final Logbook? logbookHariIni;
  final Cuti? cutiAktif;
  final RingkasanPeserta ringkasan;
  final Evaluasi? evaluasiTerakhir;
  final List<Notifikasi> notifikasi;
  final int notifikasiBelumDibaca;
  final List<Informasi> pengumuman;
  final KonfigurasiKantor kantor;
  final bool alumni;
  final String? statusMagang;

  DashboardPeserta({
    this.mahasiswa,
    this.absensiHariIni,
    this.logbookHariIni,
    this.cutiAktif,
    required this.ringkasan,
    this.evaluasiTerakhir,
    this.notifikasi = const [],
    this.notifikasiBelumDibaca = 0,
    this.pengumuman = const [],
    required this.kantor,
    this.alumni = false,
    this.statusMagang,
  });

  factory DashboardPeserta.fromJson(Map<String, dynamic> j) => DashboardPeserta(
        mahasiswa: j['mahasiswa'] is Map<String, dynamic> ? Mahasiswa.fromJson(j['mahasiswa'] as Map<String, dynamic>) : null,
        absensiHariIni: Absensi.dari(j['attendance_today']),
        logbookHariIni: Logbook.dari(j['logbook_today']),
        cutiAktif: Cuti.dari(j['active_leave']),
        ringkasan: RingkasanPeserta.fromJson(j['summary'] as Map<String, dynamic>),
        evaluasiTerakhir: Evaluasi.dari(j['latest_evaluation']),
        notifikasi: ((j['notifications'] as List?) ?? []).map((n) => Notifikasi.fromJson(n as Map<String, dynamic>)).toList(),
        notifikasiBelumDibaca: (j['unread_notifications'] as num?)?.toInt() ?? 0,
        pengumuman: ((j['announcements'] as List?) ?? []).map((n) => Informasi.fromJson(n as Map<String, dynamic>)).toList(),
        kantor: KonfigurasiKantor.fromJson(j['company'] as Map<String, dynamic>),
        alumni: j['is_alumni'] as bool? ?? false,
        statusMagang: j['status_magang_label'] as String?,
      );
}

class InfoPerusahaan {
  final KonfigurasiKantor kantor;
  final String? deskripsi;
  final String? industri;
  final String? alamat;
  final String? telepon;
  final String? email;
  final String? website;
  final String? instagram;
  final String? youtube;
  final String? facebook;
  final Penempatan? penempatan;
  final List<Informasi> informasi;

  InfoPerusahaan({
    required this.kantor,
    this.deskripsi,
    this.industri,
    this.alamat,
    this.telepon,
    this.email,
    this.website,
    this.instagram,
    this.youtube,
    this.facebook,
    this.penempatan,
    this.informasi = const [],
  });

  factory InfoPerusahaan.fromJson(Map<String, dynamic> j) {
    final c = j['company'] as Map<String, dynamic>;
    return InfoPerusahaan(
      kantor: KonfigurasiKantor.fromJson(c),
      deskripsi: c['description'] as String?,
      industri: c['industry'] as String?,
      alamat: c['address'] as String?,
      telepon: c['phone'] as String?,
      email: c['email'] as String?,
      website: c['website'] as String?,
      instagram: c['instagram_url'] as String?,
      youtube: c['youtube_url'] as String?,
      facebook: c['facebook_url'] as String?,
      penempatan: j['penempatan'] is Map<String, dynamic> ? Penempatan.fromJson(j['penempatan'] as Map<String, dynamic>) : null,
      informasi: ((j['informations'] as List?) ?? []).map((n) => Informasi.fromJson(n as Map<String, dynamic>)).toList(),
    );
  }
}

class FaqItem {
  final int id;
  final String pertanyaan;
  final String kategori;
  String? jawaban;

  FaqItem({required this.id, required this.pertanyaan, required this.kategori, this.jawaban});
}

/// Pilihan form dari GET /peserta/referensi.
class ReferensiPeserta {
  final List<Opsi> jenisCuti;
  final List<Opsi> kategoriAduan;
  final List<Opsi> prioritasAduan;
  final List<Opsi> kerahasiaanAduan;
  final List<Opsi> jenisKoreksi;

  ReferensiPeserta({
    required this.jenisCuti,
    required this.kategoriAduan,
    required this.prioritasAduan,
    required this.kerahasiaanAduan,
    required this.jenisKoreksi,
  });

  static List<Opsi> _opsi(dynamic list) =>
      ((list as List?) ?? []).map((o) => Opsi(o['value'] as String, o['label'] as String)).toList();

  factory ReferensiPeserta.fromJson(Map<String, dynamic> j) => ReferensiPeserta(
        jenisCuti: _opsi(j['leave_types']),
        kategoriAduan: _opsi(j['complaint_categories']),
        prioritasAduan: _opsi(j['complaint_priorities']),
        kerahasiaanAduan: _opsi(j['complaint_confidentiality']),
        jenisKoreksi: _opsi(j['correction_types']),
      );
}

/// Ringkasan mahasiswa pada data presensi/logbook/cuti/aduan/nilai di portal pembimbing & admin.
class MhsRingkas {
  final int id;
  final String nim;
  final String nama;
  final String? universitas;

  MhsRingkas({required this.id, required this.nim, required this.nama, this.universitas});

  static MhsRingkas? dari(dynamic j) => j is Map<String, dynamic> && j.containsKey('nim')
      ? MhsRingkas(id: j['id'] as int, nim: j['nim'] as String? ?? '', nama: j['nama_lengkap'] as String? ?? '', universitas: j['universitas'] as String?)
      : null;
}
