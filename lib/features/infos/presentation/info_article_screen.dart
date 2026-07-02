import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/info_article.dart';
import 'infos_providers.dart';

/// Detailansicht eines Faktenchecks aus den „Häufigen Fragen" (Infos-Tab).
class InfoArticleScreen extends ConsumerWidget {
  const InfoArticleScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(infoArticleProvider(articleId));

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: article.when(
          loading: () => const Center(
            child: WindradLoader(),
          ),
          error: (error, _) => _ErrorView(
            onRetry: () => ref.invalidate(infoArticleProvider(articleId)),
          ),
          data: (data) => _content(context, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, InfoArticle data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleBackButton(onTap: () => context.pop()),
              const SizedBox(width: 16),
              _MetaPill(category: data.category, readMinutes: data.readMinutes),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          for (final block in data.blocks) ...[
            SizedBox(
              height: block.type == 'heading'
                  ? 8
                  : block.type == 'subheading'
                      ? 4
                      : 0,
            ),
            _Block(block: block),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 4),
          _SourceCard(label: data.sourceLabel, url: data.sourceUrl),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.block});

  final ContentBlock block;

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case 'lead':
        return Text(
          block.text ?? '',
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: AppColors.darkGreen,
          ),
        );
      case 'heading':
        return Text(
          block.text ?? '',
          style: const TextStyle(
            fontSize: 17,
            height: 1.3,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.2,
            color: AppColors.textPrimary,
          ),
        );
      case 'subheading':
        return Text(
          block.text ?? '',
          style: const TextStyle(
            fontSize: 15,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: AppColors.darkGreen,
          ),
        );
      case 'bullets':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in block.items) ...[
              _Bullet(text: item),
              if (item != block.items.last) const SizedBox(height: 10),
            ],
          ],
        );
      case 'fazit':
        return _FazitBox(text: block.text ?? '');
      case 'paragraph':
      default:
        return Text(
          block.text ?? '',
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        );
    }
  }
}

/// Listenpunkt; ein evtl. vorhandener „Begriff:"-Vorsatz wird fett gesetzt.
class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(
      fontSize: 14,
      height: 1.55,
      color: AppColors.textSecondary,
    );
    final colon = text.indexOf(':');
    final hasLeadIn = colon > 0 && colon < 40;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Text('•  ', style: TextStyle(fontSize: 14, height: 1.55,
              color: AppColors.darkGreen, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: hasLeadIn
              ? RichText(
                  text: TextSpan(
                    style: base,
                    children: [
                      TextSpan(
                        text: text.substring(0, colon + 1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(text: text.substring(colon + 1)),
                    ],
                  ),
                )
              : Text(text, style: base),
        ),
      ],
    );
  }
}

class _FazitBox extends StatelessWidget {
  const _FazitBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 14,
            height: 1.55,
            color: AppColors.textPrimary,
          ),
          children: [
            const TextSpan(
              text: 'Fazit: ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.category, required this.readMinutes});

  final String category;
  final int readMinutes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.darkGreen,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            category,
            style: const TextStyle(
              fontSize: 11,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$readMinutes Min Lesezeit',
          style: const TextStyle(
            fontSize: 12,
            height: 1.2,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'QUELLE',
            style: TextStyle(
              fontSize: 11,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => _openUrl(context, url),
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                const Icon(Icons.link, size: 15, color: AppColors.darkGreen),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    url,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.darkGreen,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Öffnet die Quelle extern im Browser. Die URLs sind ohne Schema
  /// hinterlegt, daher wird `https://` vorangestellt.
  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse('https://$url');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link konnte nicht geöffnet werden.')),
      );
    }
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
              'Artikel konnte nicht geladen werden.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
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
