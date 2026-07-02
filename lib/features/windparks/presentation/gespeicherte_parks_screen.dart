import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/windparks_models.dart';
import 'windparks_providers.dart';

class GespeicherteParksScreen extends ConsumerWidget {
  const GespeicherteParksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedParksProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: saved.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) =>
              _ErrorView(onRetry: () => ref.invalidate(savedParksProvider)),
          data: (parks) => _content(parks),
        ),
      ),
    );
  }

  Widget _content(List<SavedPark> parks) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeader(title: 'Gespeicherte Parks'),
          const SizedBox(height: 16),
          if (parks.isEmpty)
            const _EmptyState()
          else
            for (final park in parks) ...[
              _SavedParkCard(park: park),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SavedParkCard extends ConsumerWidget {
  const _SavedParkCard({required this.park});

  final SavedPark park;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  color: AppColors.blue.withValues(alpha: 0.3),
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
                    Text(
                      park.region,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        // Entfernung nur zeigen, wenn sie real berechnet wurde.
                        // Ohne Nutzerstandort liefert das Backend 0 km – das
                        // wäre eine irreführende Platzhalter-Angabe.
                        if (park.distanceKm > 0) ...[
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${park.distanceKm} km',
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Text(
                          '${park.turbineCount} '
                          '${park.turbineCount == 1 ? 'Anlage' : 'Anlagen'}',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => ref
                    .read(windparksActionsProvider)
                    .toggleSaved(park.toSummary(saved: true)),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.bookmark,
                    size: 20,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Du hast noch keine Windparks gespeichert.',
        style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textMuted),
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
