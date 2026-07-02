import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/windparks_models.dart';
import 'widgets/park_dashboard_scaffold.dart';
import 'windparks_providers.dart';

class ParkSizeScreen extends ConsumerWidget {
  const ParkSizeScreen({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(parkSizeProvider(parkId));

    return size.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.beige,
        body: Center(child: WindradLoader()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: _ErrorView(
            onRetry: () => ref.invalidate(parkSizeProvider(parkId)),
          ),
        ),
      ),
      data: (data) => ParkDashboardScaffold(
        parkId: parkId,
        parkName: data.parkName,
        parkSubtitle: data.parkSubtitle,
        activeTab: 2,
        recentSummary: WindparkSummary.fromDashboard(
          id: parkId,
          name: data.parkName,
          subtitle: data.parkSubtitle,
          saved: ref.watch(isParkSavedProvider(parkId)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.available)
              _MassstabCard(data: data)
            else
              _UnavailableCard(
                title: data.unavailableTitle ?? 'Kein Größenvergleich möglich',
                body: data.unavailableBody ?? '',
              ),
            const SizedBox(height: 16),
            const _InfoCard(
              title: 'Warum sind die so hoch?',
              body:
                  'In rund 100 Metern Höhe weht der Wind stärker und '
                  'gleichmäßiger – die Höhe sorgt für mehr sauberen Strom '
                  'pro Windrad.',
            ),
            const SizedBox(height: 16),
            _SichtCard(distances: data.distances),
            const SizedBox(height: 16),
            const _InfoCard(
              title: "Aus der Ferne wird's klein",
              body:
                  'Aus der Nähe wirken Windräder mächtig, doch mit der '
                  'Entfernung schrumpfen sie schnell – ab wenigen Kilometern '
                  'fast bis zum Horizont.',
              // Hintergrund wie der MaStR-Marker (statt Blau).
              background: Color(0xFFDCE9F4),
              foreground: AppColors.textPrimary,
              iconTile: AppColors.darkGreen,
            ),
          ],
        ),
      ),
    );
  }
}

const _warnBg = Color(0xFFFBF6E6);
const _warnBorder = Color(0xFFC5AE6E);
const _warnTitle = Color(0xFF5A461A);
const _warnBody = Color(0xFF6B5520);

String _buildingAsset(String kind) {
  switch (kind) {
    case 'brandenburger':
      return 'assets/images/gebaeude_brandenburger.svg';
    case 'hochhaus':
      return 'assets/images/gebaeude_hochhaus.svg';
    case 'dom':
      return 'assets/images/gebaeude_dom.svg';
    default:
      return 'assets/images/windrad.svg';
  }
}

Color _labelColor(String kind) {
  switch (kind) {
    case 'hochhaus':
      return AppColors.blue;
    case 'turbine':
      return AppColors.darkGreen;
    case 'dom':
      return AppColors.lightGreen;
    default:
      return AppColors.textPrimary;
  }
}

class _MassstabCard extends StatelessWidget {
  const _MassstabCard({required this.data});

  final ParkSize data;

  @override
  Widget build(BuildContext context) {
    const chartHeight = 150.0;
    // Platz über dem höchsten Objekt für dessen Höhen-Label reservieren,
    // damit z.B. der Kölner Dom nicht oben abgeschnitten wird.
    const labelSpace = 26.0;
    final maxMeters = data.buildings
        .map((b) => b.heightMeters)
        .fold<int>(1, (a, b) => a > b ? a : b);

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
            children: [
              const Expanded(
                child: Text(
                  'Maßstabsvergleich',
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
          const SizedBox(height: 8),
          Text(
            data.turbineSpec!,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.textPrimary, width: 1.6),
              ),
            ),
            child: SizedBox(
              height: chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final b in data.buildings)
                    Expanded(
                      child: _BuildingColumn(
                        building: b,
                        pixelHeight:
                            b.heightMeters /
                            maxMeters *
                            (chartHeight - labelSpace),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final b in data.buildings)
                Expanded(
                  child: Text(
                    b.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.3,
                      fontWeight: b.highlight
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: b.highlight
                          ? AppColors.darkGreen
                          : AppColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BuildingColumn extends StatelessWidget {
  const _BuildingColumn({required this.building, required this.pixelHeight});

  final ScaleBuilding building;
  final double pixelHeight;

  @override
  Widget build(BuildContext context) {
    final isTurbine = building.kind == 'turbine';
    return Align(
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              building.heightLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _labelColor(building.kind),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // ColoredBox als Paint-Anker: flutter_svg zeichnet das SVG im
          // Web-Build hier sonst nicht (deckender Kartenhintergrund -> unsichtbar).
          SizedBox(
            height: pixelHeight,
            width: double.infinity,
            child: ColoredBox(
              color: AppColors.white,
              child: SvgPicture.asset(
                _buildingAsset(building.kind),
                fit: BoxFit.contain,
                colorFilter: isTurbine
                    ? const ColorFilter.mode(
                        AppColors.darkGreen,
                        BlendMode.srcIn,
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SichtCard extends StatelessWidget {
  const _SichtCard({required this.distances});

  final List<DistanceView> distances;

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
            'Sicht-Größe aus Entfernung',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 95,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final d in distances)
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: (d.scale * 95).clamp(12.0, 95.0),
                        width: double.infinity,
                        // ColoredBox als Paint-Anker (siehe _BuildingColumn).
                        child: ColoredBox(
                          color: AppColors.white,
                          child: SvgPicture.asset(
                            'assets/images/windrad.svg',
                            fit: BoxFit.contain,
                            colorFilter: const ColorFilter.mode(
                              AppColors.darkGreen,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final d in distances)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        d.label,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.note,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Erklärende Info-Karte (allgemeines Wissen, für jeden Park gleich): füllt den
/// Größe-Tab und ordnet die Anlagengröße ein.
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.body,
    this.background = AppColors.darkGreen,
    this.foreground = AppColors.textOnDark,
    this.iconTile = AppColors.lightGreen,
  });

  final String title;
  final String body;
  final Color background;
  final Color foreground;
  final Color iconTile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconTile,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lightbulb_outline,
              size: 20,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: foreground,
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

/// Cremefarbene Hinweisbox, wenn der Maßstabsvergleich mangels Nabenhöhe
/// nicht dargestellt werden kann.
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
