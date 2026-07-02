import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';
import 'widgets/donut.dart';

const _hinweisBg = Color(0xFFFBF6E6);
const _hinweisBorder = Color(0xFFC5AE6E);
const _hinweisTitle = Color(0xFF5A461A);
const _hinweisBody = Color(0xFF6B5520);

class BuergerenergieScreen extends ConsumerWidget {
  const BuergerenergieScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(buergerenergieProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) =>
              _ErrorView(onRetry: () => ref.invalidate(buergerenergieProvider)),
          data: (d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BuergerenergieAnteil d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(title: 'Bürgerenergie', subtitle: d.subtitle),
          const SizedBox(height: 16),
          _DonutCard(d: d),
          const SizedBox(height: 16),
          _BreakdownCard(items: d.breakdown),
          const SizedBox(height: 16),
          const _MethodikHinweisCard(),
          const SizedBox(height: 16),
          _FunFactCard(d: d),
          const SizedBox(height: 16),
          Material(
            color: AppColors.lightGreen.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => context.go('/analysen/investieren'),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                child: const Text(
                  'In Bürgerwind investieren ›',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutCard extends StatelessWidget {
  const _DonutCard({required this.d});

  final BuergerenergieAnteil d;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Donut(
            fraction: d.donutFraction,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  d.centerValue,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                Text(
                  d.centerSub,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text.rich(
            textAlign: TextAlign.center,
            TextSpan(
              children: [
                TextSpan(
                  text: '${d.summaryValue} ',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: d.summaryText,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: AppColors.textPrimary,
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

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.items});

  final List<OwnershipSlice> items;

  static Color _color(String c) {
    switch (c) {
      case 'green':
        return AppColors.darkGreen;
      case 'lightGreen':
        return AppColors.lightGreen;
      case 'blue':
        return AppColors.blue;
      case 'brown':
        return AppColors.brown;
      case 'grey':
        // Identisch zum hellgrauen Donut-Ring (Rest-Anteil "Übrige Parks").
        return AppColors.textPrimary.withValues(alpha: 0.08);
      default:
        return AppColors.textMuted;
    }
  }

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
            'Aufschlüsselung',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < items.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: i < items.length - 1
                  ? const BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: Color(0x1A1F2A24), width: 0.8),
                      ),
                    )
                  : null,
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _color(items[i].color),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          items[i].name,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          items[i].anlagen,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    items[i].percent,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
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

class _FunFactCard extends StatelessWidget {
  const _FunFactCard({required this.d});

  final BuergerenergieAnteil d;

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
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: d.funFactPre,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
                TextSpan(
                  text: d.funFactBold,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                TextSpan(
                  text: d.funFactRest,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
          if (d.funFactSource.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              d.funFactSource,
              style: const TextStyle(fontSize: 11, color: AppColors.white),
            ),
          ],
        ],
      ),
    );
  }
}

class _MethodikHinweisCard extends StatelessWidget {
  const _MethodikHinweisCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _hinweisBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _hinweisBorder, width: 0.8),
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
                  color: _hinweisBorder,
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
              const Expanded(
                child: Text(
                  'Der Bürgerhand-Anteil basiert auf Hochrechnungen',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: _hinweisTitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Der Wert ist eine namensbasierte Schätzung, kein amtlicher '
            'Eigentümernachweis.',
            style: TextStyle(fontSize: 12, height: 1.3, color: _hinweisBody),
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
