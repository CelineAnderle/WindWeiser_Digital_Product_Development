import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/windparks_models.dart';
import 'widgets/park_dashboard_scaffold.dart';
import 'windparks_providers.dart';

class ParkTechScreen extends ConsumerStatefulWidget {
  const ParkTechScreen({super.key, required this.parkId});

  final String parkId;

  @override
  ConsumerState<ParkTechScreen> createState() => _ParkTechScreenState();
}

class _ParkTechScreenState extends ConsumerState<ParkTechScreen> {
  String? _expandedId;

  @override
  Widget build(BuildContext context) {
    final tech = ref.watch(parkTechProvider(widget.parkId));

    return tech.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.beige,
        body: Center(child: WindradLoader()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: _ErrorView(
            onRetry: () => ref.invalidate(parkTechProvider(widget.parkId)),
          ),
        ),
      ),
      data: (data) => ParkDashboardScaffold(
        parkId: widget.parkId,
        parkName: data.parkName,
        parkSubtitle: data.parkSubtitle,
        activeTab: 3,
        recentSummary: WindparkSummary.fromDashboard(
          id: widget.parkId,
          name: data.parkName,
          subtitle: data.parkSubtitle,
          saved: ref.watch(isParkSavedProvider(widget.parkId)),
          turbineCount: data.turbineCount,
        ),
        child: data.types.isEmpty
            ? const _EmptyState()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoCard(
                    typeCount: data.typeCount,
                    turbineCount: data.turbineCount,
                  ),
                  const SizedBox(height: 8),
                  for (final type in data.types) ...[
                    _TypeCard(
                      type: type,
                      expanded: type.id == _expandedId,
                      onTap: () => setState(
                        () => _expandedId = type.id == _expandedId
                            ? null
                            : type.id,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.typeCount, required this.turbineCount});

  final int typeCount;
  final int turbineCount;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(
      fontSize: 11,
      height: 1.45,
      color: AppColors.textMuted,
    );
    const bold = TextStyle(
      fontSize: 11,
      height: 1.45,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    );
    final typenWort = typeCount == 1 ? 'Anlagentyp' : 'Anlagentypen';
    final raederWort = turbineCount == 1 ? 'Windrad' : 'Windrädern';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x1A1F2A24), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Dieser Park kombiniert ', style: muted),
                  TextSpan(text: '$typeCount $typenWort', style: bold),
                  const TextSpan(text: ' mit insgesamt ', style: muted),
                  TextSpan(text: '$turbineCount $raederWort', style: bold),
                  const TextSpan(
                    text: '. Tippe auf einen Typ für Details.',
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          const _MaStRPill(),
        ],
      ),
    );
  }
}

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

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.expanded,
    required this.onTap,
  });

  final TurbineType type;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final anlagen = '${type.count} ${type.count == 1 ? 'Anlage' : 'Anlagen'}';
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.beige,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/ic_windrad.svg',
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.darkGreen,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          type.name,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          type.manufacturer != null
                              ? '${type.manufacturer} · $anlagen'
                              : '$anlagen in diesem Park',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      '×${type.count}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) _TypeDetails(type: type),
        ],
      ),
    );
  }
}

class _TypeDetails extends StatelessWidget {
  const _TypeDetails({required this.type});

  final TurbineType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x1A1F2A24), width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'HERSTELLER',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const Spacer(),
              const _MaStRPill(),
            ],
          ),
          const SizedBox(height: 8),
          if (type.manufacturer != null)
            Text(
              type.manufacturer!,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            )
          else
            const _NotAvailable(),
          const SizedBox(height: 12),
          const Divider(color: Color(0x1A1F2A24), height: 1),
          const SizedBox(height: 12),
          const Text(
            'Spezifikationen',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          for (final spec in type.specs) _SpecRow(spec: spec),
          if (type.incomplete) ...[
            const SizedBox(height: 14),
            const _IncompleteNote(),
          ],
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.spec});

  final TurbineSpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x1A1F2A24), width: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            spec.label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              spec.value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotAvailable extends StatelessWidget {
  const _NotAvailable();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.beige,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'n. v.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Hersteller nicht im Register erfasst',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// Hinweisbox unter den Specs, wenn einzelne Angaben im MaStR fehlen.
/// Gleicher Stil wie die „Modellrechnung"-Box im Wirkung-Tab.
class _IncompleteNote extends StatelessWidget {
  const _IncompleteNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF6E6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC5AE6E), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFC5AE6E),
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
              'Einige Detailangaben zu dieser Anlage sind im MaStR nicht '
              'hinterlegt.',
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                color: Color(0xFF6B5520),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Park ohne gebaute Anlagen (z.B. reiner Planungspark).
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x1A1F2A24), width: 0.8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: AppColors.textMuted),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Für diesen Park sind noch keine Anlagen errichtet. Sobald '
              'Anlagen gebaut werden, erscheinen hier die technischen Details.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textMuted,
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
