import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../shell/screen_header.dart';

/// „Datenqualität" – Info-Screen zur Datenvervollständigung (Bundesnetzagentur + MaStR).
class ParkDatenqualitaetScreen extends StatelessWidget {
  const ParkDatenqualitaetScreen({super.key});

  static const _steps = [
    (
      n: '1',
      title: 'Standort teilen',
      desc: 'Du bist vor Ort? Tippe „Standort teilen" – das geschieht anonym, '
          'ohne Speicherung.',
    ),
    (
      n: '2',
      title: 'Kurz beschreiben',
      desc: 'Wie viele Anlagen siehst du? Foto optional. Dauer: ca. 1 Minute.',
    ),
    (
      n: '3',
      title: 'Bundesnetzagentur prüft',
      desc: 'Dein Hinweis wird mit Luftbildern abgeglichen und ggf. das '
          'Register korrigiert.',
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
              const ScreenHeader(title: 'Datenqualität'),
              const SizedBox(height: 16),
              const _HinweisCard(),
              const SizedBox(height: 16),
              const Text(
                "SO FUNKTIONIERT'S",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      _StepTile(
                        number: _steps[i].n,
                        title: _steps[i].title,
                        desc: _steps[i].desc,
                        divider: i < _steps.length - 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: AppColors.brown,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => context.go('/windparks/meldung-erfolg'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: const Text(
                      'Daten übermitteln',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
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

class _HinweisCard extends StatelessWidget {
  const _HinweisCard();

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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              'Bundesnetzagentur · Datenvervollständigung',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hilf, die Karte zu vervollständigen.',
            style: TextStyle(
              fontSize: 20,
              height: 1.235,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.2,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bürger-Hinweise machen das offizielle Marktstammdatenregister Stück '
            'für Stück präziser – und Windkraft damit nachvollziehbarer.',
            style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.textOnDark),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x4DFFFFFF), width: 0.3)),
            ),
            child: Row(
              children: const [
                _Kpi(value: '1.247', label: 'Hinweise 2026'),
                _Kpi(value: '89', label: 'Korrekturen'),
                _Kpi(value: '23', label: 'neue Parks'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.textOnDark),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.desc,
    required this.divider,
  });

  final String number;
  final String title;
  final String desc;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: divider
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.blue, width: 0.3)),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: AppColors.textMuted,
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
