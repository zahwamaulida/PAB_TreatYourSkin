import '../models/user_profile.dart';
import '../utils/date_helper.dart';

class RoutineStep {
  final String title;
  final String? type; // jenis produk yang dipakai di langkah ini (boleh kosong)
  final String note;
  const RoutineStep(this.title, this.type, this.note);
}

class NightPlan {
  final bool paused;
  final int? night;
  final String shortName;
  final String title;
  final String description;
  final List<RoutineStep> steps;
  final List<String> use;
  final List<String> avoid;

  const NightPlan({
    required this.paused,
    required this.night,
    required this.shortName,
    required this.title,
    required this.description,
    required this.steps,
    required this.use,
    required this.avoid,
  });
}

class WeekDay {
  final DateTime date;
  final NightPlan plan;
  WeekDay(this.date, this.plan);
}

class GoalInfo {
  final String name;
  final String exfoliant; // bahan eksfoliasi utama
  final String morningSerum;
  final String intro;
  const GoalInfo(this.name, this.exfoliant, this.morningSerum, this.intro);
}

class ScheduleService {
  static const goals = <String, GoalInfo>{
    'jerawat': GoalInfo(
      'Menyembuhkan jerawat',
      'BHA (salicylic acid)',
      'Niacinamide',
      'Fokus pada pori bersih dan kulit tenang. BHA melarutkan sumbatan minyak, retinol membantu mencegah jerawat baru, dan malam pemulihan menjaga kulit tidak iritasi.',
    ),
    'kusam': GoalInfo(
      'Mencerahkan wajah kusam',
      'AHA (glycolic atau lactic acid)',
      'Vitamin C',
      'Fokus pada pergantian sel kulit. AHA mengangkat sel kulit mati, retinol meratakan tekstur, dan vitamin C di pagi hari membantu kulit tampak lebih cerah.',
    ),
    'flek': GoalInfo(
      'Memudarkan flek hitam',
      'AHA lembut (mandelic atau lactic acid)',
      'Vitamin C',
      'Fokus memudarkan noda secara bertahap. Eksfoliasi lembut dan retinol mempercepat pembaruan kulit, sedangkan vitamin C dan tabir surya mencegah noda baru. Hasilnya butuh kesabaran, biasanya terlihat setelah beberapa minggu.',
    ),
  };

  static GoalInfo goalInfo(String goal) => goals[goal] ?? goals['jerawat']!;

  static const _night1Desc = {
    'jerawat': 'BHA membersihkan pori yang tersumbat sehingga jerawat lebih jarang muncul.',
    'kusam': 'AHA mengangkat sel kulit mati yang membuat wajah tampak kusam.',
    'flek': 'Eksfoliasi lembut membantu pergantian sel kulit agar flek lebih cepat memudar.',
  };

  static const _night2Desc = {
    'jerawat': 'Retinol membantu mengurai sumbatan pori dan mengurangi jerawat baru.',
    'kusam': 'Retinol merangsang regenerasi sel kulit sehingga wajah tampak lebih cerah dan halus.',
    'flek': 'Retinol membantu menyamarkan flek dengan mempercepat pembaruan sel kulit.',
  };

  static const _recoveryDesc = {
    'jerawat': 'Kulit beristirahat dan memperbaiki diri. Fokus menenangkan dan melembapkan.',
    'kusam': 'Kulit beristirahat setelah eksfoliasi dan retinol. Fokus melembapkan agar tampak sehat.',
    'flek': 'Kulit beristirahat dan memperkuat pelindungnya supaya siap menerima bahan aktif lagi.',
  };

  static NightPlan _nightPlan(int n, String goal) {
    final g = goals.containsKey(goal) ? goal : 'jerawat';
    final info = goals[g]!;

    switch (n) {
      case 1:
        return NightPlan(
          paused: false,
          night: 1,
          shortName: 'Eksfoliasi',
          title: 'Malam 1: Eksfoliasi',
          description: _night1Desc[g]!,
          steps: const [
            RoutineStep('Bersihkan wajah', 'cleanser',
                'Pijat lembut 30 detik, bilas dengan air suam-suam kuku, lalu keringkan.'),
            RoutineStep('Eksfoliasi', 'exfoliant',
                'Oleskan tipis ke seluruh wajah, hindari area mata dan bibir. Tidak perlu dibilas.'),
            RoutineStep('Pelembap', 'moisturizer',
                'Tunggu sekitar 5 menit, lalu oleskan pelembap secukupnya.'),
          ],
          use: [info.exfoliant],
          avoid: const ['Retinol', 'Vitamin C', 'Scrub kasar'],
        );
      case 2:
        return NightPlan(
          paused: false,
          night: 2,
          shortName: 'Retinol',
          title: 'Malam 2: Retinol',
          description: _night2Desc[g]!,
          steps: const [
            RoutineStep('Bersihkan wajah', 'cleanser',
                'Bilas lalu keringkan wajah dengan menepuk handuk bersih.'),
            RoutineStep('Retinol', 'retinoid',
                'Tunggu wajah benar-benar kering (sekitar 10 menit), lalu pakai sebesar kacang polong untuk seluruh wajah.'),
            RoutineStep('Pelembap', 'moisturizer',
                'Oleskan setelah retinol meresap untuk mengurangi rasa kering.'),
          ],
          use: const ['Retinol'],
          avoid: const ['AHA / BHA', 'Vitamin C', 'Benzoyl peroxide'],
        );
      case 3:
        return NightPlan(
          paused: false,
          night: 3,
          shortName: 'Pemulihan',
          title: 'Malam 3: Pemulihan',
          description: _recoveryDesc[g]!,
          steps: const [
            RoutineStep('Bersihkan wajah', 'cleanser', 'Cukup pembersih lembut, tanpa menggosok.'),
            RoutineStep('Pelembap', 'moisturizer',
                'Oleskan cukup tebal untuk memulihkan pelindung kulit. Tanpa bahan aktif.'),
          ],
          use: const ['Pelembap', 'Ceramide'],
          avoid: const ['Semua bahan aktif keras'],
        );
      default:
        return NightPlan(
          paused: false,
          night: 4,
          shortName: 'Pemulihan',
          title: 'Malam 4: Pemulihan',
          description: 'Satu malam pemulihan lagi agar pelindung kulit kuat sebelum siklus berulang.',
          steps: const [
            RoutineStep('Bersihkan wajah', 'cleanser',
                'Cukup bilas lembut. Jika kulit terasa kering, boleh cukup dengan air.'),
            RoutineStep('Pelembap', 'moisturizer', 'Lembapkan kulit dan hindari bahan aktif.'),
          ],
          use: const ['Pelembap', 'Ceramide'],
          avoid: const ['Semua bahan aktif keras'],
        );
    }
  }

  static const _pausePlan = NightPlan(
    paused: true,
    night: null,
    shortName: 'Cuti darurat',
    title: 'Cuti darurat',
    description:
        'Semua bahan aktif keras ditahan sementara. Kulit hanya dirawat lembut sampai pulih.',
    steps: [
      RoutineStep('Bersihkan wajah', 'cleanser', 'Pembersih lembut atau cukup air bila kulit perih.'),
      RoutineStep('Pelembap', 'moisturizer', 'Oleskan tipis dan sering. Tanpa wangi dan tanpa bahan aktif.'),
    ],
    use: ['Pembersih lembut', 'Pelembap'],
    avoid: ['AHA / BHA', 'Retinol', 'Vitamin C', 'Scrub'],
  );

  static NightPlan planFor(UserProfile u, DateTime date) {
    final d = dateOnly(date);

    if (u.pauseUntil != null && d.isBefore(parseYmd(u.pauseUntil!))) {
      return _pausePlan;
    }

    final start = parseYmd(u.cycleStart);
    final diff = d.difference(start).inDays.abs();
    return _nightPlan(diff % 4 + 1, u.skinGoal);
  }

  static List<WeekDay> week(UserProfile u, {int days = 8}) {
    final now = DateTime.now();
    return List.generate(days, (i) {
      final d = now.add(Duration(days: i));
      return WeekDay(d, planFor(u, d));
    });
  }

  // Rutinitas pagi: sama setiap hari. Saat cuti, serum aktif dilewati.
  static List<RoutineStep> morningSteps(UserProfile u, bool paused) {
    final info = goalInfo(u.skinGoal);
    return [
      const RoutineStep('Bersihkan wajah', 'cleanser',
          'Cukup bilas ringan bila kulit sedang sensitif.'),
      if (!paused)
        RoutineStep('Serum pagi', 'serum',
            '${info.morningSerum} dipakai hanya di pagi hari, supaya tidak bertemu retinol dan asam di malam hari.'),
      const RoutineStep('Pelembap', 'moisturizer', 'Oleskan tipis.'),
      const RoutineStep('Tabir surya', 'sunscreen',
          'Wajib setiap pagi. Kulit lebih peka matahari saat memakai retinol dan eksfoliasi.'),
    ];
  }

  // ---------- Pencatatan ----------
  static bool isDone(UserProfile u, DateTime d) => u.doneDates.contains(ymd(d));

  static int streak(UserProfile u) {
    final set = u.doneDates.toSet();
    var d = dateOnly(DateTime.now());
    if (!set.contains(ymd(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (set.contains(ymd(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  // 7 hari terakhir, dari yang terlama ke hari ini
  static List<MapEntry<DateTime, bool>> lastDays(UserProfile u, {int n = 7}) {
    final today = dateOnly(DateTime.now());
    return List.generate(n, (i) {
      final d = today.subtract(Duration(days: n - 1 - i));
      return MapEntry(d, u.doneDates.contains(ymd(d)));
    });
  }
}
