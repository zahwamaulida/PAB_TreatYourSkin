class Product {
  final String id;
  final String name;
  final String type; // cleanser | exfoliant | retinoid | serum | moisturizer | sunscreen
  final String? activeIngredient;
  final int price;
  final String goal; // 'semua' atau daftar dipisah koma, mis. 'jerawat,kusam'
  final String desc;

  Product({
    required this.id,
    required this.name,
    required this.type,
    required this.activeIngredient,
    required this.price,
    required this.goal,
    required this.desc,
  });

  factory Product.fromMap(String id, Map<String, dynamic> m) => Product(
        id: id,
        name: (m['name'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        activeIngredient: m['activeIngredient'] as String?,
        price: ((m['price'] ?? 0) as num).toInt(),
        goal: (m['goal'] ?? 'semua') as String,
        desc: (m['desc'] ?? '') as String,
      );

  bool matchesGoal(String g) => goal == 'semua' || goal.split(',').contains(g);

  static const typeLabels = {
    'cleanser': 'Pembersih',
    'exfoliant': 'Eksfoliasi',
    'retinoid': 'Retinol',
    'serum': 'Serum pagi',
    'moisturizer': 'Pelembap',
    'sunscreen': 'Tabir surya',
  };

  String get typeLabel => typeLabels[type] ?? type;
}
