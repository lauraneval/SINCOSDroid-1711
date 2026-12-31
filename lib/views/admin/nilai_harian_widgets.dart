import 'package:flutter/material.dart';
import '../../utils/formatters.dart';
import '../../constants/app_colors.dart';

class NilaiHarianWidgets {
  static Widget buildHeaderCard({required VoidCallback onInputBaruTap}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.adminCyanLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.workspace_premium_outlined,
              color: AppColors.adminCyan,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Arsip Rekap Penilaian Keseluruhan',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Daftar nilai akhir mahasiswa yang telah atau belum dipublikasikan.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onInputBaruTap,
            icon: const Icon(Icons.add, size: 15),
            label: const Text(
              'Input Nilai Baru',
              style: TextStyle(fontSize: 11.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.adminCyan,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildFilterCard({
    required String selectedStatus,
    required List<String> listStatus,
    required DateTime? selectedBulan,
    required TextEditingController searchCtrl,
    required ValueChanged<String?> onStatusChanged,
    required VoidCallback onPickBulan,
    required VoidCallback onApply,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Publikasi',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: selectedStatus,
            isExpanded: true,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B)),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.adminCyan,
                  width: 1.5,
                ),
              ),
            ),
            items: listStatus
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: onStatusChanged,
          ),
          const SizedBox(height: 12),

          const Text(
            'Bulan Penilaian',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: onPickBulan,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedBulan == null
                        ? 'Pilih Bulan'
                        : '${selectedBulan.month.toString().padLeft(2, '0')}/${selectedBulan.year}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: selectedBulan == null
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF1E293B),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: AppColors.adminCyan,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Cari Mahasiswa',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: searchCtrl,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Ketik nama atau NIM...',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: Color(0xFF64748B),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.adminCyan,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onApply,
              icon: const Icon(Icons.filter_alt_rounded, size: 16),
              label: const Text('Filter Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminCyan,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildDaftarNilaiCard({
    required BuildContext context,
    required List<Map<String, dynamic>> items,
    required VoidCallback onInputBaruTap,
    required Function(Map<String, dynamic>) onDetailTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assessment_outlined,
                color: AppColors.adminCyan,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Daftar Penilaian Akhir',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (items.isEmpty)
            _buildEmptyState(onInputBaruTap)
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => _buildNilaiItemCard(
                item: items[i],
                onDetail: () => onDetailTap(items[i]),
              ),
            ),
        ],
      ),
    );
  }

  static Widget _buildEmptyState(VoidCallback onInputBaruTap) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.folder_open_rounded,
              size: 44,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada data evaluasi penilaian yang diinput.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Klik 'Input Nilai Baru' untuk memulai pengisian nilai.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onInputBaruTap,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Input Nilai Baru'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.adminCyan,
              side: const BorderSide(color: AppColors.adminCyan),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildNilaiItemCard({
    required Map<String, dynamic> item,
    required VoidCallback onDetail,
  }) {
    final status = item['status'] ?? 'Draf';
    final isPublik = status == 'Dipublikasikan';
    final skor = (item['skor'] as num?)?.toDouble() ?? 0.0;

    Color skorColor = const Color(0xFF10B981);
    if (skor < 75) {
      skorColor = const Color(0xFFEF4444);
    } else if (skor < 85) {
      skorColor = const Color(0xFFF59E0B);
    }

    // Tapping a card opens the score details (with a certificate button once published).
    return InkWell(
      onTap: onDetail,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama'] ?? '-',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'NIM: ${item['nim'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.adminCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: skorColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: skorColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Fmt.skor(skor),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: skorColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFFE2E8F0), height: 1),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildMiniRow(
                    'Tanggal Evaluasi',
                    item['tanggal'] ?? '-',
                  ),
                ),
                Expanded(
                  child: _buildMiniRow('Penilai', item['penilai'] ?? '-'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isPublik
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isPublik
                                ? const Color(0xFF10B981)
                                : const Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildMiniRow(
                    'Catatan',
                    item['catatan'] ?? 'Kompeten',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildMiniRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  static void showInputNilaiModal({
    required BuildContext context,
    required List<String> listMahasiswa,

    /// [onSave] may return Future<bool>; the modal only closes when the result is
    /// not false (save failed).
    required Function(Map<String, dynamic>) onSave,
  }) {
    if (listMahasiswa.isEmpty) return;
    String selectedMhs = listMahasiswa.first;
    final hariIni = DateTime.now();
    DateTime tanggalEvaluasi = DateTime(
      hariIni.year,
      hariIni.month,
      hariIni.day,
    );
    bool menyimpan = false;

    final kedisiplinanCtrl = TextEditingController(text: '85');
    final teknisCtrl = TextEditingController(text: '85');
    final komunikasiCtrl = TextEditingController(text: '85');
    final kerjasamaCtrl = TextEditingController(text: '85');
    final inisiatifCtrl = TextEditingController(text: '85');
    final k3Ctrl = TextEditingController(text: '85');

    final catatanPesertaCtrl = TextEditingController();
    final catatanInternalCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          // Weighted final score (weights add up to 100%).
          final k1 = double.tryParse(kedisiplinanCtrl.text.trim()) ?? 0;
          final k2 = double.tryParse(teknisCtrl.text.trim()) ?? 0;
          final k3 = double.tryParse(komunikasiCtrl.text.trim()) ?? 0;
          final k4 = double.tryParse(kerjasamaCtrl.text.trim()) ?? 0;
          final k5 = double.tryParse(inisiatifCtrl.text.trim()) ?? 0;
          final k6 = double.tryParse(k3Ctrl.text.trim()) ?? 0;

          final skorAkhir =
              (k1 * 0.15) +
              (k2 * 0.20) +
              (k3 * 0.15) +
              (k4 * 0.15) +
              (k5 * 0.15) +
              (k6 * 0.20);

          Future<void> submitData(String statusPublikasi) async {
            if (menyimpan) return;
            String nama = selectedMhs;
            String nim = '2311102001';
            if (selectedMhs.contains(' - ')) {
              final parts = selectedMhs.split(' - ');
              nama = parts[0];
              if (parts[1].contains(' (')) {
                nim = parts[1].split(' (')[0];
              }
            }

            final tglStr =
                '${tanggalEvaluasi.day.toString().padLeft(2, '0')}/${tanggalEvaluasi.month.toString().padLeft(2, '0')}/${tanggalEvaluasi.year}';

            setModalState(() => menyimpan = true);
            final hasil = await onSave({
              'nama': nama,
              'nim': nim,
              'skor': skorAkhir,
              'status': statusPublikasi,
              'tanggal': tglStr,
              'catatan': catatanPesertaCtrl.text.trim(),
              'catatanInternal': catatanInternalCtrl.text.trim(),
              // API payload: selected student, date and the score of each criterion.
              'mahasiswaTerpilih': selectedMhs,
              'tanggalEvaluasi': tanggalEvaluasi,
              'publikasi': statusPublikasi == 'Dipublikasikan',
              'komponen': {
                'disiplin': k1,
                'teknis': k2,
                'komunikasi': k3,
                'kerja sama': k4,
                'inisiatif': k5,
                'tanggung': k6,
              },
            });
            if (!ctx.mounted) return;
            if (hasil == false) {
              setModalState(() => menyimpan = false);
              return;
            }
            Navigator.pop(ctx);
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 550),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.adminCyan,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Input Penilaian Akhir Magang',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 22,
                            color: Color(0xFF64748B),
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    const SizedBox(height: 14),

                    const Text(
                      'Pilih Mahasiswa PKL *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedMhs,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1E293B),
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                      items: listMahasiswa
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedMhs = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Tanggal Evaluasi Akhir *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tanggalEvaluasi,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModalState(() => tanggalEvaluasi = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${tanggalEvaluasi.year}-${tanggalEvaluasi.month.toString().padLeft(2, '0')}-${tanggalEvaluasi.day.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: AppColors.adminCyan,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'KOMPONEN PENILAIAN (SKALA 0 - 100)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.adminCyan,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.adminCyanLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Skor: ${Fmt.skor(skorAkhir)}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.adminCyan,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _buildKomponenScoreCard(
                      title: 'Kedisiplinan & Kehadiran',
                      subtitle:
                          'Bobot Maksimal: 15% • Ketepatan waktu kehadiran dan kepatuhan pada jadwal kerja',
                      controller: kedisiplinanCtrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    _buildKomponenScoreCard(
                      title: 'Kemampuan Teknis',
                      subtitle:
                          'Bobot Maksimal: 20% • Pemahaman materi teknis dan implementasi kerja lapangan',
                      controller: teknisCtrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    _buildKomponenScoreCard(
                      title: 'Komunikasi & Etika',
                      subtitle:
                          'Bobot Maksimal: 15% • Kemampuan berkomunikasi santun dengan rekan kerja dan atasan',
                      controller: komunikasiCtrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    _buildKomponenScoreCard(
                      title: 'Kerja Sama Tim',
                      subtitle:
                          'Bobot Maksimal: 15% • Kemampuan berkolaborasi dan kontribusi dalam divisi',
                      controller: kerjasamaCtrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    _buildKomponenScoreCard(
                      title: 'Inisiatif & Kreativitas',
                      subtitle:
                          'Bobot Maksimal: 15% • Keaktifan bertanya, memecahkan masalah, dan usulan ide',
                      controller: inisiatifCtrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    _buildKomponenScoreCard(
                      title: 'Tanggung Jawab & K3',
                      subtitle:
                          'Bobot Maksimal: 20% • Kepatuhan terhadap SOP keselamatan kerja dan integritas',
                      controller: k3Ctrl,
                      onChanged: () => setModalState(() {}),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Catatan & Masukan untuk Peserta (Tampil di Dashboard Mhs)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: catatanPesertaCtrl,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText:
                            'Contoh: Sangat aktif dalam penyelesaian proyek, pertahankan kedisiplinan.',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Catatan Internal Pembimbing (Hanya terlihat oleh Admin)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: catatanInternalCtrl,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Catatan khusus pembimbing lapangan...',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Batal'),
                        ),
                        InkWell(
                          onTap: () => submitData('Draf / Belum Publikasi'),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFFDE68A),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bookmark_border_rounded,
                                  size: 16,
                                  color: Color(0xFFD97706),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Simpan Draft',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => submitData('Dipublikasikan'),
                          icon: const Icon(Icons.near_me_rounded, size: 15),
                          label: const Text(
                            'Publikasikan Nilai',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.adminCyan,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _buildKomponenScoreCard({
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required VoidCallback onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
              onChanged: (_) => onChanged(),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
