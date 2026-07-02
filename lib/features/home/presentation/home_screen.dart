import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../data/models/home_summary.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: summary.when(
        loading: () => const Center(
          child: WindradLoader(),
        ),
        error: (error, _) => _ErrorView(
          onRetry: () => ref.invalidate(homeSummaryProvider),
        ),
        data: (data) => _HomeContent(summary: data),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Begruessung(greeting: summary.greeting, name: summary.userName),
            const SizedBox(height: 16),
            _EnergieTagesuebersicht(summary: summary),
            const SizedBox(height: 16),
            _Schnellzugriff(summary: summary),
            const SizedBox(height: 16),
            _FunfactKarte(text: summary.funfactOfDay),
          ],
        ),
      ),
    );
  }
}

class _Begruessung extends StatelessWidget {
  const _Begruessung({required this.greeting, required this.name});

  final String greeting;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(fontSize: 12, height: 1.2, color: Colors.black),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: const TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _EnergieTagesuebersicht extends StatelessWidget {
  const _EnergieTagesuebersicht({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 40, 8),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Heute · Windkraft DE',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    letterSpacing: 0.4,
                    color: AppColors.textOnDark,
                  ),
                ),
                const SizedBox(height: 4),
                if (summary.generationGwh != null) ...[
                  Text(
                    '${summary.generationGwh!.toStringAsFixed(0)} GWh',
                    style: const TextStyle(
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '≈ ${summary.shareOfDemandPercent ?? 0} % des Strombedarfs',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: AppColors.textOnDark,
                    ),
                  ),
                ] else ...[
                  // Frühmorgens, bevor SMARD die ersten Tageswerte liefert.
                  const Text(
                    'Heute noch keine Daten',
                    style: TextStyle(
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Die ersten Tageswerte folgen am frühen Morgen.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: AppColors.textOnDark,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SvgPicture.asset('assets/images/windrad.svg', height: 129),
        ],
      ),
    );
  }
}

class _Schnellzugriff extends StatelessWidget {
  const _Schnellzugriff({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SCHNELLZUGRIFF',
          style: TextStyle(
            fontSize: 13,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SchnellzugriffKarte(
                icon: 'assets/icons/ic_windrad.svg',
                title: 'Windparks',
                onTap: () => context.go('/windparks'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SchnellzugriffKarte(
                icon: 'assets/icons/ic_analysen.svg',
                title: 'Analysen',
                onTap: () => context.go('/analysen'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SchnellzugriffKarte(
                icon: 'assets/icons/ic_infos.svg',
                title: 'Funfacts',
                onTap: () => context.go('/infos'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SchnellzugriffKarte(
                icon: 'assets/icons/ic_badges.svg',
                title: 'Nadeln',
                onTap: () => context.go('/nadeln'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SchnellzugriffKarte extends StatelessWidget {
  const _SchnellzugriffKarte({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final String icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                icon,
                width: 24,
                height: 24,
                colorFilter:
                    const ColorFilter.mode(AppColors.darkGreen, BlendMode.srcIn),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FunfactKarte extends StatelessWidget {
  const _FunfactKarte({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/icons/ic_leaf.svg', width: 40, height: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'FUNFACT DES TAGES',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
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
