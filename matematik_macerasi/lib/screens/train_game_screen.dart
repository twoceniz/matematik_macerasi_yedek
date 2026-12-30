import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../widgets/forest_background.dart';
import '../widgets/game_widgets.dart';
import 'result_screen.dart';

enum _TrainPhase { join, answer, depart }

/// 🚂 TOPLAMA OYUNU: Vagonları Birleştir (Trenini Tamamla)
///
/// 1. Ekranda lokomotif + 2 vagon vardır, arka vagon ayrı bekler.
/// 2. Vagonlarda oyuncaklar vardır (örn. 3 ve 4).
/// 3. Çocuk vagonu sürükler, dokunur veya TELEFONU EĞER (ivmeölçer) → vagonlar birleşir.
/// 4. Ekranda "3 + 4 = ?" çıkar.
/// 5. Doğru cevapta tren düdük çalıp yoluna devam eder.
///
/// MEB: 1. sınıf toplamı 20'yi geçmeyen toplama (MAT.1.2.1-4),
/// 2. sınıf 100'e kadar eldesiz toplama + onluk/birlik (MAT.2.1.2, MAT.2.2.1-3).
class TrainGameScreen extends StatefulWidget {
  const TrainGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<TrainGameScreen> createState() => _TrainGameScreenState();
}

class _TrainGameScreenState extends State<TrainGameScreen>
    with TickerProviderStateMixin {
  static const int _totalRounds = 5;

  final math.Random _rng = math.Random();

  late final AnimationController _joinCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  /// -1 = sol dışarıda, 0 = istasyonda, 1 = sağdan çıktı
  late final AnimationController _moveCtrl = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: -1,
    duration: const Duration(milliseconds: 1500),
  );

  StreamSubscription<AccelerometerEvent>? _accelSub;
  bool _tiltActive = false;

  bool _showIntro = true;
  _TrainPhase _phase = _TrainPhase.join;
  int _round = 1;
  int _firstTryCorrect = 0;
  bool _mistakeThisRound = false;

  int _a = 3;
  int _b = 4;
  int _toyType = 0;
  List<int> _options = [6, 7, 8];
  final Set<int> _wrongPicks = {};
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';
  int get _answer => _a + _b;

  @override
  void initState() {
    super.initState();
    _generateRound();
    _startTiltSensor();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(
        'Vagonları birleştir! Vagonu sürükle ya da telefonu eğ.',
      );
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _joinCtrl.dispose();
    _moveCtrl.dispose();
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // MOBİL ÖZELLİK: İvmeölçer ile EĞME (telefonu eğince vagon kayar)
  // ---------------------------------------------------------------------------
  void _startTiltSensor() {
    try {
      _accelSub = accelerometerEventStream().listen(
        (event) {
          if (!mounted || _showIntro) return;
          final tilting = event.x.abs() > 3.0;
          if (tilting != _tiltActive) setState(() => _tiltActive = tilting);

          if (tilting &&
              _phase == _TrainPhase.join &&
              _moveCtrl.value == 0 &&
              !_joinCtrl.isAnimating) {
            final next = (_joinCtrl.value + 0.035).clamp(0.0, 1.0);
            _joinCtrl.value = next;
            if (next >= 1.0) _onJoined();
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // MEB sınırlarına uygun soru üretimi
  // ---------------------------------------------------------------------------
  void _generateRound() {
    _wrongPicks.clear();
    _isCorrect = null;
    _feedback = '';
    _mistakeThisRound = false;
    _toyType = _rng.nextInt(3);

    if (_grade == 1) {
      // 1. sınıf: Her vagonda en çok 9 oyuncak, toplam en çok 18 (20 içinde)
      _a = 1 + _rng.nextInt(9);
      _b = 1 + _rng.nextInt(math.min(9, 18 - _a));
    } else {
      // 2. sınıf: İki basamaklı, eldesiz (birlikler toplamı ≤ 9), toplam < 100
      final t1 = 1 + _rng.nextInt(4);
      final t2 = 1 + _rng.nextInt(math.min(4, 8 - t1));
      final o1 = 1 + _rng.nextInt(8);
      final o2 = 1 + _rng.nextInt(9 - o1);
      _a = t1 * 10 + o1;
      _b = t2 * 10 + o2;
    }
    _options = buildAnswerOptions(_answer, _grade, _rng.nextInt);
  }

  Future<void> _enterStation() async {
    _joinCtrl.value = 0;
    _moveCtrl.value = -1;
    setState(() => _phase = _TrainPhase.join);
    await _moveCtrl.animateTo(0, curve: Curves.easeOutCubic);
    if (!mounted) return;
    DeviceService.instance.speak(_joinSpeech);
  }

  String get _joinSpeech =>
      'Birinci vagonda $_a, ikinci vagonda $_b oyuncak var. Vagonları birleştir!';

  String get _questionSpeech => '$_a artı $_b kaç eder?';

  void _startGame() {
    setState(() => _showIntro = false);
    _enterStation();
  }

  // ---------------------------------------------------------------------------
  // Vagon birleştirme (sürükle / dokun / eğ)
  // ---------------------------------------------------------------------------
  Future<void> _joinByTap() async {
    if (_phase != _TrainPhase.join || _moveCtrl.value != 0) return;
    DeviceService.instance.vibrateTap();
    await _joinCtrl.animateTo(1, curve: Curves.easeInOut);
    _onJoined();
  }

  void _onDragUpdate(DragUpdateDetails d, double unit) {
    if (_phase != _TrainPhase.join || _moveCtrl.value != 0) return;
    _joinCtrl.value =
        (_joinCtrl.value + d.delta.dx / (48 * unit)).clamp(0.0, 1.0);
    if (_joinCtrl.value >= 1.0) _onJoined();
  }

  Future<void> _onDragEnd() async {
    if (_phase != _TrainPhase.join) return;
    if (_joinCtrl.value > 0.45) {
      await _joinCtrl.animateTo(1, curve: Curves.easeOut);
      _onJoined();
    } else {
      _joinCtrl.animateTo(0, curve: Curves.easeOut);
    }
  }

  void _onJoined() {
    if (_phase != _TrainPhase.join) return;
    DeviceService.instance.vibrateShake();
    setState(() => _phase = _TrainPhase.answer);
    DeviceService.instance.speak('Çat! Vagonlar birleşti. $_questionSpeech');
  }

  // ---------------------------------------------------------------------------
  // Cevap kontrolü
  // ---------------------------------------------------------------------------
  Future<void> _onOptionTap(int value) async {
    if (_phase != _TrainPhase.answer || _isCorrect == true) return;

    if (value == _answer) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeThisRound) _firstTryCorrect++;
      setState(() {
        _isCorrect = true;
        _feedback = 'Doğru! $_a + $_b = $_answer';
        _phase = _TrainPhase.depart;
      });
      DeviceService.instance.speak('Harika! Çuf çuf, tren yola çıkıyor!');

      await _moveCtrl.animateTo(1, curve: Curves.easeInCubic);
      if (!mounted) return;

      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateRound();
        });
        await _enterStation();
      } else {
        await _finishGame();
      }
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _wrongPicks.add(value);
        _isCorrect = false;
        _feedback = 'Oyuncakları birlikte sayalım, tekrar dene!';
      });
      DeviceService.instance.speak('Bir daha sayalım mı?');
    }
  }

  Future<void> _finishGame() async {
    final ratio = _firstTryCorrect / _totalRounds;
    final stars = ratio >= 0.8 ? 3 : (ratio >= 0.5 ? 2 : 1);
    final codes = <String>[
      if (widget.focusOutcomeCode != null) widget.focusOutcomeCode!,
      ...widget.game.outcomeCodesFor(_grade),
    ];

    final updated = await DatabaseHelper.instance.recordGameResult(
      gameId: widget.game.id,
      correct: _firstTryCorrect,
      total: _totalRounds,
      earnedStars: stars,
      outcomeCodes: codes,
    );
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          profile: updated ?? widget.profile,
          gameTitle: widget.game.title,
          correctCount: _firstTryCorrect,
          totalCount: _totalRounds,
          earnedStars: stars,
          outcomeCodes: codes.toSet().toList(),
          onReplay: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TrainGameScreen(
                  profile: updated ?? widget.profile,
                  game: widget.game,
                  focusOutcomeCode: widget.focusOutcomeCode,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  OptionState _stateFor(int value) {
    if (_phase == _TrainPhase.join) return OptionState.locked;
    if (_isCorrect == true && value == _answer) return OptionState.correct;
    if (_wrongPicks.contains(value)) return OptionState.wrong;
    return OptionState.idle;
  }

  String get _promptText {
    switch (_phase) {
      case _TrainPhase.join:
        return 'Arkadaki vagonu öndekine bağla!';
      case _TrainPhase.answer:
      case _TrainPhase.depart:
        return '$_a + $_b = ?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  GameTopBar(
                    title: widget.game.title,
                    onSpeak: () => DeviceService.instance.speak(
                      _phase == _TrainPhase.join
                          ? _joinSpeech
                          : _questionSpeech,
                    ),
                  ),
                  RoundProgressRow(
                    round: _round,
                    totalRounds: _totalRounds,
                    color: widget.game.color,
                    sensorActive: _tiltActive,
                    sensorIdleLabel: 'Eğ',
                    sensorActiveLabel: 'Eğildi!',
                  ),
                  const SizedBox(height: 6),
                  PromptCard(
                    text: _promptText,
                    subText: _grade == 2
                        ? 'Kutu = 10 oyuncak (onluk)  •  Top = 1 oyuncak (birlik)'
                        : null,
                  ),

                  // Tren sahnesi
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final unit = c.maxWidth / 400;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _joinByTap,
                          onHorizontalDragUpdate: (d) => _onDragUpdate(d, unit),
                          onHorizontalDragEnd: (_) => _onDragEnd(),
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_joinCtrl, _moveCtrl]),
                            builder: (context, _) => CustomPaint(
                              size: Size(c.maxWidth, c.maxHeight),
                              painter: _TrainScenePainter(
                                a: _a,
                                b: _b,
                                grade: _grade,
                                toyType: _toyType,
                                join: _joinCtrl.value,
                                move: _moveCtrl.value,
                                showNumbers: _phase != _TrainPhase.join,
                                showHint: _phase == _TrainPhase.join &&
                                    _moveCtrl.value == 0,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  if (_isCorrect != null)
                    FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: [
                        for (var i = 0; i < _options.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: AnswerOptionCard(
                              number: _options[i],
                              state: _stateFor(_options[i]),
                              onTap: () => _onOptionTap(_options[i]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  MascotHint(
                    character: _character,
                    cheer: _isCorrect == true,
                    text: _phase == _TrainPhase.join
                        ? 'Vagonu sağa sürükle, dokun ya da telefonu eğ!'
                        : (_isCorrect == true
                            ? 'Çuf çuf! Tren yola çıktı!'
                            : 'İki vagondaki oyuncakları birlikte say!'),
                  ),
                ],
              ),
              if (_showIntro)
                GameIntroOverlay(
                  kind: widget.game.kind,
                  character: _character,
                  color: widget.game.color,
                  sensorText: 'Telefonu Eğme Özelliği Aktif!',
                  instruction:
                      'Vagonları birleştir,\noyuncakları topla ve treni yola çıkar!',
                  onStart: _startGame,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lokomotif, 2 vagon, oyuncaklar, ray ve duman çizimi.
class _TrainScenePainter extends CustomPainter {
  _TrainScenePainter({
    required this.a,
    required this.b,
    required this.grade,
    required this.toyType,
    required this.join,
    required this.move,
    required this.showNumbers,
    required this.showHint,
  });

  final int a;
  final int b;
  final int grade;
  final int toyType;
  final double join;
  final double move;
  final bool showNumbers;
  final bool showHint;

  static const _toyColors = [
    AppColors.pinkDark,
    AppColors.blueDark,
    AppColors.starDark,
    AppColors.greenDark,
    AppColors.purpleDark,
  ];

  late double u;
  late double railY;

  @override
  void paint(Canvas canvas, Size size) {
    u = size.width / 400;
    railY = size.height * 0.68;

    _drawGroundAndRails(canvas, size);

    final dx = move * 430 * u;
    final wheelPhase = (move + join * 0.4) * 22;

    // Konumlar (400 birimlik genişlikte)
    const locoLeft = 288.0;
    const wagonALeft = 170.0;
    final wagonBLeft = 4 + 48 * join;

    canvas.save();
    canvas.translate(dx, 0);

    // Bağlantı halkaları
    _drawCoupling(canvas, 280, 288, true);
    _drawCoupling(canvas, wagonBLeft + 110, wagonALeft, join >= 0.99);

    _drawWagon(canvas, wagonBLeft, AppColors.purple, b, wheelPhase, 1);
    _drawWagon(canvas, wagonALeft, AppColors.blue, a, wheelPhase, 0);
    _drawLocomotive(canvas, locoLeft, wheelPhase);

    if (move.abs() > 0.02) _drawSmoke(canvas, locoLeft);

    if (showHint) _drawHintArrow(canvas, wagonBLeft + 112, wagonALeft - 4);

    canvas.restore();
  }

  void _drawGroundAndRails(Canvas c, Size size) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20, railY - 8 * u, size.width + 40, size.height),
        Radius.circular(30 * u),
      ),
      Paint()..color = AppColors.grass.withAlpha(200),
    );
    final sleeper = Paint()..color = AppColors.woodDark;
    for (var x = 4.0; x < 400; x += 24) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * u, railY - 1 * u, 14 * u, 8 * u),
          Radius.circular(2 * u),
        ),
        sleeper,
      );
    }
    c.drawLine(
      Offset(0, railY),
      Offset(size.width, railY),
      Paint()
        ..color = const Color(0xFF7E8798)
        ..strokeWidth = 3.5 * u,
    );
  }

  Offset _p(double x, double yFromRail) => Offset(x * u, railY - yFromRail * u);

  void _drawWheel(Canvas c, double x, double r, double phase) {
    final center = _p(x, r);
    c.drawCircle(center, r * u, Paint()..color = AppColors.text);
    c.drawCircle(
        center, r * 0.55 * u, Paint()..color = const Color(0xFFB8BFCC));
    final spoke = Paint()
      ..color = AppColors.text
      ..strokeWidth = 1.8 * u;
    for (var i = 0; i < 2; i++) {
      final ang = phase + i * math.pi / 2;
      final off = Offset(math.cos(ang), math.sin(ang)) * r * 0.55 * u;
      c.drawLine(center - off, center + off, spoke);
    }
  }

  void _drawCoupling(Canvas c, double fromX, double toX, bool connected) {
    final p = Paint()
      ..color = AppColors.text
      ..strokeWidth = 3.2 * u
      ..strokeCap = StrokeCap.round;
    if (connected) {
      c.drawLine(_p(fromX - 2, 24), _p(toX + 2, 24), p);
    } else {
      c.drawLine(_p(fromX - 2, 24), _p(fromX + 5, 24), p);
      c.drawLine(_p(toX - 5, 24), _p(toX + 2, 24), p);
    }
  }

  void _drawWagon(
    Canvas c,
    double left,
    Color color,
    int count,
    double phase,
    int seed,
  ) {
    const width = 110.0;
    const bottom = 18.0;
    const height = 64.0;

    // Gövde
    final body = RRect.fromRectAndRadius(
      Rect.fromPoints(_p(left, bottom + height), _p(left + width, bottom)),
      Radius.circular(9 * u),
    );
    c.drawRRect(body.shift(Offset(0, 3 * u)),
        Paint()..color = AppColors.shadowOf(color));
    c.drawRRect(body, Paint()..color = color);
    c.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * u
        ..color = Colors.white,
    );

    // İç pano
    final panel = RRect.fromRectAndRadius(
      Rect.fromPoints(
        _p(left + 7, bottom + height - 7),
        _p(left + width - 7, bottom + 9),
      ),
      Radius.circular(7 * u),
    );
    c.drawRRect(panel, Paint()..color = AppColors.cream);

    _drawWheel(c, left + 24, 10, phase);
    _drawWheel(c, left + width - 24, 10, phase);

    // Oyuncaklar
    final centerX = left + width / 2;
    if (grade == 1) {
      final row1 = math.min(count, 5);
      final row2 = count - row1;
      final row1Y = row2 == 0 ? bottom + 36 : bottom + 46;
      for (var i = 0; i < row1; i++) {
        _drawToy(
            c, Offset(centerX + (i - (row1 - 1) / 2) * 18, row1Y), 8, i + seed);
      }
      for (var i = 0; i < row2; i++) {
        _drawToy(c, Offset(centerX + (i - (row2 - 1) / 2) * 18, bottom + 24), 8,
            i + 5 + seed);
      }
    } else {
      final tens = count ~/ 10;
      final ones = count % 10;
      for (var i = 0; i < tens; i++) {
        _drawCrate(c, Offset(centerX + (i - (tens - 1) / 2) * 23, bottom + 45));
      }
      for (var i = 0; i < ones; i++) {
        _drawToy(c, Offset(centerX + (i - (ones - 1) / 2) * 10.5, bottom + 22),
            4.6, i + seed);
      }
    }

    // Sayı rozeti (birleşince)
    if (showNumbers) {
      final badgeCenter = _p(centerX, bottom + height + 17);
      c.drawCircle(badgeCenter, 15 * u, Paint()..color = Colors.white);
      c.drawCircle(
        badgeCenter,
        15 * u,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * u
          ..color = AppColors.shadowOf(color),
      );
      _text(c, '$count', badgeCenter, 16 * u, AppColors.text);
    }
  }

  void _drawToy(Canvas c, Offset logical, double r, int index) {
    final center = _p(logical.dx, logical.dy);
    final color = _toyColors[index % _toyColors.length];
    final rr = r * u;
    switch (toyType) {
      case 0: // Top
        c.drawCircle(center, rr, Paint()..color = color);
        c.drawLine(
          center - Offset(rr, 0),
          center + Offset(rr, 0),
          Paint()
            ..color = Colors.white.withAlpha(200)
            ..strokeWidth = rr * 0.28,
        );
        c.drawCircle(
          center - Offset(rr * 0.35, rr * 0.4),
          rr * 0.22,
          Paint()..color = Colors.white.withAlpha(220),
        );
      case 1: // Küp oyuncak
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: rr * 1.8, height: rr * 1.8),
          Radius.circular(rr * 0.35),
        );
        c.drawRRect(rect, Paint()..color = color);
        c.drawCircle(
            center, rr * 0.32, Paint()..color = Colors.white.withAlpha(220));
      default: // Yıldız
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final rad = i.isEven ? rr * 1.1 : rr * 0.5;
          final ang = -math.pi / 2 + i * math.pi / 5;
          final pt = center + Offset(math.cos(ang), math.sin(ang)) * rad;
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        c.drawPath(path..close(), Paint()..color = color);
    }
  }

  void _drawCrate(Canvas c, Offset logical) {
    final center = _p(logical.dx, logical.dy);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 21 * u, height: 17 * u),
      Radius.circular(3 * u),
    );
    c.drawRRect(rect, Paint()..color = AppColors.wood);
    c.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * u
        ..color = AppColors.woodDark,
    );
    _text(c, '10', center, 10 * u, AppColors.woodText);
  }

  void _drawLocomotive(Canvas c, double left, double phase) {
    const bottom = 18.0;
    // Kazan (gövde)
    final boiler = RRect.fromRectAndRadius(
      Rect.fromPoints(_p(left + 34, bottom + 50), _p(left + 98, bottom)),
      Radius.circular(12 * u),
    );
    c.drawRRect(
        boiler.shift(Offset(0, 3 * u)), Paint()..color = AppColors.orangeDark);
    c.drawRRect(boiler, Paint()..color = AppColors.orange);

    // Kabin
    final cabin = RRect.fromRectAndRadius(
      Rect.fromPoints(_p(left, bottom + 82), _p(left + 42, bottom)),
      Radius.circular(8 * u),
    );
    c.drawRRect(cabin, Paint()..color = AppColors.orangeDark);
    // Çatı
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(_p(left - 5, bottom + 90), _p(left + 47, bottom + 80)),
        Radius.circular(4 * u),
      ),
      Paint()..color = AppColors.woodDark,
    );
    // Pencere
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(_p(left + 8, bottom + 72), _p(left + 34, bottom + 48)),
        Radius.circular(5 * u),
      ),
      Paint()..color = AppColors.skyLight,
    );
    // Baca
    c.drawRect(
      Rect.fromPoints(_p(left + 74, bottom + 74), _p(left + 88, bottom + 50)),
      Paint()..color = AppColors.text,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(_p(left + 70, bottom + 80), _p(left + 92, bottom + 72)),
        Radius.circular(3 * u),
      ),
      Paint()..color = AppColors.text,
    );
    // Far
    c.drawCircle(
        _p(left + 97, bottom + 38), 6 * u, Paint()..color = AppColors.star);
    // Ön tampon
    c.drawPath(
      Path()
        ..moveTo(_p(left + 98, bottom + 14).dx, _p(left + 98, bottom + 14).dy)
        ..lineTo(_p(left + 108, bottom - 2).dx, _p(left + 108, bottom - 2).dy)
        ..lineTo(_p(left + 98, bottom - 2).dx, _p(left + 98, bottom - 2).dy)
        ..close(),
      Paint()..color = AppColors.text,
    );
    // Yıldız süsü
    _text(c, '★', _p(left + 62, bottom + 25), 18 * u, Colors.white);

    _drawWheel(c, left + 20, 14, phase);
    _drawWheel(c, left + 62, 10, phase);
    _drawWheel(c, left + 86, 10, phase);
  }

  void _drawSmoke(Canvas c, double left) {
    final t = (move * 6) % 1.0;
    for (var i = 0; i < 3; i++) {
      final k = (t + i / 3) % 1.0;
      final center = _p(left + 81 - k * 40, 18 + 88 + k * 34);
      c.drawCircle(
        center,
        (7 + k * 9) * u,
        Paint()..color = Colors.white.withAlpha((210 * (1 - k)).round()),
      );
    }
  }

  void _drawHintArrow(Canvas c, double fromX, double toX) {
    if (toX - fromX < 10) return;
    const y = 104.0;
    final p = Paint()
      ..color = AppColors.orangeDark
      ..strokeWidth = 4 * u
      ..strokeCap = StrokeCap.round;
    c.drawLine(_p(fromX, y), _p(toX, y), p);
    c.drawLine(_p(toX, y), _p(toX - 8, y + 7), p);
    c.drawLine(_p(toX, y), _p(toX - 8, y - 7), p);
  }

  void _text(Canvas c, String s, Offset center, double fontSize, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _TrainScenePainter old) =>
      old.join != join ||
      old.move != move ||
      old.a != a ||
      old.b != b ||
      old.showNumbers != showNumbers ||
      old.showHint != showHint ||
      old.toyType != toyType;
}