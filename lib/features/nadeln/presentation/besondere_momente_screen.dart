import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/nadeln_models.dart';
import 'nadeln_providers.dart';
import 'widgets/fortschritt_card.dart';
import 'widgets/nadel_medallion.dart';
import 'widgets/nadeln_error.dart';

class BesondereMomenteScreen extends ConsumerWidget {
  const BesondereMomenteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(momenteProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => NadelnError(
            onRetry: () => ref.invalidate(momenteProvider),
          ),
          data: (d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, MomenteList d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(title: 'Besondere Momente'),
          const SizedBox(height: 12),
          Text(
            d.subtitle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          FortschrittCard(progress: d.progress),
          const SizedBox(height: 16),
          for (var i = 0; i < d.items.length; i += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _Tile(item: d.items[i])),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < d.items.length
                        ? _Tile(item: d.items[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            if (i + 2 < d.items.length) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item});

  final MomentTile item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NadelMedallion(
            background: AppColors.blue,
            icon: nadelIcon(item.icon),
            locked: !item.unlocked,
            size: 64,
            radius: 18,
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.status,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color:
                      item.unlocked ? AppColors.darkGreen : AppColors.textMuted,
                ),
              ),
              if (item.unlocked) ...[
                const SizedBox(width: 4),
                const Icon(Icons.check, size: 14, color: AppColors.darkGreen),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
