import 'dart:async';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_logbook_widgets.dart';

/// Daily activity logbook with status tabs (all, draft, awaiting review,
/// revision required, approved), search and an entry form.

class UserLogbookPage extends StatefulWidget {
  const UserLogbookPage({super.key});

  @override
  State<UserLogbookPage> createState() => _UserLogbookPageState();
}

class _UserLogbookPageState extends State<UserLogbookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();
  final _cariCtrl = TextEditingController();
  Timer? _debounce;

  // Tab label to logbook status on the server.
  String _activeTab = 'Semua Logbook';
  static const Map<String, String> _tabStatus = {
    'Semua Logbook': 'all',
    'Draft': 'draft',
    'Menunggu Review': 'submitted',
    'Perlu Revisi': 'revision_required',
    'Disetujui': 'approved',
  };

  final List<Logbook> _items = [];
  int _page = 1;
  bool _adaLagi = true;
  bool _memuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _muatBerikutnya();
      }
    });
    _muatBerikutnya();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _cariCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatBerikutnya() async {
    if (_memuat || !_adaLagi) return;
    setState(() => _memuat = true);
    try {
      final halaman = await LogbookService.daftar(
        page: _page,
        status: _tabStatus[_activeTab],
        cari: _cariCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(halaman.items);
        _adaLagi = halaman.adaLagi;
        _page++;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _muatUlang() async {
    while (_memuat) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;
    setState(() {
      _items.clear();
      _page = 1;
      _adaLagi = true;
    });
    await _muatBerikutnya();
  }

  void _onCari(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _muatUlang);
  }

  Future<void> _bukaModalInput({DateTime? tanggal}) async {
    final pesan = await UserLogbookWidgets.showIsiLogbookModal(
      context: context,
      tanggalAwal: tanggal,
    );
    if (pesan == null || !mounted) return;
    UserUi.pesan(context, pesan);
    _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'logbook',
        onLogout: () => UserUi.keluar(context),
      ),
      floatingActionButton: UserUi.alumni
          ? null
          : FloatingActionButton.extended(
              onPressed: _bukaModalInput,
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Buat Logbook Baru',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      body: Column(
        children: [
          UserLogbookWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: AuthService.currentUser?.nama ?? '',
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muatUlang,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                children: [
                  if (UserUi.alumni) UserUi.bannerAlumni('Pengisian logbook'),
                  UserLogbookWidgets.buildActionHeader(
                    onBuatLogbook: UserUi.alumni ? null : _bukaModalInput,
                  ),
                  const SizedBox(height: 10),
                  // Export the logbook recap (as on the web).
                  Align(
                    alignment: Alignment.centerRight,
                    child: UserUi.tombolExport(
                      context,
                      pdf: ExportService.logbookPdf,
                      excel: ExportService.logbookExcel,
                    ),
                  ),
                  const SizedBox(height: 14),

                  UserLogbookWidgets.buildFilterTabs(
                    activeTab: _activeTab,
                    tabs: _tabStatus.keys.toList(),
                    onTabChanged: (tab) {
                      setState(() => _activeTab = tab);
                      _muatUlang();
                    },
                  ),
                  const SizedBox(height: 10),

                  // Search by title or activity (as on the web).
                  TextField(
                    controller: _cariCtrl,
                    onChanged: _onCari,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.userTextWhite,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau aktivitas...',
                      hintStyle: const TextStyle(
                        color: AppColors.userTextMuted,
                        fontSize: 11.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.userTextMuted,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.userCardBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.userCardBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.userCardBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_items.isEmpty && _error != null)
                    UserUi.gagal(_error!, _muatUlang)
                  else if (_items.isEmpty && !_memuat)
                    UserLogbookWidgets.buildEmptyState(
                      onBuatLogbook: UserUi.alumni ? null : _bukaModalInput,
                    )
                  else
                    ..._items.map(
                      (item) => UserLogbookWidgets.buildLogbookDetailCard(
                        context: context,
                        data: item,
                        onEdit: UserUi.alumni
                            ? null
                            : () => _bukaModalInput(tanggal: item.tanggal),
                      ),
                    ),
                  if (_memuat) UserUi.memuat(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
