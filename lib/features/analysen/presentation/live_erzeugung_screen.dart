import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';
import 'widgets/bar_chart.dart';
import 'widgets/gauge.dart';

class LiveErzeugungScreen extends ConsumerWidget {
  const LiveErzeugungScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveErzeugungProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: live.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(liveErzeugungProvider),
          ),
          data: (data) => _content(data),
        ),
      ),
    );
  }

  Widget _content(LiveErzeugung data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(title: 'Live-Erzeugung', subtitle: data.subtitle),
          const SizedBox(height: 16),
          _GaugeCard(data: data),
          const SizedBox(height: 16),
          _DiagrammCard(data: data),
          const SizedBox(height: 16),
          _StrompreisCard(data: data),
        ],
      ),
    );
  }
}

class _LiveApiPill extends StatelessWidget {
  const _LiveApiPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDDEDE2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'Live-API',
        style: TextStyle(fontSize: 9.5, letterSpacing: 0.4, color: Color(0xFF2D6E45)),
      ),
    );
  }
}

class _GaugeCard extends StatelessWidget {
  const _GaugeCard({required this.data});

  final LiveErzeugung data;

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
        children: [
          Row(
            children: const [
              Text(
                'Jetzt',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Spacer(),
              _LiveApiPill(),
            ],
          ),
          const SizedBox(height: 8),
          Gauge(
            fraction: data.gaugeFraction,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.gaugeValue,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  data.gaugeUnit,
                  style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: data.capacityLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                const TextSpan(
                  text: ' der installierten Leistung',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0x1A1F2A24), height: 1),
          const SizedBox(height: 10),
          Text(
            data.consumptionValue,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.consumptionSub,
            style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _DiagrammCard extends StatelessWidget {
  const _DiagrammCard({required this.data});

  final LiveErzeugung data;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Tagesverlauf',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text('letzte 24 h',
                  style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            data.chartUnit,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          BarChart(
            values: data.today,
            maxValue: data.todayMax,
            highlightIndex: data.currentIndex,
            tooltip: data.currentTooltip,
            yLabels: data.yLabels,
            xLabels: data.xLabels,
          ),
        ],
      ),
    );
  }
}

class _StrompreisCard extends StatelessWidget {
  const _StrompreisCard({required this.data});

  final LiveErzeugung data;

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
          Row(
            children: const [
              Expanded(
                child: Text(
                  'Effekt auf den Strompreis',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _LiveApiPill(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                data.priceValue,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                data.priceUnit,
                style: const TextStyle(fontSize: 11, color: AppColors.darkGreen),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              data.priceReduction,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.priceBodyPre,
            style: const TextStyle(fontSize: 11, height: 1.45, color: Colors.black),
          ),
          const SizedBox(height: 10),
          Text(
            data.priceDisclaimer,
            style: const TextStyle(
              fontSize: 9.5,
              height: 1.4,
              fontStyle: FontStyle.italic,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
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
