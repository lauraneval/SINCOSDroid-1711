import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'chatbot_faq_widgets.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';

class ChatbotFaqPage extends StatefulWidget {
  const ChatbotFaqPage({super.key});

  @override
  State<ChatbotFaqPage> createState() => _ChatbotFaqPageState();
}

class _ChatbotFaqPageState extends State<ChatbotFaqPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedTabIndex = 0; // 0: FAQ list, 1: interaction log
  final _searchCtrl = TextEditingController();
  String _selectedRole = 'Semua Hak Akses Role';
  String _selectedStatus = 'Semua Status';

  final List<String> _listRole = [
    'Semua Hak Akses Role',
    'Guest & Student',
    'Hanya Guest',
    'Hanya Student',
  ];

  final List<String> _listStatus = ['Semua Status', 'Aktif', 'Nonaktif'];

  // Access labels in the mobile form mapped to the web's role_access values.
  static const Map<String, String> _role = {
    'Guest & Student': 'all',
    'Hanya Guest': 'guest',
    'Hanya Student': 'student',
  };

  final List<Map<String, dynamic>> _dataFaq = [];
  final List<LogChatbot> _logs = [];
  int _totalLog = 0;
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Map<String, dynamic> _baris(Faq f) => {
    'id': f.id,
    'kode': f.kode,
    'pertanyaan': f.pertanyaan,
    'jawaban': f.jawaban,
    'kategori': f.kategori,
    'role': _role.entries
        .firstWhere(
          (e) => e.value == f.roleAccess,
          orElse: () => const MapEntry('Guest & Student', 'all'),
        )
        .key,
    'klik': f.klik,
    'status': f.aktif ? 'Aktif' : 'Nonaktif',
    'urutan': f.urutan,
  };

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final hasil = await Future.wait([
        AdminService.faq(),
        AdminService.logChatbot(),
      ]);
      if (!mounted) return;
      final faq = hasil[0] as Halaman<Faq>;
      final log = hasil[1] as Halaman<LogChatbot>;
      setState(() {
        _dataFaq
          ..clear()
          ..addAll(faq.items.map(_baris));
        _meta = faq.meta;
        _logs
          ..clear()
          ..addAll(log.items);
        _totalLog = log.total;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() => AdminUi.keluar(context);

  List<Map<String, dynamic>> get _filteredFaq {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataFaq.where((item) {
      final matchesSearch =
          q.isEmpty ||
          item['kode'].toString().toLowerCase().contains(q) ||
          item['pertanyaan'].toString().toLowerCase().contains(q) ||
          item['jawaban'].toString().toLowerCase().contains(q);
      final matchesRole =
          _selectedRole == 'Semua Hak Akses Role' ||
          item['role'] == _selectedRole;
      final matchesStatus =
          _selectedStatus == 'Semua Status' ||
          item['status'] == _selectedStatus;
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();
  }

  Future<bool> _simpanFaq(
    Map<String, dynamic> data, {
    Map<String, dynamic>? lama,
  }) async {
    final ok = await AdminUi.jalankan(context, () async {
      final (_, msg) = await AdminService.simpanFaq(
        id: lama?['id'] as int?,
        kode: data['kode'],
        pertanyaan: data['pertanyaan'],
        jawaban: data['jawaban'],
        kategori: data['kategori'] ?? 'Umum',
        roleAccess: _role[data['role']] ?? 'all',
        urutan: lama?['urutan'] as int?,
        aktif: data['status'] == 'Aktif',
      );
      return msg;
    });
    if (ok) _muat();
    return ok;
  }

  void _bukaModalTambahFaq() {
    // Next code, e.g. FAQ-11.
    final nomor = _dataFaq
        .map(
          (f) => int.tryParse(
            RegExp(r'(\d+)$').firstMatch('${f['kode']}')?.group(1) ?? '',
          ),
        )
        .whereType<int>()
        .fold<int>(0, (m, n) => n > m ? n : m);
    ChatbotFaqWidgets.showFaqFormModal(
      context: context,
      item: null,
      onSave: (newItem) {
        if (newItem['kode'] == 'FAQ-11' && nomor >= 11) {
          newItem['kode'] = 'FAQ-${(nomor + 1).toString().padLeft(2, '0')}';
        }
        return _simpanFaq(newItem);
      },
    );
  }

  void _bukaModalEditFaq(Map<String, dynamic> item) {
    ChatbotFaqWidgets.showFaqFormModal(
      context: context,
      item: item,
      onSave: (updated) => _simpanFaq(updated, lama: item),
    );
  }

  Future<void> _hapusFaq(int index) async {
    final item = _filteredFaq[index];
    final ok = await AdminUi.konfirmasi(
      context,
      judul: 'Hapus Pertanyaan FAQ?',
      isi:
          'Apakah Anda yakin ingin menghapus [${item['kode']}] ${item['pertanyaan']}?',
      tombol: 'Hapus',
    );
    if (!ok || !mounted) return;
    if (await AdminUi.jalankan(
      context,
      () => AdminService.hapusFaq(item['id'] as int),
    )) {
      _muat();
    }
  }

  Future<void> _bersihkanLog() async {
    final ok = await AdminUi.konfirmasi(
      context,
      judul: 'Bersihkan Riwayat?',
      isi: 'Seluruh log interaksi chatbot akan dihapus permanen.',
      tombol: 'Bersihkan',
    );
    if (!ok || !mounted) return;
    if (await AdminUi.jalankan(context, AdminService.bersihkanLog)) _muat();
  }

  int _stat(String kunci) => (_meta[kunci] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFaq;

    // Top 5 FAQs from server statistics, ordered by click count.
    final top5List = ((_meta['top_faq'] as List?) ?? [])
        .map((e) => _baris(Faq.fromJson(e as Map<String, dynamic>)))
        .toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'chatbot',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Kelola Chatbot FAQ & Riwayat Interaksi',
            subtitle:
                'Kelola daftar pertanyaan otomatis (CRUD) dan pantau log riwayat interaksi pengguna',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_memuat && _dataFaq.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataFaq.isEmpty)
                      AdminUi.gagal(_error!, _muat),
                    ChatbotFaqWidgets.buildStatCards(
                      totalFaq: _stat('total_faq'),
                      totalInteraksi: _stat('total_interaksi'),
                      interaksiGuest: _stat('interaksi_guest'),
                      interaksiStudent: _stat('interaksi_student'),
                    ),
                    const SizedBox(height: 16),

                    ChatbotFaqWidgets.buildTop5Card(topItems: top5List),
                    const SizedBox(height: 16),

                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFCBD5E1),
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildTabButton(
                            0,
                            'Daftar FAQ Chatbot',
                            Icons.list_alt_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildTabButton(
                            1,
                            'Log Riwayat Interaksi ($_totalLog)',
                            Icons.history_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedTabIndex == 0) ...[
                      ChatbotFaqWidgets.buildDaftarFaqCard(
                        context: context,
                        items: filtered,
                        searchCtrl: _searchCtrl,
                        selectedRole: _selectedRole,
                        listRole: _listRole,
                        selectedStatus: _selectedStatus,
                        listStatus: _listStatus,
                        onRoleChanged: (v) => setState(
                          () => _selectedRole = v ?? 'Semua Hak Akses Role',
                        ),
                        onStatusChanged: (v) => setState(
                          () => _selectedStatus = v ?? 'Semua Status',
                        ),
                        onFilter: () => setState(() {}),
                        onTambahTap: _bukaModalTambahFaq,
                        onEditTap: _bukaModalEditFaq,
                        onHapusTap: _hapusFaq,
                      ),
                    ] else ...[
                      _buildLogInteraksiCard(),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String title, IconData icon) {
    final isSelected = _selectedTabIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.adminCyan : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected
                    ? AppColors.adminCyan
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected
                        ? AppColors.adminCyan
                        : const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogInteraksiCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Log Riwayat Interaksi Pengguna',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pantau pertanyaan yang diklik oleh pengunjung dan peserta magang.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              if (_logs.isNotEmpty)
                TextButton.icon(
                  onPressed: _bersihkanLog,
                  icon: const Icon(Icons.delete_sweep_outlined, size: 16),
                  label: const Text(
                    'Bersihkan',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.dangerRed,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (_logs.isEmpty)
            AdminUi.kosong('Belum ada riwayat interaksi chatbot.'),
          ..._logs.map((l) {
            final student = l.userType == 'student';
            final w = l.waktu?.toLocal();
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: student
                          ? AppColors.adminCyanLight
                          : const Color(0xFFFEF3C7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      student ? Icons.school_outlined : Icons.person_outline,
                      color: student
                          ? AppColors.adminCyan
                          : const Color(0xFFD97706),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student
                              ? (l.namaUser ?? 'Peserta Magang (Student)')
                              : 'Pengunjung Tamu (Guest)',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Mengklik: ${l.kodeFaq != null ? '[${l.kodeFaq}] ' : ''}${l.pertanyaan}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (w != null)
                    Text(
                      '${w.day.toString().padLeft(2, '0')}/${w.month.toString().padLeft(2, '0')}/${w.year}\n${w.hour.toString().padLeft(2, '0')}:${w.minute.toString().padLeft(2, '0')}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
            );
          }),
          if (_totalLog > _logs.length)
            Text(
              'Menampilkan ${_logs.length} dari $_totalLog interaksi terbaru.',
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
        ],
      ),
    );
  }
}
