import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/windparks_models.dart';
import 'windparks_providers.dart';

/// Ergebnis der GPS-Umkreissuche: alle Windparks im 5-km-Umkreis um die
/// ermittelte Position. Tippen öffnet das Park-Dashboard.
class UmkreisScreen extends ConsumerWidget {
  const UmkreisScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coords = (lat: latitude, lng: longitude);
    final parks = ref.watch(parksNearbyProvider(coords));

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: parks.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(parksNearbyProvider(coords)),
          ),
          data: (list) => _content(list),
        ),
      ),
    );
  }

  Widget _content(List<NearbyPark> parks) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(title: 'Windparks in deiner Nähe'),
          const SizedBox(height: 6),
          Text(
            parks.isEmpty
                ? 'Im 5-km-Umkreis deiner Position liegt kein Windpark.'
                : '${parks.length} ${parks.length == 1 ? 'Windpark' : 'Windparks'} im 5-km-Umkreis',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          if (parks.isEmpty)
            _EmptyState(latitude: latitude, longitude: longitude)
          else
            for (final park in parks) ...[
              _ParkCard(park: park),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _ParkCard extends StatelessWidget {
  const _ParkCard({required this.park});

  final NearbyPark park;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/windparks/park/${park.id}/live'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SvgPicture.asset(
                  'assets/icons/ic_windrad.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    AppColors.darkGreen,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      park.name,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            // Auf 0 gerundete Distanz heißt "unter 1 km"
                            // (echte GPS-Distanz, kein Platzhalter).
                            '${park.location} · '
                            '${park.distanceKm > 0 ? '${park.distanceKm} km' : '<1 km'}',
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends ConsumerWidget {
  const _EmptyState({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            'Keine Windparks im 5-km-Umkreis.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Du kannst dir stattdessen den nächstgelegenen Windpark anzeigen lassen.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                final nearest = await ref
                    .read(windparksRepositoryProvider)
                    .fetchNearestPark(
                      latitude: latitude,
                      longitude: longitude,
                    );
                if (context.mounted) {
                  context.push('/windparks/park/${nearest.id}/live');
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Nächstgelegenen Park anzeigen'),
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
              'Umkreissuche fehlgeschlagen.',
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
