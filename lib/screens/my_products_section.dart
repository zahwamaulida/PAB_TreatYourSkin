import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import '../widgets/common.dart';
import '../widgets/photo.dart';
import 'wishlist_section.dart';
import '../widgets/product_art.dart';

/// Daftar skincare milik pengguna beserta tanggal kedaluwarsanya.
class MyProductsSection extends StatefulWidget {
  const MyProductsSection({super.key});

  @override
  State<MyProductsSection> createState() => _MyProductsSectionState();
}

class _MyProductsSectionState extends State<MyProductsSection> {
  final _stream = DbService.watchMyProducts();

  static int _daysLeft(String expiry) =>
      parseYmd(expiry).difference(dateOnly(DateTime.now())).inDays;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _refreshReminders() async =>
      NotificationService.rescheduleAll(await DbService.getProfile());

  Future<bool> _add({String presetName = '', String presetPhoto = ''}) async {
    final name = TextEditingController(text: presetName);
    var type = 'cleanser';
    DateTime? expiry;
    var photo = presetPhoto;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Tambah produkku'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama produk'),
                  onChanged: (_) => setDialog(() {}),
                ),
                DropdownButton<String>(
                  value: type,
                  isExpanded: true,
                  items: Product.typeLabels.entries
                      .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setDialog(() => type = v!),
                ),
                if (photo.isNotEmpty) photoImage(photo, 90),
                TextButton.icon(
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(photo.isEmpty ? 'Tambah foto' : 'Ganti foto'),
                  onPressed: () async {
                    final x = await pickPhoto(ctx);
                    if (x != null && ctx.mounted) setDialog(() => photo = x);
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.event),
                  label: Text(expiry == null
                      ? 'Pilih tanggal kedaluwarsa'
                      : tanggalPanjang(expiry!)),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: expiry ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (d != null) setDialog(() => expiry = d);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            TextButton(
              onPressed: name.text.trim().isEmpty || expiry == null
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return false;

    try {
      await DbService.addMyProduct(name.text.trim(), type, ymd(expiry!), photo);
      await _refreshReminders();
      final left = _daysLeft(ymd(expiry!));
      if (left <= 30) {
        await NotificationService.showNow(102, 'Cek kedaluwarsa',
            '${name.text.trim()}: ${_status(left)}.');
      }
      return true;
    } on AppException catch (e) {
      _toast(e.message);
      return false;
    }
  }

  Future<void> _delete(String id) async {
    try {
      await DbService.deleteMyProduct(id);
      await _refreshReminders();
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  static String _status(int left) {
    if (left < 0) return 'Sudah kedaluwarsa, jangan dipakai';
    if (left == 0) return 'Kedaluwarsa hari ini';
    if (left <= 30) return 'Kedaluwarsa $left hari lagi';
    return 'Aman, $left hari lagi';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return Text('Gagal memuat: ${snap.error}');
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());

        final items = snap.data!;
        final warn = items.where((m) => _daysLeft(m['expiry'] as String) <= 30).length;

        return Column(
          children: [
            if (warn > 0)
              SoftCard(
                color: const Color(0xFFFBE4E4),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.roseDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('$warn produk sudah atau hampir kedaluwarsa.',
                          style: AppText.body),
                    ),
                  ],
                ),
              ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada produk. Tambahkan skincare yang kamu punya.',
                    style: AppText.muted),
              ),
            ...items.map((m) {
              final left = _daysLeft(m['expiry'] as String);
              final color = left < 0
                  ? Colors.red
                  : (left <= 30 ? AppColors.roseDark : AppColors.sageDark);
              return SoftCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    (m['photo'] ?? '') != ''
                        ? photoImage(m['photo'] as String, 50)
                        : ProductArt(type: m['type'] as String, size: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['name'] as String, style: AppText.title),
                          Text('ED: ${tanggalPanjang(parseYmd(m['expiry'] as String))}',
                              style: AppText.muted),
                          Text(_status(left),
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                      onPressed: () => _delete(m['id'] as String),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Tambah produk'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.roseDark),
              ),
            ),
            const SizedBox(height: 8),
            WishlistSection(
              onBought: (name, photo) => _add(presetName: name, presetPhoto: photo),
            ),
          ],
        );
      },
    );
  }
}
