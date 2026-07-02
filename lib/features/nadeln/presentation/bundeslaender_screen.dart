import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/nadeln_models.dart';
import 'nadeln_providers.dart';
import 'widgets/fortschritt_card.dart';
import 'widgets/nadel_medallion.dart';
import 'widgets/nadeln_error.dart';

class BundeslaenderScreen extends ConsumerWidget {
  const BundeslaenderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bundeslaenderProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => NadelnError(
            onRetry: () => ref.invalidate(bundeslaenderProvider),
          ),
          data: (d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BundeslaenderList d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(title: 'Bundesländer'),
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
          FortschrittCard(
            progress: d.progress,
            trailing: _TierLegend(counts: d.tierCounts),
          ),
          const SizedBox(height: 16),
          _Grid(items: d.items),
        ],
      ),
    );
  }
}

class _TierLegend extends StatelessWidget {
  const _TierLegend({required this.counts});

  final List<TierCount> counts;

  static const _labels = {
    'bronze': 'Bronze',
    'silber': 'Silber',
    'gold': 'Gold',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final c in counts) ...[
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: tierColor(c.tier),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${c.count} ${_labels[c.tier] ?? c.tier}',
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 16),
        ],
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.items});

  final List<BundeslandTile> items;

  @override
  Widget build(BuildContext context) {
    const columns = 3;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final rowItems = items.skip(i).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                Expanded(
                  child: c < rowItems.length
                      ? _Tile(item: rowItems[c])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
      if (i + columns < items.length) rows.add(const SizedBox(height: 12));
    }
    return Column(children: rows);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item});

  final BundeslandTile item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.go('/nadeln/bundeslaender/${item.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NadelMedallion(
                background: tierColor(item.tier),
                icon: Icons.verified_outlined,
                locked: !item.unlocked,
                size: 56,
              ),
              const SizedBox(height: 10),
              Text(
                item.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${item.count}/${item.threshold}',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
