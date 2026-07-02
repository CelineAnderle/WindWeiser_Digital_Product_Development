import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/nadeln_models.dart';

/// Weiße Fortschrittskarte: „X / Y <label>" mit Balken und optionalem Zusatz
/// (z. B. die Stufen-Legende der Bundesländer).
class FortschrittCard extends StatelessWidget {
  const FortschrittCard({super.key, required this.progress, this.trailing});

  final NadelnProgress progress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FORTSCHRITT',
            style: TextStyle(
              fontSize: 11,
              height: 1.2,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${progress.earnedCount} ',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: '/ ${progress.total} ${progress.label}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: AppColors.textPrimary.withValues(alpha: 0.1),
                ),
                FractionallySizedBox(
                  widthFactor: progress.fraction,
                  child: Container(height: 8, color: AppColors.darkGreen),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(height: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}
