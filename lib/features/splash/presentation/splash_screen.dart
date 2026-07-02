import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// Start-/Ladescreen (Design: Figma „Splash / Ladescreen"): grüner Verlaufs-
/// Himmel über dunkelgrünen Hügeln, ein großes weißes Windrad mit zwei kleineren
/// im Hintergrund und der Schriftzug „WindWeiser". Erscheint kurz nach dem
/// App-Start und leitet dann zum Home-Screen weiter.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Himmel-Verlauf aus dem Figma-Design (oben heller, unten dunkler).
  static const _skyTop = Color(0xFF4A7D5D);
  static const _skyBottom = Color(0xFF294E3B);

  late final AnimationController _controller;
  late final Animation<double> _fade;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    // Nach kurzer Anzeige zum Home-Screen weiterleiten. Etwas länger gewählt,
    // damit der Splash auch nach dem nativen Launch-Screen sichtbar bleibt.
    _timer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) context.go('/start');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _windmill({required double width, double opacity = 1.0}) {
    return Opacity(
      opacity: opacity,
      // Native Farben aus dem Figma-Design: beige Fläche (#F5F0E8) mit
      // hellblauer Kontur (#A8C5D6) – daher kein ColorFilter.
      child: SvgPicture.asset(
        'assets/images/windrad.svg',
        width: width,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Himmel
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_skyTop, _skyBottom],
                ),
              ),
            ),
            // Hügel
            Positioned.fill(child: CustomPaint(painter: _HillsPainter())),
            // Windräder + Schriftzug (sanft eingeblendet)
            FadeTransition(
              opacity: _fade,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // kleines Windrad links (im Hintergrund)
                  Align(
                    alignment: const Alignment(-0.66, 0.18),
                    child: _windmill(width: 60, opacity: 0.70),
                  ),
                  // kleines Windrad rechts (im Hintergrund)
                  Align(
                    alignment: const Alignment(0.66, 0.18),
                    child: _windmill(width: 60, opacity: 0.70),
                  ),
                  // großes Windrad in der Mitte
                  Align(
                    alignment: const Alignment(0, 0.12),
                    child: _windmill(width: 140),
                  ),
                  // Schriftzug
                  const Align(
                    alignment: Alignment(0, 0.6),
                    child: Text(
                      'WindWeiser',
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zwei übereinanderliegende Hügelschichten mit wellenförmiger Oberkante
/// (exakte Kurven aus dem Figma-Design, Koordinaten im 390×844-Raster).
class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    double sx(double px) => px / 390 * w;
    double sy(double py) => py / 844 * h;

    final back = Path()
      ..moveTo(sx(0), sy(505))
      ..quadraticBezierTo(sx(90), sy(478), sx(195), sy(490))
      ..quadraticBezierTo(sx(300), sy(502), sx(390), sy(482))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0xFF2C4A38));

    final front = Path()
      ..moveTo(sx(0), sy(540))
      ..quadraticBezierTo(sx(110), sy(520), sx(220), sy(530))
      ..quadraticBezierTo(sx(320), sy(538), sx(390), sy(524))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF21392B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
