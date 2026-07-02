import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/nadeln_models.dart';
import 'nadeln_providers.dart';
import 'widgets/fortschritt_card.dart';
import 'widgets/nadel_medallion.dart';
import 'widgets/nadeln_error.dart';

class NadelnOverviewScreen extends ConsumerWidget {
  const NadelnOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(nadelnOverviewProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: overview.when(
          loading: () => const Center(child: WindradLoader()),
          error: (error, _) => NadelnError(
            onRetry: () => ref.invalidate(nadelnOverviewProvider),
          ),
          data: (data) => _content(context, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, NadelnOverview data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab-Wurzel: nie ein Zurück-Button (Navigation läuft über die
          // Navi-Leiste). showBack erzwingt das unabhängig von context.canPop().
          const ScreenHeader(title: 'Deine Windnadeln', showBack: false),
          const SizedBox(height: 16),
          _InfoBox(text: data.infoText),
          const SizedBox(height: 16),
          FortschrittCard(progress: data.progress),
          const SizedBox(height: 16),
          const Text(
            'SAMMLUNGEN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (final c in data.collections) ...[
            _CollectionCard(collection: c),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.darkGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection});

  final NadelnCollection collection;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.go('/nadeln/${collection.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brown.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  nadelIcon(collection.icon),
                  size: 26,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      collection.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      collection.subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right,
                  size: 22, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
