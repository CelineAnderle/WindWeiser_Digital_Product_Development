import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/nadeln_repository.dart';
import '../data/models/nadeln_models.dart';

final nadelnRepositoryProvider = Provider<NadelnRepository>(
  (ref) => HttpNadelnRepository(ref.watch(dioProvider)),
);

final nadelnOverviewProvider = FutureProvider<NadelnOverview>(
  (ref) => ref.watch(nadelnRepositoryProvider).fetchOverview(),
);

final bundeslaenderProvider = FutureProvider<BundeslaenderList>(
  (ref) => ref.watch(nadelnRepositoryProvider).fetchBundeslaender(),
);

final bundeslandDetailProvider =
    FutureProvider.family<BundeslandDetail, String>(
  (ref, id) => ref.watch(nadelnRepositoryProvider).fetchBundesland(id),
);

final eigenschaftenProvider = FutureProvider<EigenschaftenList>(
  (ref) => ref.watch(nadelnRepositoryProvider).fetchEigenschaften(),
);

final momenteProvider = FutureProvider<MomenteList>(
  (ref) => ref.watch(nadelnRepositoryProvider).fetchMomente(),
);
