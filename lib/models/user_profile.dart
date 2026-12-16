class UserProfile {
  final String name;
  final String email;
  final String skinGoal;
  final int budget; // budget total untuk satu paket produk (Rp)
  final String cycleStart; // yyyy-MM-dd
  final String? pauseUntil; // yyyy-MM-dd atau null
  final String? pauseStart; // yyyy-MM-dd atau null
  final List<String> doneDates; // tanggal rutinitas malam yang sudah ditandai selesai
  final int reminderHour; // jam pengingat harian (WIB)
  final List<String> morningDates; // tanggal rutinitas pagi selesai

  final String photo; // foto profil (base64)
  final String? skinType; // normal | berminyak | kering | kombinasi | sensitif; null = belum ditanya
  final List<String>? owned; // jenis produk yang dimiliki; null = belum ditanya

  UserProfile({
    required this.name,
    required this.email,
    required this.skinGoal,
    required this.budget,
    required this.cycleStart,
    required this.pauseUntil,
    required this.pauseStart,
    required this.doneDates,
    required this.reminderHour,
    this.morningDates = const [],
    this.photo = '',
    this.owned,
    this.skinType,
  });

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        name: (m['name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        skinGoal: (m['skinGoal'] ?? 'jerawat') as String,
        budget: ((m['budget'] ?? 0) as num).toInt(),
        cycleStart: m['cycleStart'] as String,
        pauseUntil: m['pauseUntil'] as String?,
        pauseStart: m['pauseStart'] as String?,
        doneDates: List<String>.from((m['doneDates'] ?? const []) as List),
        photo: (m['photo'] ?? '') as String,
        skinType: m['skinType'] as String?,
        owned: m['owned'] == null ? null : List<String>.from(m['owned'] as List),
        reminderHour: ((m['reminderHour'] ?? 20) as num).toInt(),
        morningDates: List<String>.from((m['morningDates'] ?? const []) as List),
      );
}
