DateTime? parseWaktu(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

/// Parses a `Y-m-d` date from the API into a local [DateTime] without time.
DateTime? parseTanggal(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

double? parseAngka(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

/// The signed-in account (any role). [roleKey] is one of
/// `peserta`, `admin`, `superadmin` or `pembimbing`.
class Akun {
  final int id;
  final String nama;
  final String username;
  final String email;
  final String? phone;
  final String role;
  final String roleKey;
  final String? divisi;
  final DateTime? lastLoginAt;

  /// Only set for participants.
  final Mahasiswa? mahasiswa;

  Akun({
    required this.id,
    required this.nama,
    required this.username,
    required this.email,
    this.phone,
    required this.role,
    required this.roleKey,
    this.divisi,
    this.lastLoginAt,
    this.mahasiswa,
  });

  bool get isPeserta => roleKey == 'peserta';

  String get inisial {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return '?';
    return (bagian.first[0] + (bagian.length > 1 ? bagian[1][0] : ''))
        .toUpperCase();
  }

  factory Akun.fromJson(
    Map<String, dynamic> user,
    Map<String, dynamic>? mahasiswa,
  ) {
    return Akun(
      id: user['id'] as int,
      nama: user['nama_lengkap'] as String? ?? '',
      username: user['username'] as String? ?? '',
      email: user['email'] as String? ?? '',
      phone: user['phone'] as String?,
      role: user['role'] as String? ?? '',
      roleKey: user['role_key'] as String? ?? '',
      divisi: user['divisi'] as String?,
      lastLoginAt: parseWaktu(user['last_login_at']),
      mahasiswa: mahasiswa != null ? Mahasiswa.fromJson(mahasiswa) : null,
    );
  }
}

class Penempatan {
  final String? divisi;
  final String? namaPembimbing;
  final DateTime? tanggalMulai;
  final DateTime? tanggalSelesai;
  final String? status;

  Penempatan({
    this.divisi,
    this.namaPembimbing,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.status,
  });

  factory Penempatan.fromJson(Map<String, dynamic> json) => Penempatan(
    divisi: json['divisi'] as String?,
    namaPembimbing: json['nama_pembimbing'] as String?,
    tanggalMulai: parseTanggal(json['tanggal_mulai']),
    tanggalSelesai: parseTanggal(json['tanggal_selesai']),
    status: json['status'] as String?,
  );
}

class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final String? jenisKelamin;
  final String? email;
  final String? noTelepon;
  final String? kontakDaruratNama;
  final String? kontakDaruratTelepon;
  final String? universitas;
  final String? jurusan;
  final Penempatan? penempatan;

  /// The internship period has ended (alumni): archives are read-only and
  /// new submissions are locked.
  final bool alumni;
  final String? statusMagang;

  Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    this.jenisKelamin,
    this.email,
    this.noTelepon,
    this.kontakDaruratNama,
    this.kontakDaruratTelepon,
    this.universitas,
    this.jurusan,
    this.penempatan,
    this.alumni = false,
    this.statusMagang,
  });

  /// `Name (0812...)`, matching the auto-filled emergency contact on the web.
  String? get kontakDarurat => (kontakDaruratTelepon ?? '').isEmpty
      ? null
      : '${kontakDaruratNama ?? ''} ($kontakDaruratTelepon)'.trim();

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: json['id'] as int,
    nim: json['nim'] as String? ?? '',
    nama: json['nama_lengkap'] as String? ?? '',
    jenisKelamin: json['jenis_kelamin'] as String?,
    email: json['email'] as String?,
    noTelepon: json['no_telepon'] as String?,
    kontakDaruratNama: json['emergency_contact_name'] as String?,
    kontakDaruratTelepon: json['emergency_contact_phone'] as String?,
    universitas: json['universitas'] as String?,
    jurusan: json['jurusan'] as String?,
    penempatan: json['penempatan'] is Map<String, dynamic>
        ? Penempatan.fromJson(json['penempatan'] as Map<String, dynamic>)
        : null,
    alumni: json['is_alumni'] as bool? ?? false,
    statusMagang: json['status_magang_label'] as String?,
  );
}

/// Compact user summary (reviewer, comment author, evaluator).
class UserRingkas {
  final int id;
  final String nama;
  final String? role;

  UserRingkas({required this.id, required this.nama, this.role});

  static UserRingkas? dari(dynamic json) => json is Map<String, dynamic>
      ? UserRingkas(
          id: json['id'] as int,
          nama: json['nama_lengkap'] as String? ?? '-',
          role: json['role'] as String?,
        )
      : null;
}

/// Dropdown option from the API (value and label).
class Opsi {
  final String value;
  final String label;

  const Opsi(this.value, this.label);
}
