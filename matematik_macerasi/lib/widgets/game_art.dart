import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/math_content.dart';
import '../theme/app_colors.dart';

/// Kural: "Her oyun kendi görseline sahip olacak."
class GameArt extends StatelessWidget {
  const GameArt({
    super.key,
    required this.kind,
    this.size = 76,
  });

  final GameKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GameArtPainter(kind)),
    );
  }
}

class _GameArtPainter extends CustomPainter {
  _GameArtPainter(this.kind);

  final GameKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);

    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 100, 100),
      const Radius.circular(22),
    );
    canvas.drawRRect(box, Paint()..color = const Color(0xFFF5FAFE));
    canvas.clipRRect(box);

    switch (kind) {
      case GameKind.appleAdd:
        canvas.drawRect(
          const Rect.fromLTWH(0, 78, 100, 22),
          Paint()..color = AppColors.grass,
        );
        drawMiniTree(canvas, const Offset(50, 42), 29);
        for (final pos in const [
          Offset(36, 36),
          Offset(58, 30),
          Offset(49, 50),
          Offset(66, 46),
        ]) {
          drawMiniApple(canvas, pos, 6.5);
        }
        _drawBadgeSign(canvas, const Offset(18, 18), '+', AppColors.greenDark);

      case GameKind.appleSub:
        canvas.drawRect(
          const Rect.fromLTWH(0, 80, 100, 20),
          Paint()..color = AppColors.grass,
        );
        drawMiniTree(canvas, const Offset(40, 38), 26);
        drawMiniApple(canvas, const Offset(32, 35), 6);
        drawMiniApple(canvas, const Offset(49, 30), 6);
        final dash = Paint()
          ..color = AppColors.pinkDark.withAlpha(150)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(72, 46), const Offset(72, 58), dash);
        canvas.drawLine(const Offset(84, 58), const Offset(84, 70), dash);
        drawMiniApple(canvas, const Offset(72, 67), 6.5);
        drawMiniApple(canvas, const Offset(84, 81), 6.5);
        _drawBadgeSign(canvas, const Offset(82, 18), '−', AppColors.pinkDark);

      case GameKind.numberLine:
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 100, 100),
          Paint()..color = const Color(0xFFEEF7FE),
        );
        final linePaint = Paint()
          ..color = AppColors.text
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(12, 58), const Offset(88, 58), linePaint);
        canvas.drawLine(const Offset(82, 51), const Offset(89, 58), linePaint);
        canvas.drawLine(const Offset(82, 65), const Offset(89, 58), linePaint);

        for (var i = 0; i < 5; i++) {
          final x = 18.0 + i * 15.5;
          canvas.drawLine(Offset(x, 51), Offset(x, 65), linePaint);
          canvas.drawCircle(
            Offset(x, 78),
            6.5,
            Paint()..color = i == 2 ? AppColors.orange : Colors.white,
          );
        }
        canvas.drawArc(
          const Rect.fromLTWH(18, 30, 31, 36),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = AppColors.blueDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        canvas.drawCircle(
          const Offset(49, 34),
          8,
          Paint()..color = AppColors.orange,
        );
        canvas.drawCircle(
          const Offset(49, 34),
          3,
          Paint()..color = Colors.white,
        );

      case GameKind.shapeMatch:
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 100, 100),
          Paint()..color = const Color(0xFFF8F2FD),
        );
        canvas.drawCircle(
          const Offset(30, 30),
          15,
          Paint()..color = AppColors.pinkDark,
        );
        canvas.drawPath(
          Path()
            ..moveTo(70, 14)
            ..lineTo(86, 44)
            ..lineTo(54, 44)
            ..close(),
          Paint()..color = AppColors.green,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(15, 56, 30, 30),
            const Radius.circular(6),
          ),
          Paint()..color = AppColors.blueDark,
        );
        canvas.drawPath(
          _miniStar(const Offset(70, 71), 16),
          Paint()..color = AppColors.star,
        );

      case GameKind.miniQuiz:
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 100, 100),
          Paint()..color = const Color(0xFFFFF4E4),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 16, 72, 48),
            const Radius.circular(16),
          ),
          Paint()..color = AppColors.orange,
        );
        final tp = TextPainter(
          text: const TextSpan(
            text: '7+5=?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(50 - tp.width / 2, 40 - tp.height / 2));

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 70, 33, 18),
            const Radius.circular(8),
          ),
          Paint()..color = AppColors.pink,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(53, 70, 33, 18),
            const Radius.circular(8),
          ),
          Paint()..color = AppColors.green,
        );
    }

    canvas.drawRRect(
      box.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.restore();
  }

  void _drawBadgeSign(Canvas c, Offset center, String symbol, Color bg) {
    c.drawCircle(center, 11, Paint()..color = bg);
    final tp = TextPainter(
      text: TextSpan(
        text: symbol,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  Path _miniStar(Offset center, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = center + Offset(math.cos(a) * rad, math.sin(a) * rad);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(covariant _GameArtPainter old) => old.kind != kind;
}

void drawMiniTree(Canvas c, Offset crownCenter, double r) {
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: crownCenter + Offset(0, r * 0.95),
        width: r * 0.36,
        height: r * 1.05,
      ),
      Radius.circular(r * 0.1),
    ),
    Paint()..color = AppColors.woodDark,
  );
  final dark = Paint()..color = AppColors.greenDark;
  final mid = Paint()..color = AppColors.green;
  final light = Paint()..color = const Color(0xFFA9DC85);

  c.drawCircle(crownCenter + Offset(-r * 0.52, r * 0.1), r * 0.54, dark);
  c.drawCircle(crownCenter + Offset(r * 0.52, r * 0.1), r * 0.54, dark);
  c.drawCircle(crownCenter + Offset(0, -r * 0.28), r * 0.64, dark);
  c.drawCircle(crownCenter + Offset(-r * 0.28, r * 0.05), r * 0.52, mid);
  c.drawCircle(crownCenter + Offset(r * 0.28, -r * 0.05), r * 0.52, mid);
  c.drawCircle(crownCenter + Offset(-r * 0.14, -r * 0.32), r * 0.32, light);
}

void drawMiniApple(Canvas c, Offset o, double r) {
  final body = Path()
    ..moveTo(o.dx, o.dy - r * 0.58)
    ..cubicTo(
      o.dx + r * 1.28,
      o.dy - r * 1.25,
      o.dx + r * 1.35,
      o.dy + r * 0.88,
      o.dx,
      o.dy + r * 0.95,
    )
    ..cubicTo(
      o.dx - r * 1.35,
      o.dy + r * 0.88,
      o.dx - r * 1.28,
      o.dy - r * 1.25,
      o.dx,
      o.dy - r * 0.58,
    )
    ..close();
  c.drawPath(body, Paint()..color = const Color(0xFFEF4B4B));
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-r * 0.38, -r * 0.18),
      width: r * 0.32,
      height: r * 0.46,
    ),
    Paint()..color = Colors.white.withAlpha(150),
  );
  c.drawLine(
    o + Offset(0, -r * 0.58),
    o + Offset(r * 0.1, -r * 1.02),
    Paint()
      ..color = AppColors.woodDark
      ..strokeWidth = r * 0.18
      ..strokeCap = StrokeCap.round,
  );
}