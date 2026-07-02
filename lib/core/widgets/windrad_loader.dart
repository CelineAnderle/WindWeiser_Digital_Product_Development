import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Animiertes Windrad als Ladeindikator – ersetzt den Standard-Spinner
/// (`CircularProgressIndicator`) in allen `asyncValue.when(loading: …)`-Zweigen.
///
/// Zeigt das drehende Windrad und darunter eine kurze Lade-Nachricht.
/// Verhältnis Mast 120×180, Rotor 112×112; über [width] wird skaliert.
class WindradLoader extends StatefulWidget {
  const WindradLoader({
    super.key,
    this.width = 88,
    this.message =
        'Während wir deine Daten laden, erzeugt ein Windrad gerade Strom.',
  });

  /// Breite des Masts in Logical Pixels. Höhe = width × 1.5.
  final double width;

  /// Text unter dem Windrad. Leerer String blendet ihn aus.
  final String message;

  @override
  State<WindradLoader> createState() => _WindradLoaderState();
}

class _WindradLoaderState extends State<WindradLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.width / 120; // Skalierungsfaktor relativ zum Original
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 120 * s,
          height: 180 * s,
          child: Stack(
            children: [
              SvgPicture.asset(
                'assets/images/windrad_mast.svg',
                width: 120 * s,
                height: 180 * s,
              ),
              Positioned(
                left: 3.5 * s,
                top: 4.5 * s,
                width: 112 * s,
                height: 112 * s,
                child: RotationTransition(
                  turns: _spin,
                  child: SvgPicture.asset(
                    'assets/images/windrad_rotor.svg',
                    width: 112 * s,
                    height: 112 * s,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.message.isNotEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
