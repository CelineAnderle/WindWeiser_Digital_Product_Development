import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';

const _gold = Color(0xFFC5AE6E);

Color _color(String c) {
  switch (c) {
    case 'green':
      return AppColors.darkGreen;
    case 'lightGreen':
      return AppColors.lightGreen;
    case 'blue':
      return AppColors.blue;
    case 'gold':
      return _gold;
    case 'brown':
      return AppColors.brown;
    default:
      return AppColors.textMuted;
  }
}

class HerstellerLandschaftScreen extends ConsumerWidget {
  const HerstellerLandschaftScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(herstellerProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) =>
              _ErrorView(onRetry: () => ref.invalidate(herstellerProvider)),
          data: (d) => _content(d),
        ),
      ),
    );
  }

  Widget _content(HerstellerLandschaft d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(title: 'Hersteller-Landschaft', subtitle: d.subtitle),
          const SizedBox(height: 16),
          _UebersichtCard(d: d),
          const SizedBox(height: 16),
          _TypesCard(d: d),
          const SizedBox(height: 16),
          _PowerClassCard(d: d),
        ],
      ),
    );
  }
}

/// Kleines „MaStR"-Quellen-Label, wie in der Übersichts-Card.
class _MaStRPill extends StatelessWidget {
  const _MaStRPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE9F4),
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
    );
  }
}

class _TypesCard extends StatelessWidget {
  const _TypesCard({required this.d});

  final HerstellerLandschaft d;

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
            children: const [
              Expanded(
                child: Text(
                  'Häufigste Anlagentypen',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _MaStRPill(),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Einzelmodelle nach Anzahl der Anlagen',
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          for (final t in d.types) _TypeRow(t: t),
        ],
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.t});

  final TurbineType t;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _color(t.color),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              t.name,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.count,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                t.gw,
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PowerClassCard extends StatelessWidget {
  const _PowerClassCard({required this.d});

  final HerstellerLandschaft d;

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
            children: const [
              Expanded(
                child: Text(
                  'Anlagen nach Leistungsklasse',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _MaStRPill(),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Verteilung der Anlagen im Bestand',
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          for (final p in d.powerClasses) _PowerClassRow(p: p),
        ],
      ),
    );
  }
}

class _PowerClassRow extends StatelessWidget {
  const _PowerClassRow({required this.p});

  final PowerClass p;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            child: Text(
              p.label,
              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0x11000000),
                borderRadius: BorderRadius.circular(99),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: p.fraction.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.percent,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  p.count,
                  style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UebersichtCard extends StatelessWidget {
  const _UebersichtCard({required this.d});

  final HerstellerLandschaft d;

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
            children: [
              const Expanded(
                child: Text(
                  'Top 5 + Sonstige',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE9F4),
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
          const SizedBox(height: 6),
          Text(
            d.bandLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppColors.darkGreen),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 32,
              child: Row(
                children: [
                  for (final m in d.manufacturers)
                    Expanded(
                      flex: m.weight,
                      child: Container(color: _color(m.color)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final m in d.manufacturers) _ManufacturerRow(m: m),
        ],
      ),
    );
  }
}

class _ManufacturerRow extends StatelessWidget {
  const _ManufacturerRow({required this.m});

  final Manufacturer m;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _color(m.color),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              m.name,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                m.percent,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                m.gw,
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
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
