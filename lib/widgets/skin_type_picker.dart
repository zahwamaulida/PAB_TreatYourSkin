import 'package:flutter/material.dart';

const skinTypeLabels = {
  'normal': 'Normal',
  'berminyak': 'Berminyak',
  'kering': 'Kering',
  'kombinasi': 'Kombinasi',
  'sensitif': 'Sensitif',
};

const _skinTypeInfo = {
  'normal': 'Kulit seimbang, tidak terlalu berminyak atau kering dan jarang bermasalah.',
  'berminyak': 'Minyak berlebih di seluruh wajah, pori tampak besar, dan mudah berkomedo.',
  'kering': 'Terasa kencang atau kasar dan kadang mengelupas karena kurang minyak.',
  'kombinasi': 'Berminyak di dahi dan hidung, tetapi normal atau kering di bagian pipi.',
  'sensitif': 'Mudah merah, perih, atau gatal saat memakai produk baru.',
};

const _questions = [
  [
    'Satu jam setelah cuci muka (tanpa produk apa pun), kulitmu terasa…',
    'Kencang, kering, atau mengelupas',
    'Nyaman, tidak kering dan tidak berminyak',
    'Berminyak hanya di dahi dan hidung',
    'Berminyak di seluruh wajah',
  ],
  [
    'Menjelang siang, kilap minyak muncul di…',
    'Hampir tidak ada',
    'Hanya dahi dan hidung',
    'Seluruh wajah',
  ],
  [
    'Saat mencoba produk baru, kulitmu…',
    'Sering merah, perih, atau gatal',
    'Kadang bereaksi',
    'Jarang atau tidak pernah bereaksi',
  ],
  [
    'Apakah wajahmu mudah memerah karena cuaca panas, dingin, atau sabun?',
    'Ya',
    'Tidak',
  ],
];

String _hitung(List<int> a) {
  final skor = {'kering': 0, 'normal': 0, 'kombinasi': 0, 'berminyak': 0};
  void tambah(String k, int n) => skor[k] = skor[k]! + n;

  const q1 = ['kering', 'normal', 'kombinasi', 'berminyak'];
  tambah(q1[a[0]], 2);
  if (a[1] == 0) {
    tambah('kering', 1);
    tambah('normal', 1);
  } else if (a[1] == 1) {
    tambah('kombinasi', 2);
  } else {
    tambah('berminyak', 2);
  }

  final sensitif = const [2, 1, 0][a[2]] + const [1, 0][a[3]];
  if (sensitif >= 2) return 'sensitif';

  // Jika seri, pilih jenis yang lebih lembut lebih dulu
  var hasil = 'kering';
  for (final k in ['kering', 'normal', 'kombinasi', 'berminyak']) {
    if (skor[k]! > skor[hasil]!) hasil = k;
  }
  return hasil;
}

/// Pilih tipe kulit, atau ikuti kuis jika belum tahu. Null jika dibatalkan.
Future<String?> showSkinTypeFlow(
  BuildContext context, {
  String? current,
  bool dismissible = true,
}) async {
  while (true) {
    final pilihan = await showDialog<String>(
      context: context,
      barrierDismissible: dismissible,
      builder: (ctx) => SimpleDialog(
        title: const Text('Apa tipe kulitmu?'),
        children: [
          ...skinTypeLabels.entries.map((e) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, e.key),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.value + (current == e.key ? ' (dipilih)' : ''),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(_skinTypeInfo[e.key]!, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              )),
          const Divider(),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, '?'),
            child: const Text('Aku belum tahu, ikuti kuis singkat',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (pilihan == null) return null;
    if (pilihan != '?') return pilihan;
    if (!context.mounted) return null;
    final hasil = await _kuis(context);
    if (hasil != null) return hasil;
  }
}

Future<String?> _kuis(BuildContext context) async {
  final jawab = <int>[];
  var i = 0;
  int? dipilih;

  while (i < _questions.length) {
    final q = _questions[i];
    final r = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text('Pertanyaan ${i + 1} dari ${_questions.length}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q[0], style: const TextStyle(fontWeight: FontWeight.w700)),
                for (var k = 1; k < q.length; k++)
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(q[k]),
                    value: k - 1,
                    groupValue: dipilih,
                    onChanged: (v) => setDialog(() => dipilih = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, -1), child: const Text('Kembali')),
            TextButton(
              onPressed: dipilih == null ? null : () => Navigator.pop(ctx, dipilih),
              child: Text(i == _questions.length - 1 ? 'Lihat hasil' : 'Lanjut'),
            ),
          ],
        ),
      ),
    );
    if (r == null || r == -1) {
      if (i == 0) return null;
      i--;
      dipilih = jawab.removeLast();
    } else {
      jawab.add(r);
      dipilih = null;
      i++;
    }
  }

  final tipe = _hitung(jawab);
  if (!context.mounted) return null;
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text('Tipe kulitmu: ${skinTypeLabels[tipe]}'),
      content: Text('${_skinTypeInfo[tipe]}\n\nIni perkiraan sederhana, bukan diagnosis. '
          'Dokter kulit bisa menilai dengan lebih akurat.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Pilih manual')),
        TextButton(onPressed: () => Navigator.pop(ctx, tipe), child: const Text('Pakai hasil ini')),
      ],
    ),
  );
}
