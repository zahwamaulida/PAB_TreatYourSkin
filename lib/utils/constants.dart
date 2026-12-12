const Map<String, String> skinGoals = {
  'jerawat': 'Menyembuhkan jerawat',
  'kusam': 'Mencerahkan wajah kusam',
  'flek': 'Memudarkan flek hitam',
};

const Map<String, String> symptoms = {
  'kemerahan': 'Kemerahan',
  'perih': 'Perih / panas',
  'mengelupas': 'Mengelupas',
  'jerawat_baru': 'Jerawat baru',
  'tidak_cocok': 'Terasa tidak cocok',
  'lainnya': 'Lainnya',
};

const List<String> hariNama = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const List<String> bulanNama = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String tanggalPanjang(DateTime d) =>
    '${hariNama[d.weekday - 1]}, ${d.day} ${bulanNama[d.month - 1]} ${d.year}';

String rupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}
