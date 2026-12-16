import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../widgets/common.dart';
import '../widgets/photo.dart';

/// Daftar produk incaran yang ingin dibeli nanti.
class WishlistSection extends StatefulWidget {
  /// Dipanggil saat produk ditandai sudah dibeli; true jika berhasil dicatat.
  final Future<bool> Function(String name, String photo) onBought;

  const WishlistSection({super.key, required this.onBought});

  @override
  State<WishlistSection> createState() => _WishlistSectionState();
}

class _WishlistSectionState extends State<WishlistSection> {
  final _stream = DbService.watchWishlist();

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _refreshReminders() async =>
      NotificationService.rescheduleAll(await DbService.getProfile());

  Future<void> _add() async {
    final name = TextEditingController();
    final note = TextEditingController();
    var photo = '';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Tambah ke wishlist'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama produk'),
                  onChanged: (_) => setDialog(() {}),
                ),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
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
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            TextButton(
              onPressed: name.text.trim().isEmpty ? null : () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;

    try {
      await DbService.addWishlist(name.text.trim(), note.text.trim(), photo);
      await _refreshReminders();
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _bought(Map<String, dynamic> m) async {
    final saved = await widget.onBought(m['name'] as String, (m['photo'] ?? '') as String);
    if (!saved) return;
    await _remove(m['id'] as String);
    _toast('Dipindahkan ke Punyaku.');
  }

  Future<void> _remove(String id) async {
    try {
      await DbService.deleteWishlist(id);
      await _refreshReminders();
    } on AppException catch (e) {
      _toast(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return Text('Gagal memuat: ${snap.error}');
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final items = snap.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Wishlist'),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Belum ada produk incaran. Kamu akan diingatkan tiap Minggu.',
                    style: AppText.muted),
              ),
            ...items.map((m) {
              final note = (m['note'] ?? '') as String;
              final photo = (m['photo'] ?? '') as String;
              return SoftCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    photo.isNotEmpty
                        ? photoImage(photo, 50)
                        : const Icon(Icons.favorite_border, color: AppColors.roseDark),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['name'] as String, style: AppText.title),
                          if (note.isNotEmpty) Text(note, style: AppText.muted),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sudah dibeli',
                      icon: const Icon(Icons.shopping_bag_outlined, color: AppColors.sageDark),
                      onPressed: () => _bought(m),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                      onPressed: () => _remove(m['id'] as String),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.favorite_border),
                label: const Text('Tambah wishlist'),
              ),
            ),
          ],
        );
      },
    );
  }
}
