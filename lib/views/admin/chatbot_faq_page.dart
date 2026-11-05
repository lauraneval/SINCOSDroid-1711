import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'chatbot_faq_widgets.dart';
import '../login/login_page.dart';

class ChatbotFaqPage extends StatefulWidget {
  const ChatbotFaqPage({super.key});

  @override
  State<ChatbotFaqPage> createState() => _ChatbotFaqPageState();
}

class _ChatbotFaqPageState extends State<ChatbotFaqPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedTabIndex = 0; // 0: Daftar FAQ, 1: Log Riwayat
  final _searchCtrl = TextEditingController();
  String _selectedRole = 'Semua Hak Akses Role';
  String _selectedStatus = 'Semua Status';

  final List<String> _listRole = [
    'Semua Hak Akses Role',
    'Guest & Student',
    'Hanya Guest',
    'Hanya Student',
  ];

  final List<String> _listStatus = [
    'Semua Status',
    'Aktif',
    'Nonaktif',
  ];

  // 10 Data FAQ Sesuai Image 6 & Image 7
  late List<Map<String, dynamic>> _dataFaq;

  @override
  void initState() {
    super.initState();
    _dataFaq = [
      {
        'kode': 'FAQ-01',
        'pertanyaan': 'Apakah PLTU Adipala menerima mahasiswa magang?',
        'jawaban': 'Ya, PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala menerima mahasiswa perguruan tinggi (D3/D4/S1) maupun siswa SMK untuk melaksanakan program PKL/Magang.',
        'kategori': 'Umum',
        'role': 'Guest & Student',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-02',
        'pertanyaan': 'Apa saja persyaratan untuk mengajukan magang?',
        'jawaban': 'Persyaratan utama pengajuan magang di PLTU Adipala: 1) Surat Permohonan / Pengantar resmi bertandatangan dari pihak Kampus atau Sekolah, 2) Proposal Magang, 3) CV Mahasiswa.',
        'kategori': 'Pendaftaran',
        'role': 'Guest & Student',
        'klik': 1,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-03',
        'pertanyaan': 'Bagaimana prosedur pengajuan magang?',
        'jawaban': 'Prosedur pengajuan magang: 1) Klik tombol "Ajukan Magang Baru" pada halaman portal ini, 2) Lengkapi formulir biodata pribadi dan unggah berkas pendukung, 3) Tunggu proses verifikasi.',
        'kategori': 'Pendaftaran',
        'role': 'Hanya Guest',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-04',
        'pertanyaan': 'Apakah semua jurusan dapat mengikuti magang?',
        'jawaban': 'PLTU Adipala terbuka untuk berbagai disiplin ilmu sesuai dengan kebutuhan divisi, di antaranya: Teknik Mesin, Teknik Elektro, Teknik Informatika, Sistem Informasi, dan Manajemen SDM.',
        'kategori': 'Pendaftaran',
        'role': 'Hanya Guest',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-05',
        'pertanyaan': 'Berapa kuota penerimaan mahasiswa magang?',
        'jawaban': 'Kuota penerimaan peserta magang disesuaikan dengan kapasitas ruang kerja dan rasio ketersediaan Pembimbing Lapangan di setiap divisi penempatan PLTU.',
        'kategori': 'Pendaftaran',
        'role': 'Hanya Guest',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-06',
        'pertanyaan': 'Berapa lama durasi pelaksanaan magang?',
        'jawaban': 'Durasi pelaksanaan magang di PLTU Adipala umumnya berkisar antara 1 bulan hingga 3 bulan (atau disesuaikan dengan ketetapan SKS kurikulum kampus).',
        'kategori': 'Pelaksanaan',
        'role': 'Guest & Student',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-07',
        'pertanyaan': 'Bagaimana cara mengetahui status pengajuan magang?',
        'jawaban': 'Sebagai peserta yang telah memiliki akun, Anda dapat langsung melihat status pengajuan magang pada Dashboard portal peserta ini secara berkala.',
        'kategori': 'Pelaksanaan',
        'role': 'Hanya Student',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-08',
        'pertanyaan': 'Kegiatan apa saja yang dilakukan selama magang?',
        'jawaban': 'Kegiatan magang meliputi: Induction Safety & K3L pembangkit, observasi dan praktik langsung pada sistem operasional atau pemeliharaan unit, serta bimbingan tugas khusus.',
        'kategori': 'Pelaksanaan',
        'role': 'Guest & Student',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-09',
        'pertanyaan': 'Apa saja aturan selama menjalani magang?',
        'jawaban': 'Aturan utama selama magang di PLTU Adipala: 1) Wajib melakukan presensi kehadiran tepat waktu via portal, 2) Mengisi logbook kegiatan harian, 3) Mematuhi SOP K3 dan APD.',
        'kategori': 'Aturan',
        'role': 'Hanya Student',
        'klik': 0,
        'status': 'Aktif',
      },
      {
        'kode': 'FAQ-10',
        'pertanyaan': 'Bagaimana cara menghubungi admin magang?',
        'jawaban': 'Anda dapat menghubungi tim Administrator Magang PLTU Adipala melalui Bagian SDM & Humas PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala.',
        'kategori': 'Kontak',
        'role': 'Guest & Student',
        'klik': 0,
        'status': 'Aktif',
      },
    ];
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredFaq {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataFaq.where((item) {
      final matchesSearch = q.isEmpty ||
          item['kode'].toString().toLowerCase().contains(q) ||
          item['pertanyaan'].toString().toLowerCase().contains(q) ||
          item['jawaban'].toString().toLowerCase().contains(q);
      final matchesRole = _selectedRole == 'Semua Hak Akses Role' || item['role'] == _selectedRole;
      final matchesStatus = _selectedStatus == 'Semua Status' || item['status'] == _selectedStatus;
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();
  }

  void _bukaModalTambahFaq() {
    ChatbotFaqWidgets.showFaqFormModal(
      context: context,
      onSave: (newItem) {
        setState(() {
          _dataFaq.insert(0, newItem);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('FAQ "${newItem['kode']}" berhasil ditambahkan!'),
            backgroundColor: AppColors.adminCyan,
          ),
        );
      },
    );
  }

  void _bukaModalEditFaq(Map<String, dynamic> item) {
    ChatbotFaqWidgets.showFaqFormModal(
      context: context,
      item: item,
      onSave: (updated) {
        setState(() {
          item['kode'] = updated['kode'];
          item['kategori'] = updated['kategori'];
          item['pertanyaan'] = updated['pertanyaan'];
          item['jawaban'] = updated['jawaban'];
          item['role'] = updated['role'];
          item['status'] = updated['status'];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('FAQ "${item['kode']}" berhasil diperbarui!'),
            backgroundColor: AppColors.adminCyan,
          ),
        );
      },
    );
  }

  void _hapusFaq(int index) {
    final item = _dataFaq[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pertanyaan FAQ?'),
        content: Text('Apakah Anda yakin ingin menghapus [${item['kode']}] ${item['pertanyaan']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() => _dataFaq.removeAt(index));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('FAQ berhasil dihapus'),
                  backgroundColor: AppColors.dangerRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFaq;

    // Top 5 items sorted by clicks desc
    final top5 = List<Map<String, dynamic>>.from(_dataFaq)..sort((a, b) => (b['klik'] as int).compareTo(a['klik'] as int));
    final top5List = top5.take(5).toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'chatbot'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 5)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Kelola Chatbot FAQ & Riwayat Interaksi',
            subtitle: 'Kelola daftar pertanyaan otomatis (CRUD) dan pantau log riwayat interaksi pengguna',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // 2. KONTEN SCROLLABLE
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 4 STAT CARDS (Image 5)
                  ChatbotFaqWidgets.buildStatCards(
                    totalFaq: _dataFaq.length,
                    totalInteraksi: 1,
                    interaksiGuest: 1,
                    interaksiStudent: 0,
                  ),
                  const SizedBox(height: 16),

                  // TOP 5 FAQ FREKUENSI REALTIME (Image 5)
                  ChatbotFaqWidgets.buildTop5Card(topItems: top5List),
                  const SizedBox(height: 16),

                  // TAB SWITCHER: [Daftar FAQ Chatbot] [Log Riwayat Interaksi (1)]
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Color(0xFFCBD5E1), width: 1.5)),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(0, 'Daftar FAQ Chatbot', Icons.list_alt_rounded),
                        const SizedBox(width: 8),
                        _buildTabButton(1, 'Log Riwayat Interaksi (1)', Icons.history_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_selectedTabIndex == 0) ...[
                    // CARD DAFTAR PERTANYAAN FAQ
                    ChatbotFaqWidgets.buildDaftarFaqCard(
                      context: context,
                      items: filtered,
                      searchCtrl: _searchCtrl,
                      selectedRole: _selectedRole,
                      listRole: _listRole,
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      onRoleChanged: (v) => setState(() => _selectedRole = v ?? 'Semua Hak Akses Role'),
                      onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onFilter: () => setState(() {}),
                      onTambahTap: _bukaModalTambahFaq,
                      onEditTap: _bukaModalEditFaq,
                      onHapusTap: _hapusFaq,
                    ),
                  ] else ...[
                    // LOG RIWAYAT INTERAKSI VIEW
                    _buildLogInteraksiCard(),
                  ],
                  const SizedBox(height: 24),
                ],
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
              Icon(icon, size: 15, color: isSelected ? AppColors.adminCyan : const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? AppColors.adminCyan : const Color(0xFF64748B),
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
          const Text(
            'Log Riwayat Interaksi Pengguna',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 2),
          const Text(
            'Pantau pertanyaan yang diklik oleh pengunjung dan peserta magang.',
            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),

          Container(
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
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_outline, color: Color(0xFFD97706), size: 18),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengunjung Tamu (Guest)',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Mengklik: [FAQ-02] Apa saja persyaratan untuk mengajukan magang?',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ),
                const Text(
                  '03/11/2026 14:22',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
