import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Masalsı orman arka planı: açık gökyüzü, bulutlar, tepeler, ağaçlar,
/// çiçekler ve yıldızlar. Tüm ekranlar bunu kullanır.
class ForestBackground extends StatelessWidget {
  const ForestBackground({
    super.key,
    required this.child,
    this.showTrees = true,
    this.showHills = true,
    this.skyHeightFactor = 0.5,
  });

  final Widget child;
  final bool showTrees;
  final bool showHills;
  final double skyHeightFactor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _ForestPainter(
                showTrees: showTrees,
                showHills: showHills,
                skyFactor: skyHeightFactor,
              ),
            ),
          ),
        ),
        const Positioned.fill(child: _DriftingClouds()),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _DriftingClouds extends StatefulWidget {
  const _DriftingClouds();

  @override
  State<_DriftingClouds> createState() => _DriftingCloudsState();
}

class _DriftingCloudsState extends State<_DriftingClouds>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) =>
            CustomPaint(painter: _CloudPainter(_c.value)),
      ),
    );
  }
}

class _CloudPainter extends CustomPainter {
  _CloudPainter(this.t);
  final double t;

  static void drawCloud(Canvas c, Offset o, double s) {
    final p = Paint()..color = Colors.white.withAlpha(235);
    c.drawCircle(o + const Offset(0, 0) * s, 18 * s, p);
    c.drawCircle(o + const Offset(20, -10) * s, 22 * s, p);
    c.drawCircle(o + const Offset(44, 0) * s, 18 * s, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 14 * s, o.dy - 2 * s, 72 * s, 20 * s),
        Radius.circular(10 * s),
      ),
      p,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width + 160;
    final clouds = [
      (0.05, 0.06, 1.0),
      (0.55, 0.03, 0.8),
      (0.85, 0.14, 0.65),
      (0.30, 0.18, 0.55),
    ];
    for (final (x, y, s) in clouds) {
      final dx = ((x + t * (0.5 + s * 0.5)) % 1.0) * w - 80;
      drawCloud(canvas, Offset(dx, size.height * y + 20), s);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => old.t != t;
}

class _ForestPainter extends CustomPainter {
  _ForestPainter({
    required this.showTrees,
    required this.showHills,
    required this.skyFactor,
  });

  final bool showTrees;
  final bool showHills;
  final double skyFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.sky, AppColors.skyLight, AppColors.cream],
          stops: [0.0, 0.35, 0.7],
        ).createShader(rect),
    );

    final rnd = math.Random(7);
    for (var i = 0; i < 9; i++) {
      final o = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.3 + 10);
      drawStar(canvas, o, 4 + rnd.nextDouble() * 4,
          AppColors.star.withAlpha(200));
    }

    if (!showHills) return;

    final hillTop = h * (1 - 0.16);
    final back = Path()
      ..moveTo(0, hillTop - 20)
      ..quadraticBezierTo(w * 0.25, hillTop - 70, w * 0.55, hillTop - 25)
      ..quadraticBezierTo(w * 0.8, hillTop - 60, w, hillTop - 35)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = AppColors.grass.withAlpha(170));

    if (showTrees) {
      _tree(canvas, Offset(w * 0.06, hillTop - 10), 1.0);
      _tree(canvas, Offset(w * 0.94, hillTop - 20), 1.15);
      _tree(canvas, Offset(w * 0.78, hillTop - 5), 0.7);
      _pine(canvas, Offset(w * 0.2, hillTop), 0.8);
    }

    final front = Path()
      ..moveTo(0, hillTop + 10)
      ..quadraticBezierTo(w * 0.35, hillTop - 20, w * 0.65, hillTop + 6)
      ..quadraticBezierTo(w * 0.85, hillTop + 18, w, hillTop)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = AppColors.grass);

    final flowerColors = [
      AppColors.pink,
      AppColors.purple,
      AppColors.star,
      Colors.white,
      AppColors.blue,
    ];
    for (var i = 0; i < 12; i++) {
      final x = (i + 0.5) / 12 * w + (rnd.nextDouble() - 0.5) * 18;
      final y = hillTop + 22 + rnd.nextDouble() * (h - hillTop - 30);
      drawFlower(canvas, Offset(x, y), 5 + rnd.nextDouble() * 2,
          flowerColors[i % flowerColors.length]);
    }
  }

  void _tree(Canvas c, Offset base, double s) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: base + Offset(0, -18 * s), width: 12 * s, height: 40 * s),
        Radius.circular(4 * s),
      ),
      Paint()..color = AppColors.woodDark,
    );
    final leaf = Paint()..color = AppColors.grassDark;
    final leafLight = Paint()..color = AppColors.green;
    c.drawCircle(base + Offset(-16 * s, -48 * s), 22 * s, leaf);
    c.drawCircle(base + Offset(16 * s, -48 * s), 22 * s, leaf);
    c.drawCircle(base + Offset(0, -66 * s), 26 * s, leaf);
    c.drawCircle(base + Offset(-6 * s, -62 * s), 18 * s, leafLight);
  }

  void _pine(Canvas c, Offset base, double s) {
    c.drawRect(
      Rect.fromCenter(
          center: base + Offset(0, -8 * s), width: 8 * s, height: 18 * s),
      Paint()..color = AppColors.woodDark,
    );
    final p = Paint()..color = AppColors.greenDark;
    for (var i = 0; i < 3; i++) {
      final y = -16 * s - i * 18 * s;
      final hw = (26 - i * 6) * s;
      c.drawPath(
        Path()
          ..moveTo(base.dx - hw, base.dy + y)
          ..lineTo(base.dx + hw, base.dy + y)
          ..lineTo(base.dx, base.dy + y - 30 * s)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ForestPainter old) =>
      old.showTrees != showTrees ||
      old.showHills != showHills ||
      old.skyFactor != skyFactor;
}

void drawStar(Canvas c, Offset center, double r, Color color,
    {Color? stroke}) {
  final path = starPath(center, r);
  c.drawPath(path, Paint()..color = color);
  if (stroke != null) {
    c.drawPath(
        path,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.12
          ..strokeJoin = StrokeJoin.round);
  }
}

Path starPath(Offset center, double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final rad = i.isEven ? r : r * 0.45;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = center + Offset(math.cos(a) * rad, math.sin(a) * rad);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

void drawFlower(Canvas c, Offset o, double r, Color petal) {
  final p = Paint()..color = petal;
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    c.drawCircle(o + Offset(math.cos(a) * r, math.sin(a) * r), r * 0.75, p);
  }
  c.drawCircle(o, r * 0.6, Paint()..color = AppColors.star);
}