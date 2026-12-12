import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../utils/date_helper.dart';
import 'common.dart';

/// Kartu status cuti darurat: sisa hari dan progres istirahat kulit.
class PauseBanner extends StatelessWidget {
  final UserProfile profile;
  const PauseBanner({super.key, required this.profile});

  static bool isActive(UserProfile p) {
    if (p.pauseUntil == null) return false;
    return parseYmd(p.pauseUntil!).isAfter(dateOnly(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final until = parseYmd(profile.pauseUntil!);
    final left = until.difference(today).inDays;

    double progress = 0;
    if (profile.pauseStart != null) {
      final start = parseYmd(profile.pauseStart!);
      final total = until.difference(start).inDays;
      if (total > 0) progress = (today.difference(start).inDays / total).clamp(0.0, 1.0);
    }

    return SoftCard(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE7D1), Color(0xFFFAD0C4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pause_circle_filled_rounded, color: AppColors.roseDark),
              const SizedBox(width: 8),
              const Expanded(child: Text('Cuti darurat aktif', style: AppText.title)),
              Pill('Sisa $left hari', bg: Colors.white, fg: AppColors.roseDark),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Produk keras ditahan sampai ${profile.pauseUntil}. Setelah itu siklus dimulai lagi dari Malam 1.',
            style: AppText.body,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation(AppColors.roseDark),
            ),
          ),
        ],
      ),
    );
  }
}
