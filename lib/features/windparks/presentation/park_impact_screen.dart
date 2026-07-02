import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/windparks_models.dart';
import 'widgets/park_dashboard_scaffold.dart';
import 'windparks_providers.dart';

const _warnBg = Color(0xFFFBF6E6);
const _warnBorder = Color(0xFFC5AE6E);
const _warnTitle = Color(0xFF5A461A);
const _warnBody = Color(0xFF6B5520);

class ParkImpactScreen extends ConsumerWidget {
  const ParkImpactScreen({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final impact = ref.watch(parkImpactProvider(parkId));

    return impact.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.beige,
        body: Center(child: WindradLoader()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: _ErrorView(
            onRetry: () => ref.invalidate(parkImpactProvider(parkId)),
          ),
        ),
      ),
      data: (data) => ParkDashboardScaffold(
        parkId: parkId,
        parkName: data.parkName,
        parkSubtitle: data.parkSubtitle,
        activeTab: 1,
        recentSummary: WindparkSummary.fromDashboard(
          id: parkId,
          name: data.parkName,
          subtitle: data.parkSubtitle,
          saved: ref.watch(isParkSavedProvider(parkId)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WarnhinweisCard(title: data.warningTitle, body: data.warningBody),
            if (data.available) ...[
              const SizedBox(height: 16),
              _GemeindeCard(data: data),
              const SizedBox(height: 16),
              _FinanzielleVorteile(
                heading: data.financeHeading!,
                items: data.financeItems,
              ),
              const SizedBox(height: 16),
              _WusstestDuCard(text: data.funFact!),
            ],
          ],
        ),
      ),
    );
  }
}

class _WarnhinweisCard extends StatelessWidget {
  const _WarnhinweisCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _warnBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warnBorder, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _warnBorder,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  '!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: _warnTitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(fontSize: 12, height: 1.2, color: _warnBody),
          ),
        ],
      ),
    );
  }
}

class _GemeindeCard extends StatelessWidget {
  const _GemeindeCard({required this.data});

  final ParkImpact data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.communityLabel!,
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 0.4,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.communityAmount!,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.6,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.communityNote!,
            style: const TextStyle(
              fontSize: 11,
              height: 1.2,
              color: AppColors.textOnDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanzielleVorteile extends StatelessWidget {
  const _FinanzielleVorteile({required this.heading, required this.items});

  final String heading;
  final List<FinanceItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < items.length; i++) ...[
          _FinanceCard(item: items[i]),
          if (i < items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _FinanceCard extends StatelessWidget {
  const _FinanceCard({required this.item});

  final FinanceItem item;

  IconData get _icon {
    switch (item.icon) {
      case 'home':
        return Icons.home_outlined;
      case 'tree':
        return Icons.park_outlined;
      case 'screen':
        return Icons.desktop_windows_outlined;
      default:
        return Icons.eco_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.darkGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, size: 20, color: AppColors.darkGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.2,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WusstestDuCard extends StatelessWidget {
  const _WusstestDuCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.eco, size: 16, color: AppColors.darkGreen),
          const SizedBox(width: 16),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Wusstest du? ',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text: text,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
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
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
              ),
              child: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }
}
