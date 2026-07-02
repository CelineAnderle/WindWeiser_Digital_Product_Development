import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/home_repository.dart';
import '../data/models/home_summary.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HttpHomeRepository(ref.watch(dioProvider)),
);

/// Lädt die Home-Zusammenfassung. `AsyncValue` liefert Lade-/Fehler-/Datenzustand.
final homeSummaryProvider = FutureProvider<HomeSummary>(
  (ref) => ref.watch(homeRepositoryProvider).fetchSummary(),
);
