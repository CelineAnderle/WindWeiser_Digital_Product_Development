import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/windparks_models.dart';
import 'windparks_providers.dart';

class ParkDetailScreen extends ConsumerWidget {
  const ParkDetailScreen({
    super.key,
    required this.parkId,
    this.latitude,
    this.longitude,
  });

  final String parkId;
  final double? latitude;
  final double? longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = (id: parkId, latitude: latitude, longitude: longitude);
    final detail = ref.watch(parkDetailProvider(request));

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: detail.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(parkDetailProvider(request)),
          ),
          data: (data) => _content(context, ref, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, ParkDetail data) {
    final summary = WindparkSummary.fromParkDetail(
      data,
      saved: ref.watch(isParkSavedProvider(parkId)),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Toolbar(
            saved: summary.saved,
            onToggleSaved: () =>
                ref.read(windparksActionsProvider).toggleSaved(summary),
          ),
          const SizedBox(height: 16),
          _PhotoPlaceholder(label: data.photoLabel, status: data.status),
          const SizedBox(height: 16),
          Text(
            data.name,
            style: const TextStyle(
              fontSize: 24,
              height: 1.2,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${data.location} · ${data.distanceKm} km entfernt',
            style: const TextStyle(
              fontSize: 13,
              height: 1.2,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          _StatsRow(data: data),
          const SizedBox(height: 12),
          _ProductionCard(data: data, parkId: parkId),
          const SizedBox(height: 12),
          _FunFactCard(text: data.funFact),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.saved, required this.onToggleSaved});

  final bool saved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CircleBackButton(onTap: () => context.pop()),
        Row(
          children: [
            _CircleIconButton(
              icon: Icons.share_outlined,
              background: AppColors.white,
              foreground: AppColors.textPrimary,
              onTap: () {},
            ),
            const SizedBox(width: 12),
            _CircleIconButton(
              icon: saved ? Icons.bookmark : Icons.bookmark_border,
              background: AppColors.darkGreen,
              foreground: AppColors.white,
              onTap: onToggleSaved,
            ),
          ],
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: foreground),
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.label, required this.status});

  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 149,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.lightGreen.withValues(alpha: 0.67),
          width: 0.8,
        ),
      ),
      child: CustomPaint(
        painter: _StripePainter(),
        child: Stack(
          children: [
            Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.5,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            Positioned(
              left: 9,
              bottom: 9,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.darkGreen,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.lightGreen.withValues(alpha: 0.18),
    );
    final stripe = Paint()
      ..color = AppColors.lightGreen.withValues(alpha: 0.28)
      ..strokeWidth = 6;
    const gap = 18.0;
    for (double x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.data});

  final ParkDetail data;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          value: '${data.turbineCount}',
          label: data.turbineCount == 1 ? 'Anlage' : 'Anlagen',
        ),
        const SizedBox(width: 16),
        _StatCard(value: '${data.capacityMw} MW', label: 'Leistung'),
        const SizedBox(width: 16),
        _StatCard(value: data.householdsLabel, label: 'Haushalte'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                height: 1.2,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductionCard extends StatelessWidget {
  const _ProductionCard({required this.data, required this.parkId});

  final ParkDetail data;
  final String parkId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.go('/windparks/park/$parkId/live'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Leistung heute',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Live',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Erzeugte Leistung in MW',
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 90,
                child: _BarChart(
                  values: data.todayProduction,
                  maxValue: data.productionMaxMw,
                  highlightIndex: data.currentIndex,
                ),
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(left: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '00:00',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      '12:00',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'jetzt',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Schlankes Balkendiagramm mit Y-Achse (0 / max÷2 / max) und hervorgehobenem
/// „jetzt"-Balken. Kein externes Chart-Paket nötig.
class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.values,
    required this.maxValue,
    required this.highlightIndex,
  });

  final List<double> values;
  final double maxValue;
  final int highlightIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Y-Achse
        SizedBox(
          width: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _axisLabel(maxValue),
              const Spacer(),
              _axisLabel(maxValue / 2),
              const Spacer(),
              _axisLabel(0),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Container(
                        height:
                            (values[i] / maxValue).clamp(0.0, 1.0).toDouble() *
                            h,
                        decoration: BoxDecoration(
                          color: i == highlightIndex
                              ? AppColors.darkGreen
                              : AppColors.lightGreen,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _axisLabel(double value) {
    return Text(
      value.toStringAsFixed(0),
      style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
    );
  }
}

class _FunFactCard extends StatelessWidget {
  const _FunFactCard({required this.text});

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
              'Park konnte nicht geladen werden.',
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
