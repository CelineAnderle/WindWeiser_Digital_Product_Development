import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/nadeln_models.dart';
import 'nadeln_providers.dart';
import 'widgets/nadel_medallion.dart';
import 'widgets/nadeln_error.dart';

class BundeslandDetailScreen extends ConsumerWidget {
  const BundeslandDetailScreen({super.key, required this.bundeslandId});

  final String bundeslandId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bundeslandDetailProvider(bundeslandId));

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => NadelnError(
            onRetry: () =>
                ref.invalidate(bundeslandDetailProvider(bundeslandId)),
          ),
          data: (d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BundeslandDetail d) {
    final accent = d.tier == null ? AppColors.textMuted : tierColor(d.tier);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CircleBackButton(onTap: () => context.pop()),
          ),
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                NadelMedallion(
                  background: tierColor(d.tier),
                  icon: Icons.verified_outlined,
                  locked: d.tier == null,
                  size: 140,
                  radius: 28,
                ),
                const SizedBox(height: 16),
                Text(
                  d.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  d.tierLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  d.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _StufenCard(stufen: d.stufen),
          if (d.parks.isNotEmpty) ...[
            const SizedBox(height: 16),
            _ParksCard(parks: d.parks, parkCount: d.parkCount),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined, size: 18),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.darkGreen,
              side: BorderSide(
                color: AppColors.textPrimary.withValues(alpha: 0.12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            label: const Text(
              'Nadel teilen',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _StufenCard extends StatelessWidget {
  const _StufenCard({required this.stufen});

  final List<Stufe> stufen;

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
            'STUFEN',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < stufen.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _StufenRow(stufe: stufen[i]),
          ],
        ],
      ),
    );
  }
}

class _StufenRow extends StatelessWidget {
  const _StufenRow({required this.stufe});

  final Stufe stufe;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: stufe.unlocked ? 1 : 0.45,
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: tierColor(stufe.tier),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stufe.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  stufe.threshold,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (stufe.unlocked)
            Row(
              children: [
                const Icon(Icons.check, size: 16, color: AppColors.darkGreen),
                if (stufe.date != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    stufe.date!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ParksCard extends StatelessWidget {
  const _ParksCard({required this.parks, required this.parkCount});

  final List<VisitedPark> parks;
  final int parkCount;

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
              const Text(
                'BESUCHTE PARKS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                '$parkCount',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final p in parks) ...[
            _ParkRow(park: p),
            const SizedBox(height: 10),
          ],
          if (parkCount > parks.length)
            Center(
              child: Text(
                'Alle $parkCount Parks anzeigen',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGreen,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ParkRow extends StatelessWidget {
  const _ParkRow({required this.park});

  final VisitedPark park;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SvgPicture.asset(
            'assets/icons/ic_windrad.svg',
            width: 18,
            height: 18,
            colorFilter:
                const ColorFilter.mode(AppColors.darkGreen, BlendMode.srcIn),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                park.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                park.subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
