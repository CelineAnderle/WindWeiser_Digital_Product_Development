import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../shell/screen_header.dart';

/// „Hinweis übermittelt" – Bestätigung nach einer Datenqualitäts-Meldung.
class ParkErfolgScreen extends StatelessWidget {
  const ParkErfolgScreen({super.key});

  static const _steps = [
    (title: 'Eingegangen', desc: 'Dein Hinweis liegt vor.', done: true),
    (
      title: 'Prüfung durch die Bundesnetzagentur',
      desc: 'Die Bundesnetzagentur gleicht deinen Hinweis mit aktuellen '
          'Satellitenbildern ab.',
      done: false,
    ),
    (
      title: 'Korrektur im MaStR',
      desc: 'Nach erfolgreicher Prüfung werden die Daten im '
          'Marktstammdatenregister nachgetragen.',
      done: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Hinweis übermittelt'),
              const SizedBox(height: 16),
              const _Confirmation(),
              const SizedBox(height: 24),
              const Text(
                'WAS PASSIERT JETZT?',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      _StepRow(
                        step: _steps[i],
                        isLast: i == _steps.length - 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/windparks'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.darkGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Fertig',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

class _Confirmation extends StatelessWidget {
  const _Confirmation();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 100,
          height: 100,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.darkGreen.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 70,
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.33),
                  blurRadius: 12,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.check, size: 36, color: AppColors.white),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Vielen Dank!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.3,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dein Hinweis ist bei der Bundesnetzagentur eingegangen und wird geprüft.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast});

  final ({String title, String desc, bool done}) step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _Indicator(done: step.done),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.textPrimary.withValues(alpha: 0.1),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              decoration: isLast
                  ? null
                  : const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.blue, width: 0.3),
                      ),
                    ),
              margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    step.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    step.desc,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? AppColors.darkGreen : AppColors.white,
        shape: BoxShape.circle,
        border: done
            ? null
            : Border.all(
                color: AppColors.textPrimary.withValues(alpha: 0.1),
                width: 0.8,
              ),
      ),
      child: done
          ? const Icon(Icons.check, size: 13, color: AppColors.white)
          : null,
    );
  }
}
