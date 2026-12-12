// Tanggal disimpan sebagai teks "yyyy-MM-dd" di Firestore agar mudah dibaca.

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseYmd(String s) {
  final p = s.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}
