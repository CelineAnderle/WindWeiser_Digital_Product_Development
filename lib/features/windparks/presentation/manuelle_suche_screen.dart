import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/windrad_loader.dart';
import '../../shell/screen_header.dart';
import '../data/models/windparks_models.dart';
import 'windparks_providers.dart';

class ManuelleSucheScreen extends ConsumerStatefulWidget {
  const ManuelleSucheScreen({super.key});

  @override
  ConsumerState<ManuelleSucheScreen> createState() => _ManuelleSucheScreenState();
}

class _ManuelleSucheScreenState extends ConsumerState<ManuelleSucheScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = ref.watch(searchSuggestionsProvider(_query));
    // Während des Nachladens die letzten Treffer behalten, statt zu flackern.
    final items = suggestions.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Manuelle Suche'),
              const SizedBox(height: 16),
              _SearchField(
                controller: _controller,
                onChanged: (value) => setState(() => _query = value),
                onCancel: () => context.pop(),
              ),
              const SizedBox(height: 16),
              const Text(
                'VORSCHLÄGE',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              if (items == null)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(
                    child: WindradLoader(),
                  ),
                )
              else if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Text(
                    'Keine Treffer.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              else
                for (final s in items) ...[
                  _SuggestionCard(suggestion: s),
                  const SizedBox(height: 5),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onCancel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkGreen),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: AppColors.textPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              autofocus: true,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                hintText: 'Windpark, Ort oder PLZ',
                hintStyle: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onCancel,
            child: const Text(
              'Abbrechen',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});

  final SearchSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final tint = suggestion.isPark
        ? AppColors.lightGreen.withValues(alpha: 0.2)
        : AppColors.blue.withValues(alpha: 0.3);

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: suggestion.isPark
            ? () => context.push('/windparks/park/${suggestion.id}/live')
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: suggestion.isPark
                    ? SvgPicture.asset(
                        'assets/icons/ic_windrad.svg',
                        width: 22,
                        height: 22,
                        colorFilter: const ColorFilter.mode(
                          AppColors.darkGreen,
                          BlendMode.srcIn,
                        ),
                      )
                    : const Icon(Icons.location_on_outlined,
                        size: 22, color: AppColors.darkGreen),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      suggestion.name,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      suggestion.region,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  suggestion.isPark ? 'Park' : 'Ort',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
