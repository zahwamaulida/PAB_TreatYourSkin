import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../utils/constants.dart';
import '../widgets/photo.dart';
import '../widgets/common.dart';
import '../widgets/night_sky.dart';
import '../widgets/pause_banner.dart';

class _Data {
  final UserProfile profile;
  final List<Product> products;
  final List<Map<String, dynamic>> reports;
  _Data(this.profile, this.products, this.reports);
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late Future<_Data> _future;
  String _symptom = 'kemerahan';
  int _severity = 1;
  String _suspect = '';
  final _note = TextEditingController();
  bool _sending = false;
  String _photo = '';

  static const _sevInfo = {
    1: ['Ringan', '3 hari istirahat'],
    2: ['Sedang', '7 hari istirahat'],
    3: ['Berat', '14 hari istirahat'],
  };

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final profile = await DbService.getProfile();
    final products = await DbService.getProducts();
    final reports = await DbService.getReports();
    return _Data(profile, products, reports);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    setState(() => _sending = true);
    try {
      final res = await DbService.submitReport(
        symptom: _symptom,
        severity: _severity,
        note: _note.text.trim(),
        suspectProduct: _suspect,
        photo: _photo,
      );

      // Jadwal berubah, jadi pengingat dibuat ulang
      final profile = await DbService.getProfile();
      await NotificationService.rescheduleAll(profile);
      await NotificationService.showNow(
          101, 'Cuti darurat aktif', 'Produk keras ditahan sampai ${res['pauseUntil']}.');

      if (!mounted) return;
      _note.clear();
      _photo = '';
      final extended = res['extended'] == true;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(extended ? 'Cuti diperpanjang' : 'Cuti darurat aktif'),
          content: Text(
            'Produk keras ditahan sampai ${res['pauseUntil']}. '
            'Selama itu rutinitasmu hanya pembersih lembut dan pelembap. '
            'Setelah selesai, siklus dimulai lagi dari Malam 1.\n\n'
            'Jika keluhan berat atau tidak membaik, konsultasikan ke dokter kulit.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Mengerti')),
          ],
        ),
      );
      if (mounted) setState(() {
        _future = _load();
      });
    } on AppException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.rose));
        }
        if (snap.hasError) return Center(child: Text(snap.error.toString()));

        final d = snap.data!;
        final top = MediaQuery.of(context).padding.top;
        final names = d.products.map((p) => p.name).toList()..sort();

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            NightSky(
              colors: const [Color(0xFF5B3556), Color(0xFFD9808E)],
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, top + 20, 20, 26),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lapor kondisi kulit',
                        style: TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text(
                      'Kulit merah atau terasa tidak cocok? Cuti darurat menahan produk keras dan memperpanjang masa istirahat otomatis.',
                      style: TextStyle(color: Color(0xDDFFFFFF), fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (PauseBanner.isActive(d.profile)) PauseBanner(profile: d.profile),

                  const SectionTitle('Apa yang kamu rasakan?'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: symptoms.entries
                        .map((e) => ChoiceChip(
                              label: Text(e.value),
                              selected: _symptom == e.key,
                              selectedColor: AppColors.blush,
                              onSelected: (_) => setState(() => _symptom = e.key),
                            ))
                        .toList(),
                  ),

                  const SectionTitle('Seberapa parah?'),
                  Row(
                    children: [1, 2, 3].map((s) {
                      final sel = _severity == s;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _severity = s),
                          child: Container(
                            margin: EdgeInsets.only(right: s == 3 ? 0 : 8),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.blush : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: sel ? AppColors.rose : AppColors.line, width: sel ? 2 : 1),
                            ),
                            child: Column(
                              children: [
                                Text(_sevInfo[s]![0], style: AppText.title),
                                const SizedBox(height: 2),
                                Text(_sevInfo[s]![1],
                                    style: const TextStyle(fontSize: 11, color: AppColors.muted),
                                    textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SectionTitle('Curiga produk tertentu? (opsional)'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: DropdownButton<String>(
                      value: _suspect,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Tidak tahu / tidak ada')),
                        ...names.map((n) => DropdownMenuItem(value: n, child: Text(n))),
                      ],
                      onChanged: (v) => setState(() => _suspect = v ?? ''),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    maxLines: 3,
                    decoration: fieldDecoration('Catatan (opsional)', Icons.edit_note),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(_photo.isEmpty ? 'Tambah foto kondisi kulit (opsional)' : 'Ganti foto'),
                    onPressed: () async {
                      final x = await pickPhoto(context);
                      if (x != null && mounted) setState(() => _photo = x);
                    },
                  ),
                  if (_photo.isNotEmpty) photoImage(_photo, 120),
                  const SizedBox(height: 14),

                  if (_severity == 3)
                    SoftCard(
                      color: const Color(0xFFFBE4E4),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.roseDark),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Jika wajah bengkak, nyeri berat, atau muncul ruam yang menyebar, hentikan semua produk dan segera konsultasikan ke dokter kulit.',
                              style: AppText.body,
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _sending ? null : _submit,
                      icon: const Icon(Icons.pause_circle_outline),
                      label: Text(_sending ? 'Mengirim...' : 'Aktifkan cuti darurat'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.roseDark,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),

                  const SectionTitle('Riwayat laporan'),
                  if (d.reports.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('Belum ada laporan.', style: AppText.muted),
                    ),
                  ...d.reports.map((r) {
                    final date = r['date'] as DateTime?;
                    final sev = (r['severity'] as num?)?.toInt() ?? 1;
                    final suspect = (r['suspectProduct'] ?? '') as String;
                    return SoftCard(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.history, color: AppColors.muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    '${symptoms[r['symptom']] ?? r['symptom']} • ${_sevInfo[sev]?[0] ?? ''}',
                                    style: AppText.title),
                                Text(
                                  '${date == null ? '-' : tanggalPanjang(date)} • cuti ${r['pauseDays']} hari',
                                  style: AppText.muted,
                                ),
                                if (suspect.isNotEmpty)
                                  Text('Dicurigai: $suspect', style: AppText.muted),
                                if ((r['photo'] ?? '') != '')
                                  photoImage(r['photo'] as String, 90),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
