import 'akun.dart';
import 'peserta.dart';

// Model Portal Admin & Super Admin (respons /api/admin/* dan /api/superadmin/*).

/// Item dropdown referensi (divisi, jurusan, universitas, pembimbing).
class ItemRef {
  final int id;
  final String nama;
  final bool aktif;

  const ItemRef(this.id, this.nama, {this.aktif = true});

  factory ItemRef.fromJson(Map<String, dynamic> j) =>
      ItemRef(j['id'] as int, j['nama'] as String? ?? '-', aktif: j['is_active'] as bool? ?? true);
}

List<T> daftar<T>(dynamic data, T Function(Map<String, dynamic>) f) =>
    ((data as List?) ?? []).map((e) => f(e as Map<String, dynamic>)).toList();

List<Opsi> daftarOpsi(dynamic data) =>
    daftar(data, (o) => Opsi(o['value'].toString(), o['label'] as String? ?? o['value'].toString()));

/// Pengajuan magang (baris "Data Mahasiswa" admin).
class Pengajuan {
  final int id;
  final Mahasiswa? mahasiswa;
  final int? divisiId;
  final String? divisi;
  final int? pembimbingId;
  final String? namaPembimbing;
  final DateTime? mulai;
  final DateTime? selesai;
  final String status;
  final String? suratPermohonanUrl;
  final String? proposalUrl;
  final String? cvUrl;
  final String? suratBalasanUrl;
  final String? catatanAdmin;
  final String? alasanPenolakan;
  final DateTime? diverifikasiPada;
  final String? diverifikasiOleh;
  final DateTime? dibuat;

  Pengajuan({
    required this.id,
    this.mahasiswa,
    this.divisiId,
    this.divisi,
    this.pembimbingId,
    this.namaPembimbing,
    this.mulai,
    this.selesai,
    required this.status,
    this.suratPermohonanUrl,
    this.proposalUrl,
    this.cvUrl,
    this.suratBalasanUrl,
    this.catatanAdmin,
    this.alasanPenolakan,
    this.diverifikasiPada,
    this.diverifikasiOleh,
    this.dibuat,
  });

  bool get menungguVerifikasi => status == 'Menunggu Verifikasi';
  bool get suratTerkirim => suratBalasanUrl != null;

  factory Pengajuan.fromJson(Map<String, dynamic> j) => Pengajuan(
        id: j['id'] as int,
        mahasiswa: j['mahasiswa'] is Map<String, dynamic> ? Mahasiswa.fromJson(j['mahasiswa'] as Map<String, dynamic>) : null,
        divisiId: j['divisi_id'] as int?,
        divisi: j['divisi'] as String?,
        pembimbingId: j['pembimbing_id'] as int?,
        namaPembimbing: j['nama_pembimbing'] as String?,
        mulai: parseTanggal(j['tanggal_mulai']),
        selesai: parseTanggal(j['tanggal_selesai']),
        status: j['status'] as String? ?? '-',
        suratPermohonanUrl: j['surat_permohonan_url'] as String?,
        proposalUrl: j['proposal_url'] as String?,
        cvUrl: j['cv_url'] as String?,
        suratBalasanUrl: j['surat_balasan_url'] as String?,
        catatanAdmin: j['catatan_admin'] as String?,
        alasanPenolakan: j['alasan_penolakan'] as String?,
        diverifikasiPada: parseWaktu(j['verified_at']),
        diverifikasiOleh: (j['verified_by'] as Map<String, dynamic>?)?['nama_lengkap'] as String?,
        dibuat: parseWaktu(j['created_at']),
      );
}

class DashboardAdmin {
  final Map<String, int> ringkasan;
  final List<(String, int)> chartDivisi;
  final List<(String, int)> chartUniversitas;
  final List<Pengajuan> terbaru;

  DashboardAdmin({required this.ringkasan, required this.chartDivisi, required this.chartUniversitas, required this.terbaru});

  int angka(String kunci) => ringkasan[kunci] ?? 0;
}

class ReferensiAdmin {
  final List<ItemRef> divisi;
  final List<ItemRef> jurusan;
  final List<ItemRef> universitas;
  final List<ItemRef> pembimbing;
  final List<MhsRingkas> mahasiswa;
  final List<String> statusPengajuan;
  final List<Opsi> kategoriInformasi;

  ReferensiAdmin({
    required this.divisi,
    required this.jurusan,
    required this.universitas,
    required this.pembimbing,
    required this.mahasiswa,
    required this.statusPengajuan,
    required this.kategoriInformasi,
  });

  factory ReferensiAdmin.fromJson(Map<String, dynamic> d) => ReferensiAdmin(
        divisi: daftar(d['divisi'], ItemRef.fromJson),
        jurusan: daftar(d['jurusan'], ItemRef.fromJson),
        universitas: daftar(d['universitas'], ItemRef.fromJson),
        pembimbing: daftar(d['pembimbing'], ItemRef.fromJson),
        mahasiswa: daftar(d['mahasiswa'], (m) => MhsRingkas(id: m['id'] as int, nim: m['nim'] as String? ?? '', nama: m['nama_lengkap'] as String? ?? '')),
        statusPengajuan: ((d['status_pengajuan'] ?? d['status_magang']) as List? ?? []).cast<String>(),
        kategoriInformasi: daftarOpsi(d['information_categories']),
      );
}

/// Baris halaman Sertifikat (mahasiswa yang sudah selesai magang).
class SertifikatMhs {
  final Mahasiswa mahasiswa;
  final String? laporanUrl;
  final bool idCardTerverifikasi;
  final String? statusSertifikat;
  final String? sertifikatUrl;
  final DateTime? tanggalTerbit;
  final bool syaratTerpenuhi;

  SertifikatMhs({
    required this.mahasiswa,
    this.laporanUrl,
    required this.idCardTerverifikasi,
    this.statusSertifikat,
    this.sertifikatUrl,
    this.tanggalTerbit,
    required this.syaratTerpenuhi,
  });

  bool get terbit => sertifikatUrl != null;

  factory SertifikatMhs.fromJson(Map<String, dynamic> j) {
    final s = j['sertifikat'] as Map<String, dynamic>?;
    return SertifikatMhs(
      mahasiswa: Mahasiswa.fromJson(j),
      laporanUrl: j['file_laporan_url'] as String?,
      idCardTerverifikasi: j['id_card_verified'] as bool? ?? false,
      statusSertifikat: s?['status'] as String?,
      sertifikatUrl: s?['file_url'] as String?,
      tanggalTerbit: parseTanggal(s?['tanggal_terbit']),
      syaratTerpenuhi: j['syarat_terpenuhi'] as bool? ?? false,
    );
  }
}

class Faq {
  final int id;
  final String kode;
  final String pertanyaan;
  final String jawaban;
  final String kategori;
  final String roleAccess;
  final String? roleLabel;
  final int urutan;
  final bool aktif;
  final int klik;

  Faq({
    required this.id,
    required this.kode,
    required this.pertanyaan,
    required this.jawaban,
    required this.kategori,
    required this.roleAccess,
    this.roleLabel,
    required this.urutan,
    required this.aktif,
    required this.klik,
  });

  factory Faq.fromJson(Map<String, dynamic> j) => Faq(
        id: j['id'] as int,
        kode: j['kode'] as String? ?? '',
        pertanyaan: j['pertanyaan'] as String? ?? '',
        jawaban: j['jawaban'] as String? ?? '',
        kategori: j['kategori'] as String? ?? 'Umum',
        roleAccess: j['role_access'] as String? ?? 'all',
        roleLabel: j['role_label'] as String?,
        urutan: (j['urutan'] as num?)?.toInt() ?? 0,
        aktif: j['is_active'] as bool? ?? true,
        klik: (j['click_count'] as num?)?.toInt() ?? 0,
      );
}

class LogChatbot {
  final int id;
  final String pertanyaan;
  final String? kodeFaq;
  final String? namaUser;
  final String userType;
  final String? ip;
  final DateTime? waktu;

  LogChatbot({required this.id, required this.pertanyaan, this.kodeFaq, this.namaUser, required this.userType, this.ip, this.waktu});

  factory LogChatbot.fromJson(Map<String, dynamic> j) => LogChatbot(
        id: j['id'] as int,
        pertanyaan: j['pertanyaan'] as String? ?? '',
        kodeFaq: j['kode_faq'] as String?,
        namaUser: (j['user'] as Map<String, dynamic>?)?['nama_lengkap'] as String?,
        userType: j['user_type'] as String? ?? 'guest',
        ip: j['ip_address'] as String?,
        waktu: parseWaktu(j['created_at']),
      );
}

/// Akun sistem (kelola akun Super Admin).
class AkunSistem {
  final int id;
  final String nama;
  final String username;
  final String email;
  final String? phone;
  final String role;
  final int? divisiId;
  final String? divisi;
  final int? mahasiswaId;
  final String? namaMahasiswa;
  final bool aktif;
  final DateTime? loginTerakhir;
  final DateTime? dibuat;
  final Map<String, dynamic> raw;

  AkunSistem({
    required this.id,
    required this.nama,
    required this.username,
    required this.email,
    this.phone,
    required this.role,
    this.divisiId,
    this.divisi,
    this.mahasiswaId,
    this.namaMahasiswa,
    required this.aktif,
    this.loginTerakhir,
    this.dibuat,
    this.raw = const {},
  });

  factory AkunSistem.fromJson(Map<String, dynamic> j) => AkunSistem(
        id: j['id'] as int,
        nama: j['nama_lengkap'] as String? ?? '',
        username: j['username'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String?,
        role: j['role'] as String? ?? '',
        divisiId: j['id_divisi'] as int?,
        divisi: j['divisi'] as String?,
        mahasiswaId: j['id_mhs'] as int?,
        namaMahasiswa: (j['mahasiswa'] as Map<String, dynamic>?)?['nama_lengkap'] as String?,
        aktif: j['is_active'] as bool? ?? true,
        loginTerakhir: parseWaktu(j['last_login_at']),
        dibuat: parseWaktu(j['created_at']),
        raw: j,
      );
}

/// Peserta magang versi Super Admin (+ status akun portal).
class PesertaSA {
  final Mahasiswa mahasiswa;
  final int? universitasId;
  final int? jurusanId;
  final int? divisiId;
  final String? usernameAkun;
  final bool punyaAkun;
  final bool akunAktif;
  final Map<String, dynamic> raw;

  PesertaSA({
    required this.mahasiswa,
    this.universitasId,
    this.jurusanId,
    this.divisiId,
    this.usernameAkun,
    required this.punyaAkun,
    required this.akunAktif,
    this.raw = const {},
  });

  factory PesertaSA.fromJson(Map<String, dynamic> j) {
    final akun = j['akun'] as Map<String, dynamic>?;
    return PesertaSA(
      mahasiswa: Mahasiswa.fromJson(j),
      universitasId: j['universitas_id'] as int?,
      jurusanId: j['jurusan_id'] as int?,
      divisiId: j['divisi_id'] as int?,
      usernameAkun: akun?['username'] as String?,
      punyaAkun: akun != null,
      akunAktif: akun?['is_active'] as bool? ?? false,
      raw: j,
    );
  }
}

class PembimbingSA {
  final AkunSistem akun;
  final int totalMahasiswa;
  final int sedangMagang;
  final int akanMagang;
  final int selesaiMagang;
  final List<Pengajuan> bimbingan;

  PembimbingSA({
    required this.akun,
    required this.totalMahasiswa,
    required this.sedangMagang,
    required this.akanMagang,
    required this.selesaiMagang,
    required this.bimbingan,
  });

  factory PembimbingSA.fromJson(Map<String, dynamic> j) => PembimbingSA(
        akun: AkunSistem.fromJson(j),
        totalMahasiswa: (j['total_mahasiswa'] as num?)?.toInt() ?? 0,
        sedangMagang: (j['sedang_magang'] as num?)?.toInt() ?? 0,
        akanMagang: (j['akan_magang'] as num?)?.toInt() ?? 0,
        selesaiMagang: (j['selesai_magang'] as num?)?.toInt() ?? 0,
        bimbingan: daftar(j['bimbingan'], Pengajuan.fromJson),
      );
}

class ProfilAdmin {
  final int id;
  final String nama;
  final String username;
  final String email;
  final String? phone;
  final String role;
  final DateTime? loginTerakhir;

  ProfilAdmin({required this.id, required this.nama, required this.username, required this.email, this.phone, required this.role, this.loginTerakhir});

  factory ProfilAdmin.fromJson(Map<String, dynamic> j) => ProfilAdmin(
        id: j['id'] as int,
        nama: j['nama_lengkap'] as String? ?? '',
        username: j['username'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String?,
        role: j['role'] as String? ?? '',
        loginTerakhir: parseWaktu(j['last_login_at']),
      );
}
