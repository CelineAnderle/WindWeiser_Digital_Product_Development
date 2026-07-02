import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';
import 'widgets/sparkline.dart';

class AnalysenScreen extends ConsumerWidget {
  const AnalysenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(analyticsHubProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: hub.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(analyticsHubProvider),
          ),
          data: (data) => _content(context, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AnalyticsHub data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Bundesweite Analysen',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _HeadlineCard(data: data),
          const SizedBox(height: 16),
          const Text(
            'DASHBOARDS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < data.cards.length; i += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _DashboardTile(card: data.cards[i])),
                  const SizedBox(width: 15),
                  Expanded(
                    child: i + 1 < data.cards.length
                        ? _DashboardTile(card: data.cards[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            if (i + 2 < data.cards.length) const SizedBox(height: 15),
          ],
        ],
      ),
    );
  }
}

class _HeadlineCard extends StatelessWidget {
  const _HeadlineCard({required this.data});

  final AnalyticsHub data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Windkraft Deutschland',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.totalGw,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'installierte Gesamtleistung · nur onshore',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  data.trendLabel,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 34,
            width: double.infinity,
            child: Sparkline(
              values: data.sparkline,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({required this.card});

  final DashboardCard card;

  Color get _bg {
    switch (card.color) {
      case 'brown':
        return AppColors.brown;
      case 'lightGreen':
        return AppColors.lightGreen;
      case 'blue':
        return AppColors.blue;
      default:
        return AppColors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    const textColor = AppColors.textPrimary;
    return Material(
      color: _bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: card.route == null
            ? null
            : () => context.go('/analysen/${card.route}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _SourcePill(source: card.source),
                  const Spacer(),
                  Text('›', style: TextStyle(fontSize: 16, color: textColor)),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                card.value,
                style: TextStyle(
                  fontSize: 20,
                  height: 1.1,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.4,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                card.sub,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                card.title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                card.desc,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.35,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourcePill extends StatelessWidget {
  const _SourcePill({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final live = source == 'Live-API';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: live ? const Color(0xFFDDEDE2) : const Color(0xFFDCE9F4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        source,
        style: TextStyle(
          fontSize: 9.5,
          letterSpacing: 0.4,
          color: live ? const Color(0xFF2D6E45) : const Color(0xFF2E5A8A),
        ),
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
            const SizedBox(height: 8),
            const Text(
              'Läuft der Backend-Server (Port 8000)?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
