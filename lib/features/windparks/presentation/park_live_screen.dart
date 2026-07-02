import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/windparks_models.dart';
import 'widgets/park_dashboard_scaffold.dart';
import 'windparks_providers.dart';

const _brown = Color(0xFF8B6A4A);
const _tan = Color(0xFFE8DDD0);
const _warnBg = Color(0xFFFBF6E6);
const _warnBorder = Color(0xFFC5AE6E);
const _warnTitle = Color(0xFF5A461A);
const _warnBody = Color(0xFF6B5520);

String _de(double v, int decimals) =>
    v.toStringAsFixed(decimals).replaceAll('.', ',');

/// Erzeugung lesbar: < 1 MW in kW (z. B. „32 kW"), sonst MW mit einer Stelle.
(String, String) _erzeugung(double mw) {
  if (mw < 1) return ('${(mw * 1000).round()}', ' kW');
  return (_de(mw, 1), ' MW');
}

class ParkLiveScreen extends ConsumerWidget {
  const ParkLiveScreen({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(parkLiveProvider(parkId));

    return live.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.beige,
        body: Center(child: WindradLoader()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: _ErrorView(
            onRetry: () => ref.invalidate(parkLiveProvider(parkId)),
          ),
        ),
      ),
      data: (data) => ParkDashboardScaffold(
        parkId: parkId,
        parkName: data.parkName,
        parkSubtitle: data.parkSubtitle,
        activeTab: 0,
        recentSummary: WindparkSummary.fromDashboard(
          id: parkId,
          name: data.parkName,
          subtitle: data.parkSubtitle,
          saved: ref.watch(isParkSavedProvider(parkId)),
          turbineCount: data.statusTotal,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.available) ...[
              _ErzeugungCard(data: data),
              const SizedBox(height: 16),
              _HeuteCard(data: data),
              const SizedBox(height: 16),
            ] else ...[
              _UnavailableCard(
                title: data.unavailableTitle ?? 'Schätzung nicht verfügbar',
                body: data.unavailableBody ?? '',
              ),
              const SizedBox(height: 16),
            ],
            _AnlagenStatusCard(data: data),
          ],
        ),
      ),
    );
  }
}

class _ErzeugungCard extends StatelessWidget {
  const _ErzeugungCard({required this.data});

  final ParkLive data;

  @override
  Widget build(BuildContext context) {
    final (value, unit) = _erzeugung(data.currentMw!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFDDEDE2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              data.modelLabel ?? 'Live-Schätzung',
              style: const TextStyle(
                fontSize: 9.5,
                letterSpacing: 0.4,
                color: Color(0xFF2D6E45),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'ERZEUGUNG JETZT',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.4,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            // \u00A0 + \u2060 halten "3,8 m/s" als Einheit zusammen,
            // sonst bricht sie als "m/" + "s" um.
            '${data.capacityPercent} % der Anlagen-Nennleistung · '
            'Windgeschwindigkeit ${_de(data.windSpeed!, 1)}\u00A0m/\u2060s',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.3,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0x2EFFFFFF), height: 1),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MiniStat(
                  value: data.peopleSupplied!,
                  label: 'Einwohner werden gerade versorgt',
                ),
              ),
              Expanded(
                child: _MiniStat(
                  value: data.washingMachines!,
                  label: 'Waschmaschinen gleichzeitig',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            height: 1.2,
            color: AppColors.textOnDark,
          ),
        ),
      ],
    );
  }
}

class _HeuteCard extends StatelessWidget {
  const _HeuteCard({required this.data});

  final ParkLive data;

  @override
  Widget build(BuildContext context) {
    // Einheit wie in der Anzeige oben: < 1 MW in kW, sonst MW.
    final useKw = data.todayMaxMw! < 1;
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
                'Heute',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '0:00 – jetzt',
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Erzeugte Leistung in ${useKw ? 'kW' : 'MW'}',
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 70,
            child: _LiveBarChart(
              values: data.today!,
              maxValue: data.todayMaxMw!,
              currentIndex: data.currentIndex!,
              useKw: useKw,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // „jetzt" exakt unter den aktuellen Balken legen (gleiche
                // Balkenbreite/-abstände wie im Diagramm oben), auf einer
                // Zeile mit den Uhrzeit-Ankern.
                const gap = 4.0;
                const labelWidth = 34.0;
                const axisStyle = TextStyle(
                  fontSize: 9,
                  color: AppColors.textMuted,
                );
                final n = data.today!.length;
                final barWidth = (constraints.maxWidth - (n - 1) * gap) / n;
                final center =
                    data.currentIndex! * (barWidth + gap) + barWidth / 2;
                final left = (center - labelWidth / 2).clamp(
                  0.0,
                  constraints.maxWidth - labelWidth,
                );
                final nowFraction = center / constraints.maxWidth;

                // Den Uhrzeit-Anker ausblenden, der zu nah an „jetzt" liegt.
                final anchors = [
                  for (final h in const [0, 6, 12, 18, 24])
                    (h / 24 - nowFraction).abs() < 0.08
                        ? ''
                        : h.toString().padLeft(2, '0'),
                ];

                return SizedBox(
                  height: 12,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final label in anchors)
                            Text(label, style: axisStyle),
                        ],
                      ),
                      Positioned(
                        left: left,
                        top: 0,
                        bottom: 0,
                        width: labelWidth,
                        child: const Center(
                          child: Text(
                            'jetzt',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Uhrzeit',
              style: TextStyle(fontSize: 9.5, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBarChart extends StatelessWidget {
  const _LiveBarChart({
    required this.values,
    required this.maxValue,
    required this.currentIndex,
    required this.useKw,
  });

  final List<double> values;
  final double maxValue;
  final int currentIndex;
  final bool useKw;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _label(maxValue),
              const Spacer(),
              _label(maxValue / 2),
              const Spacer(),
              _label(0),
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
                      // Verlauf endet bei „jetzt"; künftige Stunden bleiben leer.
                      child: i > currentIndex
                          ? const SizedBox.shrink()
                          : Container(
                              height:
                                  (values[i] / maxValue)
                                      .clamp(0.0, 1.0)
                                      .toDouble() *
                                  h,
                              decoration: BoxDecoration(
                                color: _barColor(i),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(3),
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

  Color _barColor(int i) =>
      i == currentIndex ? AppColors.darkGreen : AppColors.lightGreen;

  // value ist in MW; im kW-Modus für die Achsenbeschriftung umrechnen.
  Widget _label(double value) => Text(
    useKw ? (value * 1000).round().toString() : value.toStringAsFixed(0),
    style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
  );
}

class _AnlagenStatusCard extends StatelessWidget {
  const _AnlagenStatusCard({required this.data});

  final ParkLive data;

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
            'Anlagen-Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${data.statusTotal} ${data.statusTotal == 1 ? 'Anlage' : 'Anlagen'} gesamt',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatusTile(
                  background: AppColors.darkGreen.withValues(alpha: 0.1),
                  iconColor: AppColors.darkGreen,
                  count: '${data.statusOperating}',
                  countColor: AppColors.darkGreen,
                  label: 'In Betrieb',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusTile(
                  background: AppColors.brown,
                  iconColor: AppColors.darkGreen,
                  overlay: Icons.schedule,
                  count: '${data.statusPlanned}',
                  countColor: AppColors.darkGreen,
                  label: 'In Planung',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatusTile(
                  background: AppColors.textMuted.withValues(alpha: 0.13),
                  iconColor: AppColors.textMuted,
                  count: '${data.statusTempOff}',
                  countColor: AppColors.textMuted,
                  label: 'Vorüb. stillgelegt',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusTile(
                  background: _tan,
                  iconColor: _brown,
                  overlay: Icons.close,
                  count: '${data.statusPermOff}',
                  countColor: _brown,
                  label: 'Endgültig stillgelegt',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.background,
    required this.iconColor,
    required this.count,
    required this.countColor,
    required this.label,
    this.overlay,
  });

  final Color background;
  final Color iconColor;
  final String count;
  final Color countColor;
  final String label;
  final IconData? overlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: SvgPicture.asset(
                    'assets/icons/ic_windrad.svg',
                    width: 40,
                    height: 40,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  ),
                ),
                if (overlay != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Icon(overlay, size: 16, color: iconColor),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              height: 1,
              fontWeight: FontWeight.bold,
              color: countColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Cremefarbene Warnbox (wie im Wirkung-Tab), wenn die Erzeugung mangels
/// Standort-/Anlagendaten nicht hochgerechnet werden kann.
class _UnavailableCard extends StatelessWidget {
  const _UnavailableCard({required this.title, required this.body});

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
            style: const TextStyle(fontSize: 12, height: 1.3, color: _warnBody),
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
              'Live-Daten konnten nicht geladen werden.',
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
