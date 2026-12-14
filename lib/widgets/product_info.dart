import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

const _cara = {
  'cleanser': ['Pagi dan malam', 'Pijat lembut di wajah basah sekitar 30–60 detik, lalu bilas.'],
  'exfoliant': ['Hanya malam eksfoliasi', 'Oleskan tipis pada wajah bersih dan kering. Hindari area mata.'],
  'retinoid': ['Hanya malam retinol', 'Pakai seukuran biji jagung pada wajah kering. Hindari area mata dan sudut hidung.'],
  'serum': ['Pagi', 'Teteskan 2–3 tetes setelah cuci muka, tunggu meresap.'],
  'moisturizer': ['Pagi dan malam', 'Oleskan merata sebagai langkah setelah serum atau bahan aktif.'],
  'sunscreen': ['Pagi', 'Pakai sebanyak dua ruas jari, ulangi tiap 2–3 jam jika di luar ruangan.'],
};

const _bahan = {
  'aha': ['Mengangkat sel kulit mati di permukaan, membantu wajah tampak lebih cerah.',
      'Jangan digabung dengan BHA atau retinol. Wajib sunscreen.'],
  'bha': ['Membersihkan minyak di dalam pori, cocok untuk komedo dan jerawat.',
      'Jangan digabung dengan AHA atau retinol. Wajib sunscreen.'],
  'retinol': ['Membantu pergantian sel kulit, untuk jerawat dan bekasnya.',
      'Tidak untuk ibu hamil atau menyusui. Mulai dari kadar rendah.'],
  'vitamin_c': ['Antioksidan yang membantu mencerahkan.',
      'Jangan dipakai bersamaan dengan retinol.'],
  'niacinamide': ['Membantu mengontrol minyak dan menjaga skin barrier.',
      'Umumnya lembut, tetap coba sedikit dulu.'],
};

/// Menampilkan detail produk saat kartunya diketuk.
void showProductInfo(BuildContext context, Product p) {
  final cara = _cara[p.type];
  final bahan = _bahan[p.activeIngredient];

  Widget bagian(String judul, String isi) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(judul, style: AppText.title), Text(isi, style: AppText.body)],
        ),
      );

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.name, style: AppText.title),
            Text(p.desc, style: AppText.muted),
            if (bahan != null) bagian('Fungsi', bahan[0]),
            if (cara != null) bagian('Kapan dipakai', cara[0]),
            if (cara != null) bagian('Cara pakai', cara[1]),
            if (bahan != null) bagian('Perhatian', bahan[1]),
          ],
        ),
      ),
    ),
  );
}
