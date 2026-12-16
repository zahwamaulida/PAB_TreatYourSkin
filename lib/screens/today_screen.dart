import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../services/recommendation_service.dart';
import '../services/schedule_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_exception.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import '../widgets/common.dart';
import '../widgets/logo_mark.dart';
import '../widgets/night_sky.dart';
import '../widgets/owned_picker.dart';
import '../widgets/skin_type_picker.dart';
import '../widgets/pause_banner.dart';
import '../widgets/product_art.dart';

class _Data {
  final UserProfile profile;
  final NightPlan plan;
  final RecommendationResult rec;
  final List<RoutineStep> morning;
  _Data(this.profile, this.plan, this.rec, this.morning);
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late Future<_Data> _future;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final profile = await DbService.getProfile();
    final all = await DbService.getProducts();
    final plan = ScheduleService.planFor(profile, DateTime.now());
    final rec = RecommendationService.build(profile, all);
    final morning = ScheduleService.morningSteps(profile, plan.paused);

    // Perbarui pengingat 14 hari ke depan tiap layar ini dibuka
    await NotificationService.rescheduleAll(profile);

    return _Data(profile, plan, rec, morning);
  }

  void _reload() => setState(() {
        _future = _load();
      });

  Future<void> _askOnboarding(UserProfile p) async {
    try {
      if (p.skinType == null) {
        final type = await showSkinTypeFlow(context, dismissible: false);
        if (type == null) return;
        await DbService.updateSkinType(type);
      }
      if (p.owned == null && mounted) {
        final r = await showOwnedDialog(context, const [], dismissible: false);
        if (r != null) await DbService.updateOwned(r);
      }
      _reload();
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _toggleDone(bool done, {bool morning = false}) async {
    try {
      await DbService.setDone(ymd(DateTime.now()), !done, morning: morning);
      _reload();
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Widget _doneButton(String waktu, bool done, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline),
        label: Text(done
            ? 'Rutinitas $waktu sudah selesai'
            : 'Tandai rutinitas $waktu selesai'),
        style: FilledButton.styleFrom(
          backgroundColor: done ? AppColors.sageDark : AppColors.roseDark,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.rose));
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(snap.error.toString(), textAlign: TextAlign.center),
            ),
          );
        }
        return _content(snap.data!);
      },
    );
  }

  Widget _content(_Data d) {
    final p = d.profile;
    final plan = d.plan;
    final done = ScheduleService.isDone(p, DateTime.now());
    final morningDone = p.morningDates.contains(ymd(DateTime.now()));
    if ((p.skinType == null || p.owned == null) && !_asking) {
      _asking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (mounted) await _askOnboarding(p);
        _asking = false;
      });
    }
    final missing = p.owned == null
        ? <String>[]
        : Product.typeLabels.keys.where((k) => !p.owned!.contains(k)).toList();
    bool lacks(RoutineStep s) => s.type != null && missing.contains(s.type);
    final firstName = p.name.trim().isEmpty ? '' : p.name.trim().split(' ').first;
    final top = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ---------- Header ----------
        NightSky(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const LogoMark(size: 34),
                    const SizedBox(width: 10),
                    const Text('TreatYourSkin',
                        style: TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Halo, $firstName',
                    style: const TextStyle(
                        fontFamily: 'serif',
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(tanggalPanjang(DateTime.now()),
                    style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pill(skinGoals[p.skinGoal] ?? p.skinGoal,
                        bg: const Color(0x33FFFFFF), fg: Colors.white, icon: Icons.flag_outlined),
                    Pill('${ScheduleService.streak(p)} hari beruntun',
                        bg: const Color(0x33FFFFFF),
                        fg: Colors.white,
                        icon: Icons.local_fire_department_outlined),
                  ],
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (PauseBanner.isActive(p)) PauseBanner(profile: p),

              if (p.skinType == 'sensitif' || p.skinType == 'kering')
                SoftCard(
                  child: Row(
                    children: [
                      const Icon(Icons.spa_outlined, color: AppColors.sageDark),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kulit ${skinTypeLabels[p.skinType]!.toLowerCase()}: produk bahan aktif yang disarankan '
                          'dipilih yang lebih lembut. Coba dulu di area kecil (patch test) dan '
                          'hentikan jika perih atau memerah.',
                          style: AppText.body,
                        ),
                      ),
                    ],
                  ),
                ),
              if (missing.isNotEmpty)
                SoftCard(
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: AppColors.roseDark),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Yang perlu kamu beli: ${missing.map((k) => Product.typeLabels[k]).join(', ')}. '
                          'Lihat saran produknya di tab Produk.',
                          style: AppText.body,
                        ),
                      ),
                    ],
                  ),
                ),

              // ---------- Rutinitas pagi ----------
              const SectionTitle('Rutinitas pagi'),
              SoftCard(
                child: Column(
                  children: [
                    for (var i = 0; i < d.morning.length; i++)
                      _stepTile(i + 1, d.morning[i], d.rec.byType[d.morning[i].type],
                          lacks(d.morning[i])),
                  ],
                ),
              ),

              _doneButton('pagi', morningDone,
                  () => _toggleDone(morningDone, morning: true)),
              const SizedBox(height: 16),

              // ---------- Kartu malam ini ----------
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _nightBadge(plan),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('MALAM INI',
                                  style: TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.2,
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w700)),
                              Text(plan.title, style: AppText.section),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(plan.description, style: AppText.body),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...plan.use.map((u) => Pill(u,
                            bg: const Color(0xFFE3F1EA),
                            fg: AppColors.sageDark,
                            icon: Icons.check_circle_outline)),
                        ...plan.avoid.map((a) => Pill('Hindari: $a',
                            bg: const Color(0xFFFBE4E4),
                            fg: AppColors.roseDark,
                            icon: Icons.block)),
                      ],
                    ),
                  ],
                ),
              ),

              // ---------- Rutinitas malam ----------
              const SectionTitle('Rutinitas malam'),
              SoftCard(
                child: Column(
                  children: [
                    for (var i = 0; i < plan.steps.length; i++)
                      _stepTile(i + 1, plan.steps[i], d.rec.byType[plan.steps[i].type],
                          lacks(plan.steps[i])),
                    if (!d.rec.withinBudget)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Paket produk termurah (${rupiah(d.rec.minimum)}) melebihi budget-mu. Ubah budget di tab Profil.',
                          style: const TextStyle(fontSize: 12, color: AppColors.roseDark),
                        ),
                      ),
                  ],
                ),
              ),
              _doneButton('malam', done, () => _toggleDone(done)),
              const SizedBox(height: 16),

              // ---------- Jadwal ----------
              const SectionTitle('Jadwal 14 hari ke depan'),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _cycleDot(1, 'Eksfoliasi', AppColors.roseDark),
                        _cycleDot(2, 'Retinol', AppColors.plumLight),
                        _cycleDot(3, 'Pemulihan', AppColors.sageDark),
                        _cycleDot(4, 'Pemulihan', AppColors.sage),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 92,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: ScheduleService.week(p, days: 14).map(_dayCard).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Ketuk salah satu hari untuk melihat rinciannya.', style: AppText.muted),
                    const SizedBox(height: 8),
                    Text(ScheduleService.goalInfo(p.skinGoal).intro, style: AppText.body),
                  ],
                ),
              ),

              // ---------- 7 hari terakhir ----------
              const SectionTitle('7 hari terakhir'),
              SoftCard(
                child: Row(
                  children: ScheduleService.lastDays(p).map((e) {
                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: e.value ? AppColors.sageDark : AppColors.blush,
                            ),
                            child: e.value
                                ? const Icon(Icons.check, size: 18, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(height: 4),
                          Text(hariNama[e.key.weekday - 1].substring(0, 1),
                              style: AppText.muted),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Panduan ini bersifat umum dan bukan pengganti saran dokter kulit. Retinol tidak dianjurkan untuk ibu hamil atau menyusui. Hentikan pemakaian jika kulit terasa sangat perih atau bengkak.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Color _planColor(NightPlan p) {
    if (p.paused) return AppColors.amber;
    switch (p.night) {
      case 1:
        return AppColors.roseDark;
      case 2:
        return AppColors.plumLight;
      case 3:
        return AppColors.sageDark;
      default:
        return AppColors.sage;
    }
  }

  static IconData _planIcon(NightPlan p) {
    if (p.paused) return Icons.pause_circle_outline;
    switch (p.night) {
      case 1:
        return Icons.bubble_chart;
      case 2:
        return Icons.science_outlined;
      default:
        return Icons.spa_outlined;
    }
  }

  Widget _cycleDot(int n, String label, Color c) {
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: c,
            child: Text('$n',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _dayCard(WeekDay w) {
    final c = _planColor(w.plan);
    final isToday = ymd(w.date) == ymd(DateTime.now());
    return GestureDetector(
      onTap: () => _showDay(w),
      child: Container(
        width: 64,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isToday ? AppColors.blush : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isToday ? AppColors.rose : AppColors.line, width: isToday ? 2 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(hariNama[w.date.weekday - 1].substring(0, 3), style: AppText.muted),
            Text('${w.date.day}', style: AppText.title),
            const SizedBox(height: 4),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: c.withAlpha(40), shape: BoxShape.circle),
              child: Icon(_planIcon(w.plan), size: 16, color: c),
            ),
          ],
        ),
      ),
    );
  }

  void _showDay(WeekDay w) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tanggalPanjang(w.date), style: AppText.muted),
            const SizedBox(height: 4),
            Text(w.plan.title, style: AppText.section),
            const SizedBox(height: 8),
            Text(w.plan.description, style: AppText.body),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...w.plan.use.map((u) => Pill(u,
                    bg: const Color(0xFFE3F1EA),
                    fg: AppColors.sageDark,
                    icon: Icons.check_circle_outline)),
                ...w.plan.avoid.map((a) => Pill('Hindari: $a',
                    bg: const Color(0xFFFBE4E4), fg: AppColors.roseDark, icon: Icons.block)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _nightBadge(NightPlan plan) {
    final IconData icon;
    final List<Color> colors;
    if (plan.paused) {
      icon = Icons.pause_circle_outline;
      colors = const [Color(0xFFF4A261), Color(0xFFE76F51)];
    } else if (plan.night == 1) {
      icon = Icons.bubble_chart;
      colors = const [Color(0xFFD9808E), Color(0xFFB65A6B)];
    } else if (plan.night == 2) {
      icon = Icons.science_outlined;
      colors = const [Color(0xFF8A4F6E), Color(0xFF3F2540)];
    } else {
      icon = Icons.spa_outlined;
      colors = const [Color(0xFF8DB8A6), Color(0xFF4F8572)];
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
            colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }

  Widget _stepTile(int no, RoutineStep s, Product? product, [bool missing = false]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.blush,
            child: Text('$no',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.roseDark)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: AppText.title),
                if (missing)
                  const Text('Belum punya',
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.w700, fontSize: 12)),
                if (product != null)
                  Text(product.name,
                      style: const TextStyle(
                          color: AppColors.roseDark, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 2),
                Text(s.note, style: AppText.muted),
              ],
            ),
          ),
          if (product != null) ...[
            const SizedBox(width: 10),
            ProductArt(type: product.type, size: 50),
          ],
        ],
      ),
    );
  }
}
