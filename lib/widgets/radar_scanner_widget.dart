import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RadarScannerWidget extends StatefulWidget {
  final double size;
  final VoidCallback? onComplete;

  const RadarScannerWidget({
    super.key,
    this.size = 200,
    this.onComplete,
  });

  @override
  State<RadarScannerWidget> createState() => _RadarScannerWidgetState();
}

class _RadarScannerWidgetState extends State<RadarScannerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _RadarPainter(
            progress: _controller.value,
            primaryColor: primary,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final bool isDark;

  _RadarPainter({
    required this.progress,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = primaryColor.withAlpha(isDark ? 20 : 12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius, bgPaint);

    // Concentric rings
    final ringPaint = Paint()
      ..color = primaryColor.withAlpha(isDark ? 60 : 40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, maxRadius * (i / 3), ringPaint);
    }

    // Crosshairs
    final linePaint = Paint()
      ..color = primaryColor.withAlpha(isDark ? 40 : 25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), linePaint);
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), linePaint);

    // Rotating Radar Sweep Gradient
    final angle = progress * 2 * math.pi;
    final sweepGradient = SweepGradient(
      center: Alignment.center,
      startAngle: 0,
      endAngle: math.pi / 2,
      colors: [
        primaryColor.withAlpha(0),
        primaryColor.withAlpha(isDark ? 160 : 120),
      ],
      transform: GradientRotation(angle),
    );

    final sweepPaint = Paint()
      ..shader = sweepGradient.createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, maxRadius, sweepPaint);

    // Leading scan line
    final scanLinePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2.0;
    final endX = center.dx + maxRadius * math.cos(angle + math.pi / 2);
    final endY = center.dy + maxRadius * math.sin(angle + math.pi / 2);
    canvas.drawLine(center, Offset(endX, endY), scanLinePaint);

    // Pulsing blip dots
    final blipPaint = Paint()
      ..color = isDark ? Colors.amberAccent : AppTheme.lightTertiary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx + maxRadius * 0.45 * math.cos(angle * 0.7), center.dy + maxRadius * 0.45 * math.sin(angle * 0.7)),
      4.0,
      blipPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + maxRadius * 0.75 * math.cos(-angle * 0.5 + 1.2), center.dy + maxRadius * 0.75 * math.sin(-angle * 0.5 + 1.2)),
      3.5,
      blipPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
