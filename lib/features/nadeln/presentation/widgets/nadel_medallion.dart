import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Hintergrundfarbe einer Stufe (Bundesländer-Sammlung).
Color tierColor(String? tier) {
  switch (tier) {
    case 'gold':
      return AppColors.gold;
    case 'silber':
      return AppColors.silber;
    case 'bronze':
      return AppColors.bronze;
    default:
      return AppColors.lightGreen;
  }
}

/// Mappt die Icon-Namen aus dem Backend auf Material-Icons.
IconData nadelIcon(String name) {
  switch (name) {
    case 'map':
      return Icons.map_outlined;
    case 'sparkles':
      return Icons.auto_awesome_outlined;
    case 'star':
      return Icons.star_outline;
    case 'mountain':
      return Icons.terrain_outlined;
    case 'clock':
      return Icons.schedule_outlined;
    case 'waves':
      return Icons.waves_outlined;
    case 'bar':
      return Icons.bar_chart_outlined;
    case 'gem':
      return Icons.diamond_outlined;
    case 'people':
      return Icons.groups_outlined;
    case 'flag':
      return Icons.flag_outlined;
    case 'sun':
      return Icons.wb_sunny_outlined;
    case 'medal':
      return Icons.military_tech_outlined;
    case 'crown':
      return Icons.emoji_events_outlined;
    default:
      return Icons.verified_outlined;
  }
}

/// Das abgerundete Nadel-Medaillon mit Symbol.
///
/// [background] ist die Farbe im freigeschalteten Zustand; gesperrte Nadeln
/// erscheinen beige, gedämpft und mit Schloss-Plakette. Wird klein (Raster)
/// und groß (Detail) verwendet.
class NadelMedallion extends StatelessWidget {
  const NadelMedallion({
    super.key,
    required this.background,
    required this.icon,
    this.locked = false,
    this.size = 56,
    this.radius = 16,
  });

  final Color background;
  final IconData icon;
  final bool locked;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bg = locked ? AppColors.brown.withValues(alpha: 0.64) : background;
    final fg =
        locked ? AppColors.textPrimary.withValues(alpha: 0.35) : AppColors.white;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: locked
                  ? null
                  : [
                      BoxShadow(
                        color: bg.withValues(alpha: 0.33),
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(child: Icon(icon, size: size * 0.4, color: fg)),
          ),
          if (locked)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.textPrimary.withValues(alpha: 0.1),
                    width: 0.8,
                  ),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
