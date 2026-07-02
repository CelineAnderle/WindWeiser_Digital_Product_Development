import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/analytics_models.dart';
import 'analytics_providers.dart';

const _warteBg = Color(0xFFF8E9CC);
const _warteText = Color(0xFFA65F22);

class MitInvestierenScreen extends ConsumerWidget {
  const MitInvestierenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(investProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) =>
              _ErrorView(onRetry: () => ref.invalidate(investProvider)),
          data: (d) => _content(d),
        ),
      ),
    );
  }

  Widget _content(InvestData d) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(title: 'Mit-Investieren', subtitle: d.subtitle),
          const SizedBox(height: 16),
          _InfoCard(d: d),
          const SizedBox(height: 16),
          const Text(
            'WARUM SICH DAS LOHNT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          _BenefitsCard(benefits: d.benefits),
          const SizedBox(height: 16),
          _Filters(filters: d.filters),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                d.projectsLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                d.sortLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final p in d.projects) ...[
            _ProjectCard(p: p),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.d});

  final InvestData d;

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
          const Text(
            'BÜRGERENERGIE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.4,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.infoTitle,
            style: const TextStyle(
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.infoBody,
            style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard({required this.benefits});

  final List<InvestBenefit> benefits;

  static IconData _icon(String key) {
    switch (key) {
      case 'euro':
        return Icons.payments_outlined;
      case 'home':
        return Icons.home_work_outlined;
      case 'people':
        return Icons.groups_outlined;
      case 'globe':
        return Icons.public_outlined;
      default:
        return Icons.verified_user_outlined;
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
        children: [
          for (var i = 0; i < benefits.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: i < benefits.length - 1
                  ? const BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: Color(0x1A1F2A24), width: 0.8),
                      ),
                    )
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_icon(benefits[i].icon),
                        size: 20, color: AppColors.darkGreen),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          benefits[i].title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          benefits[i].desc,
                          style: const TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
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

class _Filters extends StatelessWidget {
  const _Filters({required this.filters});

  final List<String> filters;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < filters.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: i == 0 ? AppColors.darkGreen : AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                filters[i],
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: i == 0 ? AppColors.white : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.p});

  final InvestProject p;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textPrimary.withValues(alpha: 0.1), width: 0.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _pill(p.type, AppColors.darkGreen.withValues(alpha: 0.13),
                  AppColors.darkGreen),
              const SizedBox(width: 8),
              _pill(
                p.status,
                p.waitlist ? _warteBg : AppColors.darkGreen.withValues(alpha: 0.08),
                p.waitlist ? _warteText : AppColors.darkGreen,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            p.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            p.location,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${p.raised} / ${p.goal}',
                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
              ),
              Text(
                p.percentLabel,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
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
                  widthFactor: p.fraction.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    color: p.waitlist ? AppColors.brown : AppColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x1A1F2A24), width: 0.8)),
            ),
            child: Row(
              children: [
                _kz(p.minInvest, 'ab'),
                _kz(p.yieldPa, 'p. a.'),
                _kz(p.members, 'Mitglieder'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _projectButton(),
        ],
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: fg,
        ),
      ),
    );
  }

  Widget _kz(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _projectButton() {
    if (p.waitlist) {
      return Container(
        width: double.infinity,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.textPrimary.withValues(alpha: 0.2)),
        ),
        child: const Text(
          'Auf Warteliste setzen',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'Beteiligung prüfen',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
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
