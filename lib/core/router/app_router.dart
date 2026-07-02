import 'package:go_router/go_router.dart';

import '../../features/analysen/presentation/analysen_screen.dart';
import '../../features/analysen/presentation/ausbau_zeitstrahl_screen.dart';
import '../../features/analysen/presentation/buergerenergie_screen.dart';
import '../../features/analysen/presentation/hersteller_landschaft_screen.dart';
import '../../features/analysen/presentation/live_erzeugung_screen.dart';
import '../../features/analysen/presentation/mit_investieren_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/infos/presentation/info_article_screen.dart';
import '../../features/infos/presentation/infos_screen.dart';
import '../../features/nadeln/presentation/besondere_momente_screen.dart';
import '../../features/nadeln/presentation/bundesland_detail_screen.dart';
import '../../features/nadeln/presentation/bundeslaender_screen.dart';
import '../../features/nadeln/presentation/eigenschaften_screen.dart';
import '../../features/nadeln/presentation/nadeln_overview_screen.dart';
import '../../features/shell/scaffold_with_nav.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/windparks/presentation/gespeicherte_parks_screen.dart';
import '../../features/windparks/presentation/ladebildschirm_screen.dart';
import '../../features/windparks/presentation/manuelle_suche_screen.dart';
import '../../features/windparks/presentation/park_datenqualitaet_screen.dart';
import '../../features/windparks/presentation/park_entdecken_screen.dart';
import '../../features/windparks/presentation/park_erfolg_screen.dart';
import '../../features/windparks/presentation/park_impact_screen.dart';
import '../../features/windparks/presentation/park_live_screen.dart';
import '../../features/windparks/presentation/park_melden_screen.dart';
import '../../features/windparks/presentation/park_size_screen.dart';
import '../../features/windparks/presentation/park_tech_screen.dart';
import '../../features/windparks/presentation/umkreis_screen.dart';
import '../../features/windparks/presentation/windparks_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          ScaffoldWithNav(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/start',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/windparks',
              builder: (context, state) => const WindparksScreen(),
              routes: [
                GoRoute(
                  path: 'gespeichert',
                  builder: (context, state) => const GespeicherteParksScreen(),
                ),
                GoRoute(
                  path: 'entdecken',
                  builder: (context, state) => const ParkEntdeckenScreen(),
                ),
                GoRoute(
                  path: 'suche',
                  builder: (context, state) => const ManuelleSucheScreen(),
                ),
                GoRoute(
                  path: 'park/:id',
                  redirect: (context, state) {
                    if (state.uri.path != state.matchedLocation) {
                      return null;
                    }
                    final query = state.uri.hasQuery
                        ? '?${state.uri.query}'
                        : '';
                    return '${state.matchedLocation}/live$query';
                  },
                  routes: [
                    GoRoute(
                      path: 'live',
                      builder: (context, state) =>
                          ParkLiveScreen(parkId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'wirkung',
                      builder: (context, state) =>
                          ParkImpactScreen(parkId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'groesse',
                      builder: (context, state) =>
                          ParkSizeScreen(parkId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'technik',
                      builder: (context, state) =>
                          ParkTechScreen(parkId: state.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'laden',
                  builder: (context, state) => const LadebildschirmScreen(),
                ),
                GoRoute(
                  path: 'umkreis',
                  builder: (context, state) => UmkreisScreen(
                    latitude: double.parse(state.uri.queryParameters['lat']!),
                    longitude: double.parse(state.uri.queryParameters['lng']!),
                  ),
                ),
                GoRoute(
                  path: 'melden',
                  builder: (context, state) => const ParkMeldenScreen(),
                ),
                GoRoute(
                  path: 'datenqualitaet',
                  builder: (context, state) => const ParkDatenqualitaetScreen(),
                ),
                GoRoute(
                  path: 'meldung-erfolg',
                  builder: (context, state) => const ParkErfolgScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analysen',
              builder: (context, state) => const AnalysenScreen(),
              routes: [
                GoRoute(
                  path: 'live',
                  builder: (context, state) => const LiveErzeugungScreen(),
                ),
                GoRoute(
                  path: 'ausbau',
                  builder: (context, state) => const AusbauZeitstrahlScreen(),
                ),
                GoRoute(
                  path: 'buergerenergie',
                  builder: (context, state) => const BuergerenergieScreen(),
                ),
                GoRoute(
                  path: 'investieren',
                  builder: (context, state) => const MitInvestierenScreen(),
                ),
                GoRoute(
                  path: 'hersteller',
                  builder: (context, state) =>
                      const HerstellerLandschaftScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/infos',
              builder: (context, state) => const InfosScreen(),
              routes: [
                GoRoute(
                  path: 'artikel/:id',
                  builder: (context, state) =>
                      InfoArticleScreen(articleId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/nadeln',
              builder: (context, state) => const NadelnOverviewScreen(),
              routes: [
                GoRoute(
                  path: 'bundeslaender',
                  builder: (context, state) => const BundeslaenderScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) => BundeslandDetailScreen(
                        bundeslandId: state.pathParameters['id']!,
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'eigenschaften',
                  builder: (context, state) => const EigenschaftenScreen(),
                ),
                GoRoute(
                  path: 'momente',
                  builder: (context, state) => const BesondereMomenteScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
