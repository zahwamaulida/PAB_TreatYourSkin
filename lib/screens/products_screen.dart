import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../services/recommendation_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../utils/constants.dart';
import '../widgets/common.dart';
import '../widgets/night_sky.dart';
import '../widgets/product_art.dart';
import 'my_products_section.dart';
import '../widgets/product_info.dart';

class _Data {
  final UserProfile profile;
  final List<Product> all;
  final RecommendationResult rec;
  _Data(this.profile, this.all, this.rec);
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<_Data> _future;
  int _tab = 0;
  final Set<String> _selected = {};

  static const _usage = {
    'cleanser': 'Pagi & malam',
    'exfoliant': 'Malam 1',
    'retinoid': 'Malam 2',
    'serum': 'Pagi',
    'moisturizer': 'Pagi & malam',
    'sunscreen': 'Pagi',
  };

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final profile = await DbService.getProfile();
    final all = await DbService.getProducts();
    final rec = RecommendationService.build(profile, all);
    return _Data(profile, all, rec);
  }

  static String _ing(String? s) {
    if (s == null || s.isEmpty) return 'Tanpa bahan aktif';
    if (s == 'aha' || s == 'bha') return s.toUpperCase();
    final t = s.replaceAll('_', ' ');
    return t[0].toUpperCase() + t.substring(1);
  }

  Future<void> _check(List<Product> all) async {
    try {
      final chosen = all.where((p) => _selected.contains(p.id)).toList();
      final conflicts = await DbService.checkConflicts(chosen);
      if (!mounted) return;

      final safe = conflicts.isEmpty;
      if (!safe) {
        await NotificationService.showNow(
            100, 'Peringatan: bentrok bahan aktif', conflicts.first['reason'] as String);
      }
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(safe ? 'Aman dipakai bersama' : 'Ada bentrok bahan aktif'),
          content: safe
              ? const Text('Tidak ditemukan bentrok bahan aktif di produk yang kamu pilih.')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: conflicts
                      .map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                                '${(c['ingredients'] as List).map((e) => _ing(e as String)).join(' + ')}\n${c['reason']}'),
                          ))
                      .toList(),
                ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ],
        ),
      );
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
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

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            NightSky(
              colors: const [Color(0xFF3F2540), Color(0xFF6B4468)],
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, top + 20, 20, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Produk',
                        style: TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('Disesuaikan dengan target ${skinGoals[d.profile.skinGoal]?.toLowerCase()} dan budget-mu',
                        style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 13)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Punyaku')),
                        ButtonSegment(value: 1, label: Text('Rekomendasi')),
                        ButtonSegment(value: 2, label: Text('Bentrok')),
                      ],
                      selected: {_tab},
                      onSelectionChanged: (s) => setState(() => _tab = s.first),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_tab == 0)
                    const MyProductsSection()
                  else if (_tab == 1)
                    ..._packageTab(d)
                  else
                    ..._conflictTab(d),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _packageTab(_Data d) {
    final rec = d.rec;
    final budget = d.profile.budget;
    final ratio = budget <= 0 ? 0.0 : (rec.total / budget).clamp(0.0, 1.0);
    final over = rec.minimum > budget;

    return [
      SoftCard(
        gradient: const LinearGradient(
          colors: [Color(0xFF3F2540), Color(0xFF8A4F6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total paket rekomendasi',
                style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
            const SizedBox(height: 4),
            Text(rupiah(rec.total),
                style: const TextStyle(
                    fontFamily: 'serif', color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: const Color(0x33FFFFFF),
                valueColor: AlwaysStoppedAnimation(over ? AppColors.amber : AppColors.sage),
              ),
            ),
            const SizedBox(height: 8),
            Text('dari budget ${rupiah(budget)}',
                style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12)),
            if (over) ...[
              const SizedBox(height: 8),
              Text(
                'Budget kurang ${rupiah(rec.minimum - budget)} untuk paket lengkap termurah. Naikkan budget di tab Profil.',
                style: const TextStyle(color: Color(0xFFFFD9B0), fontSize: 12),
              ),
            ],
            if (rec.missingTypes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Belum ada produk untuk: ${rec.missingTypes.map((t) => Product.typeLabels[t] ?? t).join(', ')}.',
                style: const TextStyle(color: Color(0xFFFFD9B0), fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      ...rec.items.map((p) => GestureDetector(
            onTap: () => showProductInfo(context, p),
            child: SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductArt(type: p.type, size: 62),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.typeLabel.toUpperCase(),
                          style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                              color: ProductArt.tint(p.type))),
                      Text(p.name, style: AppText.title),
                      const SizedBox(height: 2),
                      Text(p.desc, style: AppText.muted),
                      const Text('Ketuk untuk detail',
                          style: TextStyle(fontSize: 12, color: AppColors.roseDark)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Pill(_ing(p.activeIngredient)),
                          Pill(_usage[p.type] ?? '',
                              bg: const Color(0xFFE3F1EA), fg: AppColors.sageDark),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(rupiah(p.price),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.roseDark, fontSize: 13)),
              ],
            ),
          ),
          )),
      SoftCard(
        color: const Color(0xFFE3F1EA),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, color: AppColors.sageDark),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bahan yang bisa bentrok sudah dipisah jadwalnya: eksfoliasi hanya di Malam 1, retinol hanya di Malam 2, dan vitamin C hanya di pagi hari.',
                style: AppText.body,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _conflictTab(_Data d) {
    final sorted = [...d.all]..sort((a, b) {
        final t = a.type.compareTo(b.type);
        return t != 0 ? t : a.price.compareTo(b.price);
      });

    return [
      const Text(
        'Pilih dua produk atau lebih yang ingin kamu pakai bersamaan, lalu cek apakah bahan aktifnya bentrok.',
        style: AppText.muted,
      ),
      const SizedBox(height: 12),
      ...sorted.map((p) {
        final sel = _selected.contains(p.id);
        return GestureDetector(
          onTap: () => setState(() => sel ? _selected.remove(p.id) : _selected.add(p.id)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sel ? AppColors.blush : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: sel ? AppColors.rose : AppColors.line, width: sel ? 2 : 1),
            ),
            child: Row(
              children: [
                ProductArt(type: p.type, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: AppText.title),
                      Text('${p.typeLabel} • ${_ing(p.activeIngredient)}', style: AppText.muted),
                    ],
                  ),
                ),
                Icon(sel ? Icons.check_circle : Icons.circle_outlined,
                    color: sel ? AppColors.roseDark : AppColors.muted),
              ],
            ),
          ),
        );
      }),
      const SizedBox(height: 6),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _selected.length >= 2 ? () => _check(d.all) : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.roseDark,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Cek bentrok bahan aktif'),
        ),
      ),
    ];
  }
}
