import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/device_location_service.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import 'windparks_providers.dart';

/// Ladebildschirm für die GPS-Suche.
///
/// Die App fragt bei Bedarf die Standortberechtigung an, ermittelt die aktuelle
/// Position und öffnet danach den nächstgelegenen Windpark.
class LadebildschirmScreen extends ConsumerStatefulWidget {
  const LadebildschirmScreen({super.key});

  @override
  ConsumerState<LadebildschirmScreen> createState() =>
      _LadebildschirmScreenState();
}

class _LadebildschirmScreenState extends ConsumerState<LadebildschirmScreen> {
  _GpsSearchError? _error;

  @override
  void initState() {
    super.initState();
    _findeUndOeffnePark();
  }

  Future<void> _findeUndOeffnePark() async {
    setState(() => _error = null);

    final stopwatch = Stopwatch()..start();
    final locationService = ref.read(deviceLocationServiceProvider);

    try {
      final coordinates = await locationService.determineCurrentPosition();
      // Umkreis-Treffer schon hier laden (im Provider gecacht), damit der
      // Umkreis-Screen direkt erscheint statt einen zweiten Ladebildschirm
      // zu zeigen.
      await ref.read(
        parksNearbyProvider(
          (lat: coordinates.latitude, lng: coordinates.longitude),
        ).future,
      );

      final remaining = Duration(
        milliseconds: 1400 - stopwatch.elapsedMilliseconds,
      );
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
      if (!mounted) return;

      context.go(
        '/windparks/umkreis'
        '?lat=${coordinates.latitude}&lng=${coordinates.longitude}',
      );
    } on DeviceLocationException catch (error) {
      if (!mounted) return;
      setState(() => _error = _mapLocationError(error, locationService));
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = _GpsSearchError(
          title: 'Standortsuche gerade nicht verfügbar',
          message:
              'Die GPS-Suche konnte gerade keinen Windpark laden. Du kannst es '
              'gleich noch einmal versuchen oder stattdessen die manuelle Suche '
              'verwenden.',
          primaryLabel: 'Erneut versuchen',
          onPrimaryTap: _findeUndOeffnePark,
          secondaryLabel: 'Manuelle Suche',
          onSecondaryTap: () => context.go('/windparks/suche'),
        ),
      );
    }
  }

  _GpsSearchError _mapLocationError(
    DeviceLocationException error,
    DeviceLocationService locationService,
  ) {
    switch (error.type) {
      case DeviceLocationErrorType.servicesDisabled:
        return _GpsSearchError(
          title: 'Standortdienste sind ausgeschaltet',
          message:
              'Aktiviere GPS auf deinem Gerät, damit wir einen Windpark in '
              'deiner Nähe finden können.',
          primaryLabel: 'Standorteinstellungen öffnen',
          onPrimaryTap: () async {
            await locationService.openLocationSettings();
          },
          secondaryLabel: 'Manuelle Suche',
          onSecondaryTap: () => context.go('/windparks/suche'),
        );
      case DeviceLocationErrorType.permissionDenied:
        return _GpsSearchError(
          title: 'Standortfreigabe wurde nicht erteilt',
          message:
              'Ohne Standortfreigabe können wir keinen Windpark in deiner Nähe '
              'ermitteln. Du kannst die Freigabe erneut anfragen oder manuell '
              'suchen.',
          primaryLabel: 'Erneut anfragen',
          onPrimaryTap: _findeUndOeffnePark,
          secondaryLabel: 'Manuelle Suche',
          onSecondaryTap: () => context.go('/windparks/suche'),
        );
      case DeviceLocationErrorType.permissionDeniedForever:
        return _GpsSearchError(
          title: 'Standort dauerhaft blockiert',
          message:
              'Die Standortfreigabe wurde dauerhaft abgelehnt. Öffne die '
              'App-Einstellungen, um den Zugriff zu erlauben, oder nutze die '
              'manuelle Suche.',
          primaryLabel: 'App-Einstellungen öffnen',
          onPrimaryTap: () async {
            await locationService.openAppSettings();
          },
          secondaryLabel: 'Manuelle Suche',
          onSecondaryTap: () => context.go('/windparks/suche'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error == null) {
      return const Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          bottom: false,
          child: Center(child: WindradLoader()),
        ),
      );
    }

    final error = _error!;
    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.my_location_outlined,
                    size: 28,
                    color: AppColors.darkGreen,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    error.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error.message,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: error.onPrimaryTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkGreen,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(error.primaryLabel),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: error.onSecondaryTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkGreen,
                        side: const BorderSide(color: AppColors.darkGreen),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(error.secondaryLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GpsSearchError {
  const _GpsSearchError({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimaryTap,
    required this.secondaryLabel,
    required this.onSecondaryTap,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final Future<void> Function() onPrimaryTap;
  final String secondaryLabel;
  final VoidCallback onSecondaryTap;
}
