import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wind_weiser/core/router/app_router.dart';
import 'package:wind_weiser/core/theme/app_theme.dart';
import 'package:wind_weiser/features/home/data/home_repository.dart';
import 'package:wind_weiser/features/home/data/models/home_summary.dart';
import 'package:wind_weiser/features/home/presentation/home_providers.dart';

class _FakeHomeRepository implements HomeRepository {
  @override
  Future<HomeSummary> fetchSummary() async => const HomeSummary(
        greeting: 'Guten Morgen',
        userName: 'Lina',
        generationGwh: 847,
        shareOfDemandPercent: 23,
        windparksDiscovered: 12,
        newFunfacts: 3,
        badgesEarned: 7,
        badgesTotal: 24,
        funfactOfDay: 'Test-Funfact.',
      );
}

void main() {
  testWidgets('Home-Screen zeigt Daten und die Navi-Leiste', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(_FakeHomeRepository()),
        ],
        child: MaterialApp.router(
          theme: buildAppTheme(),
          routerConfig: appRouter,
        ),
      ),
    );

    // Splash-Screen leitet nach 2,8 s automatisch auf /start weiter.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Navi-Leiste (in jedem Tab sichtbar)
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Nadeln'), findsWidgets);

    // Geladene Home-Daten
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('847 GWh'), findsOneWidget);
  });
}
