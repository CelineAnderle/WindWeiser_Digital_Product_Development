import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';

/// Wiederverwendbare Kopfzeile mit optionalem Zurück-Button und Titel
/// (entspricht „Zurück Navigation" / „… mit Untertitel" aus Figma).
///
/// Der Zurück-Button erscheint automatisch nur dann, wenn es etwas gibt,
/// wohin zurücknavigiert werden kann (also nicht auf einem Tab-Wurzel-Screen).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack,
  });

  final String title;
  final String? subtitle;
  final bool? showBack;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack ?? context.canPop();

    return Row(
      children: [
        if (canPop) ...[
          CircleBackButton(onTap: () => context.pop()),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: Colors.black,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Runder, weißer Zurück-Button (38×38) wie im Figma-Design.
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(
          width: 38,
          height: 38,
          child: Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
        ),
      ),
    );
  }
}
