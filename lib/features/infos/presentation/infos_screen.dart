import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/infos_overview.dart';
import 'infos_providers.dart';

class InfosScreen extends ConsumerStatefulWidget {
  const InfosScreen({super.key});

  @override
  ConsumerState<InfosScreen> createState() => _InfosScreenState();
}

class _InfosScreenState extends ConsumerState<InfosScreen> {
  static const _categories = ['Alle', 'Mythen', 'Technik', 'Natur', 'Wirtschaft'];
  String _selected = 'Alle';

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(infosOverviewProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: overview.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(infosOverviewProvider),
          ),
          data: (data) => _content(data),
        ),
      ),
    );
  }

  Widget _content(InfosOverview data) {
    final articles = _selected == 'Alle'
        ? data.articles
        : data.articles.where((a) => a.category == _selected).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab-Wurzel: nie ein Zurück-Button (Navigation läuft über die
          // Navi-Leiste). showBack erzwingt das unabhängig von context.canPop().
          const ScreenHeader(title: 'Infos & Funfacts', showBack: false),
          const SizedBox(height: 16),
          _FunfactCard(funfact: data.funfact),
          const SizedBox(height: 16),
          _CategoryChips(
            categories: _categories,
            selected: _selected,
            onSelected: (c) => setState(() => _selected = c),
          ),
          const SizedBox(height: 16),
          const Text(
            'HÄUFIGE FRAGEN',
            style: TextStyle(
              fontSize: 11,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final article in articles) ...[
            _ArticleCard(article: article),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _FunfactCard extends StatelessWidget {
  const _FunfactCard({required this.funfact});

  final Funfact funfact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            funfact.number,
            style: const TextStyle(
              fontSize: 11,
              height: 1.2,
              letterSpacing: 0.4,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            funfact.title,
            style: const TextStyle(
              fontSize: 20,
              height: 1.2,
              fontWeight: FontWeight.bold,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            funfact.body,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _FunfactButton(
                label: 'Teilen',
                background: AppColors.white,
                foreground: AppColors.darkGreen,
                onTap: () {},
              ),
              const SizedBox(width: 15),
              _FunfactButton(
                label: 'Mehr Funfacts',
                background: AppColors.white.withValues(alpha: 0.18),
                foreground: AppColors.white,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FunfactButton extends StatelessWidget {
  const _FunfactButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in categories) ...[
            _Chip(
              label: category,
              selected: category == selected,
              onTap: () => onSelected(category),
            ),
            const SizedBox(width: 7),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.darkGreen : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final FaqArticle article;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/infos/artikel/${article.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '?',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.category} · ${article.readMinutes} Min Lesezeit',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                '›',
                style: TextStyle(fontSize: 16, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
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
              style: FilledButton.styleFrom(backgroundColor: AppColors.darkGreen),
              child: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }
}
