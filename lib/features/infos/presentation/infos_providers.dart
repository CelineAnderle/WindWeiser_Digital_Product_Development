import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/infos_repository.dart';
import '../data/models/info_article.dart';
import '../data/models/infos_overview.dart';

final infosRepositoryProvider = Provider<InfosRepository>(
  (ref) => HttpInfosRepository(ref.watch(dioProvider)),
);

final infosOverviewProvider = FutureProvider<InfosOverview>(
  (ref) => ref.watch(infosRepositoryProvider).fetchOverview(),
);

final infoArticleProvider =
    FutureProvider.family<InfoArticle, String>(
  (ref, id) => ref.watch(infosRepositoryProvider).fetchArticle(id),
);
