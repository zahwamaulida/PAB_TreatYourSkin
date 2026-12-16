import '../models/product.dart';
import '../models/user_profile.dart';

class RecommendationResult {
  final List<Product> items;
  final Map<String, Product> byType;
  final int total;
  final int minimum; // harga paket termurah yang lengkap
  final bool withinBudget;
  final List<String> missingTypes;

  RecommendationResult(this.items, this.byType, this.total, this.minimum, this.withinBudget,
      this.missingTypes);
}

class RecommendationService {
  static const types = ['cleanser', 'exfoliant', 'retinoid', 'serum', 'moisturizer', 'sunscreen'];

  // Urutan produk yang paling dulu ditingkatkan kualitasnya saat budget masih tersisa
  static const _upgradeOrder = ['exfoliant', 'retinoid', 'sunscreen', 'serum', 'moisturizer', 'cleanser'];

  // Tingkat kekuatan produk (1 lembut, 3 kuat). Produk di luar daftar dianggap 2.
  static const _strength = {
    'BHA 1% Gentle Toner': 1,
    'Salicylic Acid 2% (BHA) Toner': 2,
    'Lactic Acid 5% (AHA) Serum': 1,
    'Glycolic Acid 7% (AHA) Toner': 3,
    'Mandelic Acid 8% Serum': 1,
    'Retinol 0.2% Serum': 1,
    'Retinol 0.3% + Peptide Serum': 2,
    'Retinol 0.5% Serum': 3,
    'Niacinamide 5% Serum': 1,
    'Vitamin C 10% Serum': 1,
    'Vitamin C 15% + Ferulic Serum': 3,
  };

  // Batas kekuatan produk bahan aktif sesuai tipe kulit (null = tanpa batas)
  static int? _maxStrength(String? skinType) {
    if (skinType == 'sensitif') return 1;
    if (skinType == 'kering') return 2;
    return null;
  }

  static RecommendationResult build(UserProfile u, List<Product> all) {
    final options = <String, List<Product>>{};
    for (final t in types) {
      options[t] = all.where((p) => p.type == t && p.matchesGoal(u.skinGoal)).toList()
        ..sort((a, b) => a.price.compareTo(b.price));

      // Kulit sensitif atau kering: batasi bahan aktif ke yang lebih lembut
      final cap = _maxStrength(u.skinType);
      if (cap != null && (t == 'exfoliant' || t == 'retinoid' || t == 'serum')) {
        final list = options[t]!;
        final lembut = list.where((p) => (_strength[p.name] ?? 2) <= cap).toList();
        options[t] = lembut.isNotEmpty ? lembut : list.take(1).toList();
      }
    }

    final pick = <String, int>{};
    final missing = <String>[];
    for (final t in types) {
      if (options[t]!.isEmpty) {
        missing.add(t);
      } else {
        pick[t] = 0;
      }
    }

    int total() => pick.entries.fold(0, (sum, e) => sum + options[e.key]![e.value].price);
    final minimum = total();

    // Mulai dari paket termurah, lalu tingkatkan selama masih muat di budget
    var changed = true;
    while (changed) {
      changed = false;
      for (final t in _upgradeOrder) {
        if (!pick.containsKey(t)) continue;
        final list = options[t]!;
        final i = pick[t]!;
        if (i + 1 < list.length) {
          final extra = list[i + 1].price - list[i].price;
          if (total() + extra <= u.budget) {
            pick[t] = i + 1;
            changed = true;
          }
        }
      }
    }

    final byType = <String, Product>{};
    final items = <Product>[];
    for (final t in types) {
      if (pick.containsKey(t)) {
        final p = options[t]![pick[t]!];
        byType[t] = p;
        items.add(p);
      }
    }

    final tot = total();
    return RecommendationResult(items, byType, tot, minimum, tot <= u.budget && missing.isEmpty, missing);
  }
}
