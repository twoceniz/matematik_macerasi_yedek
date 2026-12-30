import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum FoxPose { idle, wave, cheer, point, think }

/// Seçilen karaktere ('fox', 'panda', 'rabbit', 'bear') göre tam boy veya
/// sadece baş (avatar) çizen dinamik maskot bileşeni.
class FoxMascot extends StatefulWidget {
  const FoxMascot({
    super.key,
    this.character = 'fox',
    this.size = 160,
    this.pose = FoxPose.idle,
    this.animate = true,
    this.headOnly = false,
  });

  /// 'fox' | 'panda' | 'rabbit' | 'bear'
  final String character;
  final double size;
  final FoxPose pose;
  final bool animate;
  final bool headOnly;

  @override
  State<FoxMascot> createState() => _FoxMascotState();
}

class _FoxMascotState extends State<FoxMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant FoxMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = widget.headOnly ? 1.0 : 240 / 200;
    return Semantics(
      label: 'Maskot karakter',
      image: true,
      child: SizedBox(
        width: widget.size,
        height: widget.size * aspect,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _MascotPainter(
              character: widget.character,
              t: widget.animate ? _c.value : 0,
              pose: widget.pose,
              headOnly: widget.headOnly,
            ),
          ),
        ),
      ),
    );
  }
}

class _CharPalette {
  const _CharPalette({
    required this.fur,
    required this.limb,
    required this.pawTip,
    required this.belly,
    required this.innerEar,
    required this.outline,
    required this.pad,
  });

  final Color fur;
  final Color limb;
  final Color pawTip;
  final Color belly;
  final Color innerEar;
  final Color outline;
  final Color pad;
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.character,
    required this.t,
    required this.pose,
    required this.headOnly,
  });

  final String character;
  final double t;
  final FoxPose pose;
  final bool headOnly;

  static const ink = Color(0xFF2E2A33);

  _CharPalette get _pal => switch (character) {
        'panda' => const _CharPalette(
            fur: Color(0xFFFFFFFF),
            limb: Color(0xFF393742),
            pawTip: Color(0xFF2D2B34),
            belly: Color(0xFFF3F6FA),
            innerEar: Color(0xFF5D5A68),
            outline: Color(0xFF32303A),
            pad: Color(0xFFF5A4B8),
          ),
        'rabbit' => const _CharPalette(
            fur: Color(0xFFFFFFFF),
            limb: Color(0xFFFFF7FA),
            pawTip: Color(0xFFF8DCE5),
            belly: Color(0xFFFFEEF3),
            innerEar: Color(0xFFF5A4B8),
            outline: Color(0xFFB38695),
            pad: Color(0xFFF5A4B8),
          ),
        'bear' => const _CharPalette(
            fur: Color(0xFFB87E49),
            limb: Color(0xFFA9703D),
            pawTip: Color(0xFF935E2F),
            belly: Color(0xFFF2D5B3),
            innerEar: Color(0xFFEAC9A3),
            outline: Color(0xFF73471F),
            pad: Color(0xFFEAC9A3),
          ),
        _ => const _CharPalette(
            fur: Color(0xFFF7923A),
            limb: Color(0xFFF7923A),
            pawTip: Color(0xFFD9701F),
            belly: Color(0xFFFFFBF3),
            innerEar: Color(0xFFFFD9B8),
            outline: Color(0xFF9A5420),
            pad: Color(0xFFFFD9B8),
          ),
      };

  Paint get _stroke => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round
    ..color = _pal.outline;

  void _fs(Canvas c, Path p, Color color, {bool stroke = true}) {
    c.drawPath(p, Paint()..color = color);
    if (stroke) c.drawPath(p, _stroke);
  }

  Path _oval(double cx, double cy, double w, double h) => Path()
    ..addOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h));

  @override
  void paint(Canvas canvas, Size size) {
    final wave = math.sin(t * 2 * math.pi);
    canvas.save();
    if (headOnly) {
      final s = size.width / 150;
      canvas.scale(s);
      canvas.translate(-25, -8);
      _head(canvas, wave);
      _scarf(canvas, withTail: false);
      canvas.restore();
      return;
    }

    final s = size.width / 200;
    canvas.scale(s);
    canvas.translate(0, wave * 2.5);

    _tail(canvas, wave);
    _body(canvas);
    _arms(canvas, wave, front: false);
    _head(canvas, wave);
    _scarf(canvas, withTail: true);
    _arms(canvas, wave, front: true);
    canvas.restore();
  }

  void _tail(Canvas c, double wave) {
    final p = _pal;
    switch (character) {
      case 'rabbit':
        // Ponpon tavşan kuyruğu
        _fs(c, _oval(54, 198 + wave * 1.5, 28, 28), Colors.white);
      case 'panda':
        _fs(c, _oval(56, 202, 22, 22), p.limb);
      case 'bear':
        _fs(c, _oval(56, 200, 24, 24), p.pawTip);
      default:
        c.save();
        c.translate(80, 195);
        c.rotate(wave * 0.06);
        c.translate(-80, -195);
        final tail = Path()
          ..moveTo(82, 200)
          ..cubicTo(25, 212, -2, 160, 22, 108)
          ..cubicTo(40, 128, 62, 150, 92, 172)
          ..close();
        _fs(c, tail, p.fur);
        final tip = Path()
          ..moveTo(22, 108)
          ..cubicTo(10, 132, 12, 150, 22, 160)
          ..cubicTo(30, 146, 40, 134, 48, 132)
          ..cubicTo(38, 124, 30, 116, 22, 108)
          ..close();
        _fs(c, tip, p.belly);
        c.restore();
    }
  }

  void _body(Canvas c) {
    final p = _pal;
    // Ayaklar
    _fs(c, _oval(80, 224, 34, 20), p.pawTip);
    _fs(c, _oval(120, 224, 34, 20), p.pawTip);
    // Gövde
    _fs(c, _oval(100, 184, 84, 86), p.fur);
    // Panda için omuz bandı detayı
    if (character == 'panda') {
      final band = Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(62, 150, 76, 22),
          const Radius.circular(11),
        ));
      c.drawPath(band, Paint()..color = p.limb);
    }
    // Karın
    _fs(c, _oval(100, 194, 50, 56), p.belly, stroke: false);
  }

  void _paw(Canvas c, Offset from, Offset to) {
    final pal = _pal;
    final o = Paint()
      ..color = pal.outline
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;
    final p = Paint()
      ..color = pal.limb
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    c.drawLine(from, to, o);
    c.drawLine(from, to, p);
    c.drawCircle(to, 10.5, Paint()..color = pal.pawTip);
    c.drawCircle(to, 10.5, _stroke);
    c.drawCircle(to, 4.5, Paint()..color = pal.pad);
  }

  void _arms(Canvas c, double wave, {required bool front}) {
    const l = Offset(66, 164);
    const r = Offset(134, 164);
    switch (pose) {
      case FoxPose.idle:
        if (!front) {
          _paw(c, l, const Offset(46, 192));
          _paw(c, r, const Offset(154, 192));
        }
      case FoxPose.wave:
        if (!front) {
          _paw(c, l, const Offset(46, 192));
          final a = -0.52 + wave * 0.24;
          _paw(c, r, r + Offset(math.cos(a) * 46, math.sin(a) * 46));
        }
      case FoxPose.cheer:
        if (!front) {
          final j = wave * 4;
          _paw(c, l, Offset(32, 126 + j));
          _paw(c, r, Offset(168, 126 - j));
        }
      case FoxPose.point:
        if (!front) {
          _paw(c, l, const Offset(46, 192));
          _paw(c, r, Offset(178 + wave * 3, 152));
        }
      case FoxPose.think:
        if (!front) _paw(c, l, const Offset(46, 192));
        if (front) _paw(c, r, const Offset(122, 142));
    }
  }

  void _drawEars(Canvas c) {
    final p = _pal;
    switch (character) {
      case 'rabbit':
        // Uzun sevimli tavşan kulakları
        c.save();
        c.translate(74, 58);
        c.rotate(-0.12);
        _fs(c, _oval(0, -24, 24, 54), p.fur);
        _fs(c, _oval(0, -22, 11, 36), p.innerEar, stroke: false);
        c.restore();

        c.save();
        c.translate(126, 58);
        c.rotate(0.12);
        _fs(c, _oval(0, -24, 24, 54), p.fur);
        _fs(c, _oval(0, -22, 11, 36), p.innerEar, stroke: false);
        c.restore();

      case 'panda':
        _fs(c, _oval(56, 48, 34, 34), p.limb);
        _fs(c, _oval(144, 48, 34, 34), p.limb);
        _fs(c, _oval(56, 49, 16, 16), p.innerEar, stroke: false);
        _fs(c, _oval(144, 49, 16, 16), p.innerEar, stroke: false);

      case 'bear':
        _fs(c, _oval(56, 48, 34, 34), p.fur);
        _fs(c, _oval(144, 48, 34, 34), p.fur);
        _fs(c, _oval(56, 49, 17, 17), p.innerEar, stroke: false);
        _fs(c, _oval(144, 49, 17, 17), p.innerEar, stroke: false);

      default: // fox
        final le = Path()
          ..moveTo(48, 74)
          ..quadraticBezierTo(50, 30, 64, 14)
          ..quadraticBezierTo(84, 30, 96, 50)
          ..close();
        final re = Path()
          ..moveTo(152, 74)
          ..quadraticBezierTo(150, 30, 136, 14)
          ..quadraticBezierTo(116, 30, 104, 50)
          ..close();
        _fs(c, le, p.fur);
        _fs(c, re, p.fur);
        final lei = Path()
          ..moveTo(58, 66)
          ..quadraticBezierTo(60, 40, 66, 28)
          ..quadraticBezierTo(80, 42, 86, 54)
          ..close();
        final rei = Path()
          ..moveTo(142, 66)
          ..quadraticBezierTo(140, 40, 134, 28)
          ..quadraticBezierTo(120, 42, 114, 54)
          ..close();
        _fs(c, lei, p.innerEar, stroke: false);
        _fs(c, rei, innerEarColor, stroke: false);
    }
  }

  Color get innerEarColor => _pal.innerEar;

  void _head(Canvas c, double wave) {
    final p = _pal;
    final tilt = pose == FoxPose.think ? 0.08 : wave * 0.025;
    c.save();
    c.translate(100, 130);
    c.rotate(tilt);
    c.translate(-100, -130);

    _drawEars(c);

    // Kafa şekli
    if (character == 'fox') {
      final head = Path()
        ..moveTo(100, 44)
        ..cubicTo(140, 44, 166, 70, 164, 100)
        ..quadraticBezierTo(170, 108, 160, 112)
        ..cubicTo(150, 132, 126, 142, 100, 142)
        ..cubicTo(74, 142, 50, 132, 40, 112)
        ..quadraticBezierTo(30, 108, 36, 100)
        ..cubicTo(34, 70, 60, 44, 100, 44)
        ..close();
      _fs(c, head, p.fur);

      final mask = Path()
        ..moveTo(40, 100)
        ..cubicTo(56, 108, 80, 106, 100, 116)
        ..cubicTo(120, 106, 144, 108, 160, 100)
        ..quadraticBezierTo(166, 108, 158, 113)
        ..cubicTo(148, 132, 126, 141, 100, 141)
        ..cubicTo(74, 141, 52, 132, 42, 113)
        ..quadraticBezierTo(34, 108, 40, 100)
        ..close();
      _fs(c, mask, p.belly, stroke: false);

      final brow = Path()
        ..moveTo(100, 46)
        ..quadraticBezierTo(92, 62, 100, 76)
        ..quadraticBezierTo(108, 62, 100, 46)
        ..close();
      _fs(c, brow, p.pawTip, stroke: false);
    } else {
      // Panda, Tavşan ve Ayı için yumuşak tombul kafa
      _fs(c, _oval(100, 96, 120, 96), p.fur);

      if (character == 'bear') {
        // Ayının krem rengi burun çevresi
        _fs(c, _oval(100, 114, 52, 38), p.belly, stroke: false);
      } else if (character == 'panda') {
        // Pandanın göz çevresi siyah lekeleri
        c.save();
        c.translate(74, 92);
        c.rotate(-0.22);
        _fs(c, _oval(0, 0, 28, 34), p.limb, stroke: false);
        c.restore();

        c.save();
        c.translate(126, 92);
        c.rotate(0.22);
        _fs(c, _oval(0, 0, 28, 34), p.limb, stroke: false);
        c.restore();
      }
    }

    // Gözler (göz kırpma animasyonlu)
    final blink = (t > 0.92 && t < 0.97) ? 0.15 : 1.0;
    final happy = pose == FoxPose.cheer;
    final eyeStrokeColor = character == 'panda' ? Colors.white : ink;
    for (final x in [76.0, 124.0]) {
      if (happy) {
        final arc = Path()
          ..moveTo(x - 9, 92)
          ..quadraticBezierTo(x, 80, x + 9, 92);
        c.drawPath(
          arc,
          Paint()
            ..color = eyeStrokeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
      } else {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, 90), width: 16, height: 20 * blink),
          Paint()..color = ink,
        );
        if (blink > 0.5) {
          c.drawCircle(Offset(x + 3, 85), 4, Paint()..color = Colors.white);
          c.drawCircle(Offset(x - 3, 95), 1.8, Paint()..color = Colors.white);
        }
      }
    }

    // Pembe yanak allığı
    final blush = Paint()..color = AppColors.pink.withAlpha(155);
    c.drawOval(
        Rect.fromCenter(center: const Offset(58, 112), width: 18, height: 10),
        blush);
    c.drawOval(
        Rect.fromCenter(center: const Offset(142, 112), width: 18, height: 10),
        blush);

    // Burun
    final noseColor = character == 'rabbit' ? AppColors.pinkDark : ink;
    final nose = Path()
      ..moveTo(92, 112)
      ..quadraticBezierTo(100, 107, 108, 112)
      ..quadraticBezierTo(104, 121, 100, 121)
      ..quadraticBezierTo(96, 121, 92, 112)
      ..close();
    c.drawPath(nose, Paint()..color = noseColor);
    c.drawCircle(const Offset(97, 112), 1.8, Paint()..color = Colors.white);

    // Gülümseyen ağız
    final mouth = Path()
      ..moveTo(89, 124)
      ..quadraticBezierTo(100, 140, 111, 124)
      ..quadraticBezierTo(100, 129, 89, 124)
      ..close();
    c.drawPath(mouth, Paint()..color = const Color(0xFF7A2E2E));
    final tongue = Path()
      ..moveTo(94, 130)
      ..quadraticBezierTo(100, 138, 106, 130)
      ..quadraticBezierTo(100, 127, 94, 130)
      ..close();
    c.drawPath(tongue, Paint()..color = const Color(0xFFFF8FA3));

    c.restore();
  }

  void _scarf(Canvas c, {required bool withTail}) {
    const g = AppColors.green;
    const gd = AppColors.greenDark;
    final band = Path()
      ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(60, 134, 80, 20),
        const Radius.circular(10),
      ));
    _fs(c, band, g);
    final stripe = Paint()
      ..color = gd
      ..strokeWidth = 3;
    for (var x = 72.0; x < 135; x += 14) {
      c.drawLine(Offset(x, 137), Offset(x - 4, 151), stripe);
    }
    if (withTail) {
      final end = Path()
        ..moveTo(116, 148)
        ..lineTo(134, 148)
        ..lineTo(140, 182)
        ..lineTo(122, 184)
        ..close();
      _fs(c, end, g);
      for (var i = 0; i < 4; i++) {
        final x = 124.0 + i * 4.5;
        c.drawLine(
          Offset(x, 184 - i * 0.5),
          Offset(x, 191 - i * 0.5),
          Paint()
            ..color = gd
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
      c.drawLine(const Offset(119, 162), const Offset(137, 161), stripe);
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) =>
      old.character != character ||
      old.t != t ||
      old.pose != pose ||
      old.headOnly != headOnly;
}
