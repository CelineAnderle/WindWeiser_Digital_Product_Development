import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';
import 'widgets/bar_chart.dart';
import 'widgets/sparkline.dart';

class AusbauZeitstrahlScreen extends ConsumerWidget {
  const AusbauZeitstrahlScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ausbauProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) =>
              _ErrorView(onRetry: () => ref.invalidate(ausbauProvider)),
          data: (d) => _content(d),
        ),
      ),
    );
  }

  Widget _content(AusbauZeitstrahl d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(title: 'Ausbau-Zeitstrahl', subtitle: d.subtitle),
          const SizedBox(height: 16),
          _GesamtCard(d: d),
          const SizedBox(height: 16),
          _JahresCard(d: d),
          const SizedBox(height: 16),
          _KumuliertCard(values: d.cumulative),
          const SizedBox(height: 16),
          _SiegerCard(leaders: d.leaders),
        ],
      ),
    );
  }
}

class _GesamtCard extends StatelessWidget {
  const _GesamtCard({required this.d});

  final AusbauZeitstrahl d;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GESAMT INSTALLIERT',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.4,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  d.totalGw,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  d.totalSub,
                  style: const TextStyle(fontSize: 11, color: AppColors.textOnDark),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'MaStR',
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 0.4,
                color: Color(0xFF2E5A8A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JahresCard extends StatelessWidget {
  const _JahresCard({required this.d});

  final AusbauZeitstrahl d;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Neu installiert pro Jahr',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text('GW',
                  style: TextStyle(fontSize: 10, color: AppColors.darkGreen)),
            ],
          ),
          const SizedBox(height: 16),
          BarChart(
            values: d.yearly,
            maxValue: d.yearlyMax,
            highlightIndex: d.yearly.length - 1,
            yLabels: const ['10', '5', '0'],
            xLabels: d.yearLabels,
          ),
        ],
      ),
    );
  }
}

class _KumuliertCard extends StatelessWidget {
  const _KumuliertCard({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kumuliert',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: Sparkline(values: values, color: AppColors.darkGreen),
          ),
        ],
      ),
    );
  }
}

class _SiegerCard extends StatelessWidget {
  const _SiegerCard({required this.leaders});

  final List<GrowthLeader> leaders;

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
            'Wachstumssieger 2025',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < leaders.length; i++) ...[
            _LeaderBar(leader: leaders[i]),
            if (i < leaders.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _LeaderBar extends StatelessWidget {
  const _LeaderBar({required this.leader});

  final GrowthLeader leader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              leader.region,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              leader.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Stack(
            children: [
              Container(
                height: 6,
                color: AppColors.textPrimary.withValues(alpha: 0.1),
              ),
              FractionallySizedBox(
                widthFactor: leader.fraction.clamp(0.0, 1.0),
                child: Container(
                  height: 6,
                  color: leader.highlight
                      ? AppColors.darkGreen
                      : AppColors.lightGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Daten konnten nicht geladen werden.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: AppColors.darkGreen),
              child: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }
}
