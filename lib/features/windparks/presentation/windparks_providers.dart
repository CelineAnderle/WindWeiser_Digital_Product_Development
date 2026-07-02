import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/local/windparks_local_store.dart';
import '../data/models/windparks_models.dart';
import '../data/windparks_repository.dart';

final windparksRepositoryProvider = Provider<WindparksRepository>(
  (ref) => HttpWindparksRepository(ref.watch(dioProvider)),
);

/// Windparks im 5-km-Umkreis um eine Koordinate (GPS-Umkreissuche).
final parksNearbyProvider =
    FutureProvider.family<List<NearbyPark>, ({double lat, double lng})>(
      (ref, coords) => ref
          .watch(windparksRepositoryProvider)
          .fetchParksNearby(
            latitude: coords.lat,
            longitude: coords.lng,
            radiusKm: 5,
          ),
    );

final windparksLocalStoreProvider =
    StateNotifierProvider<WindparksLocalStore, LocalWindparksState>(
      (ref) => WindparksLocalStore(),
    );

final windparksHubProvider = FutureProvider<WindparksHubData>((ref) async {
  final localState = ref.watch(windparksLocalStoreProvider);
  final localStore = ref.read(windparksLocalStoreProvider.notifier);
  await localStore.ready;

  final repo = ref.watch(windparksRepositoryProvider);
  final recentDetails = await _fetchParkDetailsByIds(
    repo,
    localState.recentParkIds,
  );

  return WindparksHubData(
    savedCount: localState.savedParkIds.length,
    recent: recentDetails
        .map(
          (detail) => WindparkSummary.fromParkDetail(
            detail,
            saved: localState.isSaved(detail.id),
          ),
        )
        .toList(),
  );
});

final savedParksProvider = FutureProvider<List<SavedPark>>((ref) async {
  final localState = ref.watch(windparksLocalStoreProvider);
  final localStore = ref.read(windparksLocalStoreProvider.notifier);
  await localStore.ready;

  final repo = ref.watch(windparksRepositoryProvider);
  final savedDetails = await _fetchParkDetailsByIds(
    repo,
    localState.savedParkIds,
  );

  return savedDetails.map(SavedPark.fromParkDetail).toList();
});

final isParkSavedProvider = Provider.family<bool, String>((ref, parkId) {
  final localState = ref.watch(windparksLocalStoreProvider);
  return localState.isSaved(parkId);
});

final windparksActionsProvider = Provider<WindparksActions>(
  (ref) => WindparksActions(ref),
);

final searchSuggestionsProvider =
    FutureProvider.family<List<SearchSuggestion>, String>(
      (ref, query) => ref.watch(windparksRepositoryProvider).search(query),
    );

final parkLiveProvider = FutureProvider.family<ParkLive, String>(
  (ref, id) => ref.watch(windparksRepositoryProvider).fetchParkLive(id),
);

final parkDetailProvider =
    FutureProvider.family<
      ParkDetail,
      ({String id, double? latitude, double? longitude})
    >(
      (ref, request) => ref
          .watch(windparksRepositoryProvider)
          .fetchParkDetail(
            request.id,
            latitude: request.latitude,
            longitude: request.longitude,
          ),
    );

final parkImpactProvider = FutureProvider.family<ParkImpact, String>(
  (ref, id) => ref.watch(windparksRepositoryProvider).fetchParkImpact(id),
);

final parkSizeProvider = FutureProvider.family<ParkSize, String>(
  (ref, id) => ref.watch(windparksRepositoryProvider).fetchParkSize(id),
);

final parkTechProvider = FutureProvider.family<ParkTech, String>(
  (ref, id) => ref.watch(windparksRepositoryProvider).fetchParkTech(id),
);

class WindparksActions {
  WindparksActions(this._ref);

  final Ref _ref;

  Future<void> toggleSaved(WindparkSummary park) {
    return _ref.read(windparksLocalStoreProvider.notifier).toggleSaved(park);
  }

  Future<void> recordViewed(WindparkSummary park) {
    return _ref.read(windparksLocalStoreProvider.notifier).recordViewed(park);
  }
}

Future<List<ParkDetail>> _fetchParkDetailsByIds(
  WindparksRepository repo,
  List<String> ids,
) async {
  final details = <ParkDetail>[];
  for (final id in ids) {
    try {
      details.add(await repo.fetchParkDetail(id));
    } catch (_) {
      // Entfernte/inkonsistente IDs überspringen, statt die ganze Liste zu brechen.
    }
  }
  return details;
}
