import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Lightweight, zero-asset cinematic nighttime agricultural background
/// featuring deep forest green fields, distant rolling hills, a warm glowing
/// farmhouse silhouette, subtle starlight, and gently drifting golden fireflies.
class CinematicFarmlandBackground extends StatefulWidget {
  final Widget child;

  const CinematicFarmlandBackground({
    super.key,
    required this.child,
  });

  @override
  State<CinematicFarmlandBackground> createState() =>
      _CinematicFarmlandBackgroundState();
}

class _CinematicFarmlandBackgroundState
    extends State<CinematicFarmlandBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Static atmospheric landscape layer
        const RepaintBoundary(
          child: CustomPaint(
            painter: _NightFarmlandPainter(),
          ),
        ),

        // Subtle drifting golden fireflies & warm horizon pulse
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _ambientController,
            builder: (context, _) {
              return CustomPaint(
                painter: _AmbientLightPainter(
                  progress: _ambientController.value,
                ),
              );
            },
          ),
        ),

        // Atmospheric foreground vignette for crisp readability of login controls
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.35, 0.62, 1.0],
                colors: [
                  const Color(0xFF060B08).withValues(alpha: 0.45),
                  Colors.transparent,
                  const Color(0xFF070C09).withValues(alpha: 0.58),
                  const Color(0xFF060A07).withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
        ),

        widget.child,
      ],
    );
  }
}

class _NightFarmlandPainter extends CustomPainter {
  const _NightFarmlandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Deep nighttime countryside sky
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.36, 0.58, 1.0],
        colors: [
          Color(0xFF050A08), // Soft black night zenith
          Color(0xFF0B1C14), // Deep forest twilight
          Color(0xFF142B1E), // Muted pine horizon
          Color(0xFF070E0A), // Dark charcoal valley
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. Subtle warm moon / twilight horizon halo
    final horizonGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.28, -0.02),
        radius: 0.65,
        colors: [
          const Color(0xFFD4AF63).withValues(alpha: 0.16),
          const Color(0xFF4F6D4A).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), horizonGlow);

    // 3. Soft crescent moon high-right
    final moonCenter = Offset(w * 0.78, h * 0.16);
    final moonHalo = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFEBD9A8).withValues(alpha: 0.22),
          const Color(0xFFD4AF63).withValues(alpha: 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: 74));
    canvas.drawCircle(moonCenter, 74, moonHalo);
    canvas.drawCircle(
      moonCenter,
      18,
      Paint()..color = const Color(0xFFF3E7C4).withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      moonCenter.translate(-6, -4),
      16,
      Paint()..color = const Color(0xFF08140E),
    );

    // 4. Subtle distant stars
    final starPaint = Paint();
    const stars = [
      [0.12, 0.09, 1.3],
      [0.24, 0.14, 0.9],
      [0.37, 0.07, 1.1],
      [0.52, 0.12, 1.4],
      [0.63, 0.06, 0.8],
      [0.88, 0.10, 1.2],
      [0.08, 0.22, 0.9],
      [0.31, 0.21, 1.0],
      [0.45, 0.19, 0.7],
      [0.68, 0.24, 1.1],
      [0.92, 0.26, 0.85],
      [0.19, 0.30, 0.75],
    ];
    for (final s in stars) {
      starPaint.color = const Color(0xFFF6F1DE).withValues(alpha: 0.35 + (s[2] * 0.2));
      canvas.drawCircle(Offset(w * s[0], h * s[1]), s[2], starPaint);
    }

    // 5. Distant misty mountain ridge
    final ridgePath = Path()
      ..moveTo(0, h * 0.49)
      ..quadraticBezierTo(w * 0.22, h * 0.40, w * 0.48, h * 0.45)
      ..quadraticBezierTo(w * 0.76, h * 0.38, w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ridgePath,
      Paint()..color = const Color(0xFF0D2016).withValues(alpha: 0.9),
    );

    // 6. Soft horizon mist band
    final mistRect = Rect.fromLTWH(0, h * 0.42, w, h * 0.14);
    canvas.drawRect(
      mistRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFF4F6D4A).withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(mistRect),
    );

    // 7. Rolling mid-ground agricultural hill (left-to-right)
    final midHill = Path()
      ..moveTo(0, h * 0.50)
      ..cubicTo(w * 0.28, h * 0.46, w * 0.58, h * 0.54, w, h * 0.49)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF173522),
            Color(0xFF0C1D13),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.46, w, h * 0.54)),
    );

    // 8. Distant farmhouse silhouette with warm golden windows
    final houseX = w * 0.67;
    final houseY = h * 0.492;
    final houseGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE6B85C).withValues(alpha: 0.30),
          const Color(0xFFD4AF63).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(houseX + 18, houseY + 6), radius: 56));
    canvas.drawCircle(Offset(houseX + 18, houseY + 6), 56, houseGlow);

    final houseBody = Rect.fromLTWH(houseX, houseY - 6, 36, 20);
    canvas.drawRect(houseBody, Paint()..color = const Color(0xFF0A140E));

    final roof = Path()
      ..moveTo(houseX - 6, houseY - 5)
      ..lineTo(houseX + 18, houseY - 22)
      ..lineTo(houseX + 42, houseY - 5)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF08100B));

    // Tiny barn beside farmhouse
    canvas.drawRect(
      Rect.fromLTWH(houseX + 42, houseY + 2, 16, 12),
      Paint()..color = const Color(0xFF09120C),
    );
    // Warm lit farmhouse windows
    final winPaint = Paint()..color = const Color(0xFFF3C969);
    canvas.drawRect(Rect.fromLTWH(houseX + 8, houseY + 1, 6, 6), winPaint);
    canvas.drawRect(Rect.fromLTWH(houseX + 22, houseY + 1, 6, 6), winPaint);
    canvas.drawRect(
      Rect.fromLTWH(houseX + 15, houseY + 6, 5, 8),
      Paint()..color = const Color(0xFFD4A24B).withValues(alpha: 0.8),
    );

    // 9. Distant tree silhouettes near the farmhouse
    final treePaint = Paint()..color = const Color(0xFF08150E);
    _drawPineTree(canvas, Offset(houseX - 18, houseY + 14), 22, treePaint);
    _drawPineTree(canvas, Offset(houseX - 30, houseY + 15), 16, treePaint);
    _drawPineTree(canvas, Offset(houseX + 66, houseY + 14), 24, treePaint);

    // 10. Foreground terraced farmland slope with subtle perspective crop rows
    final fgSlope = Path()
      ..moveTo(0, h * 0.56)
      ..quadraticBezierTo(w * 0.45, h * 0.52, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      fgSlope,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F4229), // Rich muted olive/forest green
            Color(0xFF12281A),
            Color(0xFF08120C),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.52, w, h * 0.48)),
    );

    // Perspective crop rows radiating softly across the valley
    final rowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final vanishX = w * 0.66;
    final vanishY = h * 0.54;
    for (int i = -10; i <= 6; i++) {
      final t = i / 6.0;
      final endX = w * 0.5 + (t * w * 0.95);
      rowPaint
        ..strokeWidth = 1.4 + (i.abs() * 0.12)
        ..color = (i % 2 == 0
                ? const Color(0xFF3E633A)
                : const Color(0xFF28462A))
            .withValues(alpha: 0.32);

      final path = Path()
        ..moveTo(vanishX, vanishY)
        ..quadraticBezierTo(
          (vanishX + endX) * 0.48,
          h * 0.70,
          endX,
          h * 1.02,
        );
      canvas.drawPath(path, rowPaint);
    }

    // Subtle soft contour grass shadow along the left edge
    final leftBush = Path()
      ..moveTo(0, h * 0.60)
      ..quadraticBezierTo(w * 0.16, h * 0.58, w * 0.28, h * 0.68)
      ..lineTo(0, h * 0.72)
      ..close();
    canvas.drawPath(
      leftBush,
      Paint()..color = const Color(0xFF0B1910).withValues(alpha: 0.55),
    );
  }

  void _drawPineTree(Canvas canvas, Offset base, double height, Paint paint) {
    final path = Path()
      ..moveTo(base.dx, base.dy - height)
      ..lineTo(base.dx - height * 0.32, base.dy)
      ..lineTo(base.dx + height * 0.32, base.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AmbientLightPainter extends CustomPainter {
  final double progress;

  const _AmbientLightPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = progress * math.pi * 2;

    // Gentle breathing golden glow at the farmhouse
    final pulse = 0.75 + 0.25 * math.sin(angle * 2);
    final farmhousePos = Offset(w * 0.67 + 18, h * 0.498);
    canvas.drawCircle(
      farmhousePos,
      36 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF3C969).withValues(alpha: 0.18 * pulse),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: farmhousePos, radius: 36 * pulse)),
    );

    // Subtle drifting golden fireflies over the dark fields
    const seeds = [
      [0.18, 0.55, 1.0, 0.0],
      [0.34, 0.61, 1.3, 1.4],
      [0.49, 0.57, 0.9, 2.7],
      [0.62, 0.64, 1.1, 3.8],
      [0.77, 0.58, 1.2, 5.1],
      [0.26, 0.68, 0.8, 4.4],
      [0.84, 0.67, 1.0, 0.9],
    ];
    for (final s in seeds) {
      final phase = angle + s[3];
      final dx = math.sin(phase) * 10;
      final dy = math.cos(phase * 1.3) * 6;
      final opacity = (0.28 + 0.45 * (0.5 + 0.5 * math.sin(phase * 2)))
          .clamp(0.0, 0.75);
      final pos = Offset(w * s[0] + dx, h * s[1] + dy);
      canvas.drawCircle(
        pos,
        s[2] * 3.8,
        Paint()
          ..color = const Color(0xFFE6C87A).withValues(alpha: opacity * 0.25),
      );
      canvas.drawCircle(
        pos,
        s[2],
        Paint()..color = const Color(0xFFFBE7A6).withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientLightPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
