import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class GoalSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const GoalSelector({super.key, required this.value, required this.onChanged});

  static const _icons = {
    'jerawat': Icons.spa_outlined,
    'kusam': Icons.light_mode_outlined,
    'flek': Icons.auto_awesome_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: skinGoals.entries.map((e) {
        final sel = e.key == value;
        return GestureDetector(
          onTap: () => onChanged(e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: sel ? AppColors.blush : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: sel ? AppColors.rose : AppColors.line, width: sel ? 2 : 1),
            ),
            child: Row(
              children: [
                Icon(_icons[e.key], color: sel ? AppColors.roseDark : AppColors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(e.value,
                      style: TextStyle(
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.ink)),
                ),
                if (sel) const Icon(Icons.check_circle, color: AppColors.roseDark),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
