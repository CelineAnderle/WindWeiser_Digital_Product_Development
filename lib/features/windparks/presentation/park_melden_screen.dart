import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../shell/screen_header.dart';

const _bnetza = Color(0xFF2E5A8A);
const _bnetzaBg = Color(0xFFDDE6EF);
const _versatzBg = Color(0xFFF8E9CC);
const _versatzText = Color(0xFFA65F22);

/// „Datenqualität verbessern" – Melde-Formular für fehlende/falsche Parks.
/// Statischer Screen (Eingaben ohne Persistenz im Mock).
class ParkMeldenScreen extends StatelessWidget {
  const ParkMeldenScreen({super.key});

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
            children: const [
              ScreenHeader(title: 'Datenqualität verbessern'),
              SizedBox(height: 16),
              _FehlerCard(),
              SizedBox(height: 16),
              _KoordinatenCard(),
              SizedBox(height: 16),
              _StandortCard(),
              SizedBox(height: 16),
              _NachrichtCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _FehlerCard extends StatelessWidget {
  const _FehlerCard();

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
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, size: 22, color: AppColors.darkGreen),
          ),
          const SizedBox(height: 15),
          const Text(
            'Kein Park gefunden',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Du bist an einem Windpark, der in der App nicht erscheint? '
            'Dein Hinweis hilft, das offizielle Register zu korrigieren.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, height: 1.45, color: AppColors.textOnDark),
          ),
        ],
      ),
    );
  }
}

class _KoordinatenCard extends StatelessWidget {
  const _KoordinatenCard();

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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _bnetzaBg,
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              'Bundesnetzagentur',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _bnetza,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Koordinaten mit Tippfehlern',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Windparks werden im Marktstammdatenregister von Hand '
            'erfasst – bei langen Koordinaten passieren Tippfehler. '
            'Dein Hinweis geht an die Bundesnetzagentur, die prüft und ggf. '
            'korrigiert.',
            style: TextStyle(
              fontSize: 11,
              height: 1.45,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          const _BeispielBox(),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.go('/windparks/datenqualitaet'),
            child: const Text(
              'Mehr erfahren ›',
              style: TextStyle(
                fontSize: 11,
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

class _BeispielBox extends StatelessWidget {
  const _BeispielBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brown),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BEISPIEL',
                style: TextStyle(
                  fontSize: 9.5,
                  letterSpacing: 0.4,
                  color: AppColors.textMuted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _versatzBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  '∅ ≈ 8 km Versatz',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _versatzText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const _PointLabel(color: _versatzText, label: 'MaStR'),
              Expanded(
                child: CustomPaint(
                  painter: _DashedLinePainter(),
                  child: const SizedBox(height: 1),
                ),
              ),
              const _PointLabel(color: AppColors.darkGreen, label: 'Realer Park'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointLabel extends StatelessWidget {
  const _PointLabel({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.25),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textMuted
      ..strokeWidth = 1.2;
    const dash = 5.0;
    const gap = 4.0;
    final y = size.height / 2;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StandortCard extends StatelessWidget {
  const _StandortCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'WIE ÜBERMITTELST DU DEN STANDORT?',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        // Empfohlene Option: aktuellen Standort teilen → Meldung absenden.
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => context.go('/windparks/meldung-erfolg'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkGreen),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.my_location,
                        size: 18, color: AppColors.darkGreen),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Aktuellen Standort teilen',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '53.601° N · 7.515° O',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'Empfohlen',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.darkGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward,
                        size: 12, color: AppColors.white),
                  ),
                ],
              ),
            ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.blue.withValues(alpha: 0.33),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.search,
                        size: 18, color: AppColors.darkGreen),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Ort & PLZ eingeben',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  SizedBox(width: 80, child: _MiniField(hint: 'PLZ')),
                  SizedBox(width: 12),
                  Expanded(child: _MiniField(hint: 'Ort')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Optionales Freitext-Feld + „Daten übermitteln"-Button (übernommen vom
/// Datenqualität-Screen). Rein im Frontend: Eingabe wird nicht ausgewertet,
/// der Button führt direkt zur Bestätigungsseite.
class _NachrichtCard extends StatelessWidget {
  const _NachrichtCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DEINE NACHRICHT (OPTIONAL)',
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
          child: const TextField(
            maxLines: 4,
            style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textPrimary),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: 'Beschreibe kurz, was fehlt oder nicht stimmt …',
              hintStyle: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textMuted),
            ),
          ),
        ),
        const SizedBox(height: 12),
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
    );
  }
}

class _MiniField extends StatelessWidget {
  const _MiniField({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        filled: true,
        fillColor: AppColors.beige,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.textPrimary.withValues(alpha: 0.1),
            width: 0.8,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.textPrimary.withValues(alpha: 0.1),
            width: 0.8,
          ),
        ),
      ),
    );
  }
}
