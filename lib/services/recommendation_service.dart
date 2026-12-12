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

  static RecommendationResult build(UserProfile u, List<Product> all) {
    final options = <String, List<Product>>{};
    for (final t in types) {
      options[t] = all.where((p) => p.type == t && p.matchesGoal(u.skinGoal)).toList()
        ..sort((a, b) => a.price.compareTo(b.price));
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
