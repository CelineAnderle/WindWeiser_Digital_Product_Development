import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/analytics_repository.dart';
import '../data/models/analytics_models.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => HttpAnalyticsRepository(ref.watch(dioProvider)),
);

final analyticsHubProvider = FutureProvider<AnalyticsHub>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchHub(),
);

final liveErzeugungProvider = FutureProvider<LiveErzeugung>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchLive(),
);

final ausbauProvider = FutureProvider<AusbauZeitstrahl>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchAusbau(),
);

final buergerenergieProvider = FutureProvider<BuergerenergieAnteil>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchBuergerenergie(),
);

final investProvider = FutureProvider<InvestData>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchInvest(),
);

final herstellerProvider = FutureProvider<HerstellerLandschaft>(
  (ref) => ref.watch(analyticsRepositoryProvider).fetchHersteller(),
);
