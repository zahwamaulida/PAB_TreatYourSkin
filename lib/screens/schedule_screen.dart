import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/db_service.dart';
import '../services/schedule_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import '../widgets/common.dart';
import '../widgets/night_sky.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late Future<UserProfile> _future;

  @override
  void initState() {
    super.initState();
    _future = DbService.getProfile();
  }

  static Color _color(NightPlan p) {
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

  static IconData _icon(NightPlan p) {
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.rose));
        }
        if (snap.hasError) return Center(child: Text(snap.error.toString()));

        final p = snap.data!;
        final info = ScheduleService.goalInfo(p.skinGoal);
        final days = ScheduleService.week(p, days: 14);
        final top = MediaQuery.of(context).padding.top;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            NightSky(
              colors: const [Color(0xFF4A2C45), Color(0xFFB65A6B)],
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, top + 20, 20, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Jadwal skin cycling',
                        style: TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('Target: ${info.name}',
                        style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 14)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Siklus 4 malam', style: AppText.section),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _cycleDot(1, 'Eksfoliasi', AppColors.roseDark),
                            _cycleDot(2, 'Retinol', AppColors.plumLight),
                            _cycleDot(3, 'Pemulihan', AppColors.sageDark),
                            _cycleDot(4, 'Pemulihan', AppColors.sage),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(info.intro, style: AppText.body),
                        const SizedBox(height: 8),
                        Text(
                          'Bahan eksfoliasi utama: ${info.exfoliant}. Serum pagi: ${info.morningSerum}.',
                          style: AppText.muted,
                        ),
                      ],
                    ),
                  ),
                  const SectionTitle('14 hari ke depan'),
                  ...days.map((d) {
                    final c = _color(d.plan);
                    final isToday = ymd(d.date) == ymd(dateOnly(DateTime.now()));
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: isToday ? AppColors.rose : AppColors.line,
                            width: isToday ? 2 : 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: c.withAlpha(40),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(_icon(d.plan), color: c),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.plan.title, style: AppText.title),
                                Text(
                                    '${hariNama[d.date.weekday - 1]}, ${d.date.day} ${bulanNama[d.date.month - 1]}',
                                    style: AppText.muted),
                              ],
                            ),
                          ),
                          if (isToday) const Pill('Hari ini'),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _cycleDot(int n, String label, Color c) {
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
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
}
