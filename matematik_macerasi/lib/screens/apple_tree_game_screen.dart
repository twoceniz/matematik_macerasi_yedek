import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/game_art.dart';
import '../widgets/game_widgets.dart';
import 'result_screen.dart';

/// Ağaçtaki tek bir elma (1. sınıfta hep 1; 2. sınıfta 10'luk altın + 1'lik kırmızı).
class _AppleToken {
  const _AppleToken({required this.value, required this.slot});

  final int value;

  /// Ağaç tacı üzerindeki konum (-1..1 normalize)
  final Offset slot;
}

/// 🍎 ÇIKARMA OYUNU: Elma Ağacı
///
/// Mantık (çıkarma = "azalma / ayrılma"):
/// 1. Ağaçta örneğin 9 elma var.
/// 2. Telefonu SALLA (ivmeölçer) veya ağaca dokun → 3 elma dalından çimene düşer.
/// 3. Ekranda "9 − 3 = ?" çıkar; çocuk AĞAÇTA KALAN elmaları bulur.
///
/// MEB: 1. sınıf 20 içinde onluk bozmadan çıkarma (MAT.1.2.1, 1.2.2, 1.2.4),
/// 2. sınıf 100'e kadar onluk bozmadan çıkarma (MAT.2.2.1, 2.2.2, 2.2.3).
class AppleTreeGameScreen extends StatefulWidget {
  const AppleTreeGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<AppleTreeGameScreen> createState() => _AppleTreeGameScreenState();
}

class _AppleTreeGameScreenState extends State<AppleTreeGameScreen>
    with TickerProviderStateMixin {
  static const int _totalRounds = 5;

  static const List<Offset> _crownSlots = [
    Offset(-0.48, -0.18),
    Offset(0.0, -0.46),
    Offset(0.48, -0.18),
    Offset(-0.26, 0.10),
    Offset(0.26, 0.10),
    Offset(-0.60, 0.24),
    Offset(0.0, 0.30),
    Offset(0.60, 0.24),
    Offset(-0.28, -0.38),
    Offset(0.28, -0.38),
    Offset(-0.12, -0.12),
    Offset(0.16, -0.14),
    Offset(-0.40, 0.40),
    Offset(0.40, 0.40),
  ];

  final math.Random _rng = math.Random();

  // İvmeölçer
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _tilt = 0;
  bool _shakeFlash = false;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);

  late final AnimationController _wobbleCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final AnimationController _dropCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  bool _showIntro = true;
  int _round = 1;
  int _firstTryCorrect = 0;
  bool _mistakeThisRound = false;

  int _start = 8;
  int _fall = 3;
  List<_AppleToken> _tokens = [];
  List<int> _fallingIdx = []; // _tokens içindeki düşecek elmaların indeksleri
  int _fallenCount = 0; // kaç tanesi düştü
  int _animFrom = 0; // şu an animasyonda düşmeye başlayan ilk elma

  List<int> _options = [4, 5, 6];
  final Set<int> _wrongPicks = {};
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';
  int get _answer => _start - _fall;
  bool get _allFallen => _fallenCount >= _fallingIdx.length;

  int get _fallenValue => _fallingIdx
      .take(_fallenCount)
      .fold<int>(0, (s, i) => s + _tokens[i].value);

  @override
  void initState() {
    super.initState();
    _generateRound();
    _startAccelerometer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(
        'Telefonu salla, elmalar düşsün. Ağaçta kaç elma kaldı bul!',
      );
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _wobbleCtrl.dispose();
    _dropCtrl.dispose();
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  String get _roundSpeech =>
      'Ağaçta $_start elma var. Telefonu salla, $_fall elma düşsün!';

  String get _questionSpeech =>
      '$_start eksi $_fall kaç eder? Ağaçta kaç elma kaldı?';

  // ---------------------------------------------------------------------------
  // MOBİL ÖZELLİK: İvmeölçer – EĞME (ağaç salınır) + SALLAMA (elmalar düşer)
  // ---------------------------------------------------------------------------
  void _startAccelerometer() {
    try {
      _accelSub = accelerometerEventStream().listen(
        (e) {
          if (!mounted) return;
          final targetTilt = (-e.x * 0.018).clamp(-0.09, 0.09);
          if ((targetTilt - _tilt).abs() > 0.006) {
            setState(() => _tilt = targetTilt);
          }
          final g = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
          final now = DateTime.now();
          if ((g - 9.8).abs() > 3.2 &&
              now.difference(_lastShake).inMilliseconds > 500) {
            _lastShake = now;
            _onShake();
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  void _onShake() {
    if (_showIntro) return;
    DeviceService.instance.vibrateShake();
    setState(() => _shakeFlash = true);
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _shakeFlash = false);
    });
    // Sallayınca kalan tüm düşecek elmalar birden düşer
    _dropApples(_fallingIdx.length - _fallenCount);
  }

  /// Dokunma yedeği: her dokunuşta 1 elma düşer
  void _onTreeTap() {
    if (_showIntro) return;
    DeviceService.instance.vibrateTap();
    _dropApples(1);
  }

  void _dropApples(int count) {
    if (count <= 0 || _allFallen || _dropCtrl.isAnimating) {
      _wobbleCtrl.forward(from: 0);
      return;
    }
    _wobbleCtrl.forward(from: 0);
    setState(() {
      _animFrom = _fallenCount;
      _fallenCount = math.min(_fallingIdx.length, _fallenCount + count);
    });
    _dropCtrl.forward(from: 0).then((_) {
      if (!mounted) return;
      if (_allFallen) {
        DeviceService.instance.speak(_questionSpeech);
        setState(() {});
      }
    });
  }

  // ---------------------------------------------------------------------------
  // MEB'e uygun soru üretimi (onluk bozmadan çıkarma)
  // ---------------------------------------------------------------------------
  List<_AppleToken> _buildTokens(int amount) {
    final list = <_AppleToken>[];
    var slot = 0;
    void add(int v) => list.add(
          _AppleToken(value: v, slot: _crownSlots[slot++ % _crownSlots.length]),
        );
    if (_grade == 1) {
      for (var i = 0; i < amount; i++) {
        add(1);
      }
    } else {
      for (var i = 0; i < amount ~/ 10; i++) {
        add(10);
      }
      for (var i = 0; i < amount % 10; i++) {
        add(1);
      }
    }
    return list;
  }

  void _generateRound() {
    _wrongPicks.clear();
    _isCorrect = null;
    _feedback = '';
    _mistakeThisRound = false;
    _fallenCount = 0;
    _animFrom = 0;
    _dropCtrl.value = 0;

    if (_grade == 1) {
      _start = 4 + _rng.nextInt(9); // 4..12
      _fall = 1 + _rng.nextInt(math.min(5, _start - 1));
      _tokens = _buildTokens(_start);
      // Düşecek elmalar ağacın farklı yerlerinden rastgele seçilir
      final idx = List<int>.generate(_tokens.length, (i) => i)..shuffle(_rng);
      _fallingIdx = idx.take(_fall).toList();
    } else {
      final t1 = 2 + _rng.nextInt(4); // 2..5 onluk
      final o1 = 2 + _rng.nextInt(5); // 2..6 birlik
      final t2 = 1 + _rng.nextInt(t1 - 1);
      final o2 = 1 + _rng.nextInt(o1 - 1);
      _start = t1 * 10 + o1;
      _fall = t2 * 10 + o2;
      _tokens = _buildTokens(_start);
      final tens = [
        for (var i = 0; i < _tokens.length; i++)
          if (_tokens[i].value == 10) i
      ]..shuffle(_rng);
      final ones = [
        for (var i = 0; i < _tokens.length; i++)
          if (_tokens[i].value == 1) i
      ]..shuffle(_rng);
      _fallingIdx = [...tens.take(t2), ...ones.take(o2)];
    }
    _options = buildAnswerOptions(_answer, _grade, _rng.nextInt);
  }

  // ---------------------------------------------------------------------------
  // Cevap kontrolü
  // ---------------------------------------------------------------------------
  Future<void> _onOptionTap(int value) async {
    if (!_allFallen || _isCorrect == true) return;

    if (value == _answer) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeThisRound) _firstTryCorrect++;
      setState(() {
        _isCorrect = true;
        _feedback = 'Doğru! $_start − $_fall = $_answer';
      });
      DeviceService.instance.speak('Harikasın! Ağaçta $_answer elma kaldı.');
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;

      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateRound();
        });
        DeviceService.instance.speak(_roundSpeech);
      } else {
        await _finishGame();
      }
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _wrongPicks.add(value);
        _isCorrect = false;
        _feedback = 'Ağaçta kalan elmaları sayalım!';
      });
      DeviceService.instance.speak('Ağaçta kalan elmaları bir daha sayalım.');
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
                builder: (_) => AppleTreeGameScreen(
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

  OptionState _stateFor(int v) {
    if (!_allFallen) return OptionState.locked;
    if (_isCorrect == true && v == _answer) return OptionState.correct;
    if (_wrongPicks.contains(v)) return OptionState.wrong;
    return OptionState.idle;
  }

  @override
  Widget build(BuildContext context) {
    final equation =
        _allFallen ? '$_start − $_fall = ?' : '$_start − $_fallenValue …';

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
                      _allFallen ? _questionSpeech : _roundSpeech,
                    ),
                  ),
                  RoundProgressRow(
                    round: _round,
                    totalRounds: _totalRounds,
                    color: widget.game.color,
                    sensorActive: _shakeFlash,
                    sensorIdleLabel: 'Salla',
                    sensorActiveLabel: 'Sallandı!',
                  ),
                  const SizedBox(height: 6),
                  PromptCard(
                    text: _allFallen
                        ? 'Ağaçta kaç elma kaldı?'
                        : 'Ağaçta $_start elma var.\nSalla, $_fall elma düşsün!',
                    subText: _grade == 2
                        ? 'Altın elma = 10 (onluk)  •  Kırmızı elma = 1 (birlik)'
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      equation,
                      style: AppTheme.font(
                        size: 22,
                        weight: FontWeight.w700,
                        color: AppColors.woodText,
                      ),
                    ),
                  ),

                  // Ağaç sahnesi
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _onTreeTap,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_wobbleCtrl, _dropCtrl]),
                        builder: (context, _) {
                          final wobble =
                              math.sin(_wobbleCtrl.value * math.pi * 4) *
                                  (1 - _wobbleCtrl.value) *
                                  0.08;
                          return CustomPaint(
                            size: Size.infinite,
                            painter: _TreeScenePainter(
                              tokens: _tokens,
                              fallingIdx: _fallingIdx,
                              fallenCount: _fallenCount,
                              animFrom: _animFrom,
                              dropT:
                                  Curves.bounceOut.transform(_dropCtrl.value),
                              tilt: _tilt + wobble,
                            ),
                          );
                        },
                      ),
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
                    text: !_allFallen
                        ? 'Telefonu salla ya da ağaca dokun! ($_fallenValue/$_fall düştü)'
                        : (_isCorrect == true
                            ? 'Süpersin!'
                            : 'Düşenleri değil, ağaçta kalanları say!'),
                  ),
                ],
              ),
              if (_showIntro)
                GameIntroOverlay(
                  kind: widget.game.kind,
                  character: _character,
                  color: widget.game.color,
                  sensorText: 'Telefonu Sallama Özelliği Aktif!',
                  instruction:
                      'Ağacı salla, elmalar düşsün.\nAğaçta kaç elma kaldı bul!',
                  onStart: () {
                    setState(() => _showIntro = false);
                    DeviceService.instance.speak(_roundSpeech);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ağaç (eğme ile salınır), daldaki elmalar, düşen ve çimendeki elmalar.
class _TreeScenePainter extends CustomPainter {
  _TreeScenePainter({
    required this.tokens,
    required this.fallingIdx,
    required this.fallenCount,
    required this.animFrom,
    required this.dropT,
    required this.tilt,
  });

  final List<_AppleToken> tokens;
  final List<int> fallingIdx;
  final int fallenCount;
  final int animFrom;
  final double dropT;
  final double tilt;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width * 0.30, size.height / 3.0);
    final appleR = (r * 0.19).clamp(10.0, 17.0);
    final crown = Offset(size.width / 2, r * 0.98 + 4);
    final trunkBottom = crown.dy + r * 1.47;
    final groundY = trunkBottom + appleR * 0.4;

    // Çimen tepesi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, trunkBottom + appleR * 0.6),
        width: size.width * 0.92,
        height: appleR * 3.4,
      ),
      Paint()..color = AppColors.grass,
    );

    Offset slotPos(_AppleToken t) =>
        crown + Offset(t.slot.dx * r * 1.12, t.slot.dy * r * 0.92);

    Offset groundPos(int order) {
      final n = fallingIdx.length;
      final maxStep = math.max(1, (n + 1) ~/ 2 - 1);
      final available = size.width / 2 - r * 0.32 - appleR * 2.2;
      final spacing = math.min(appleR * 2.5, available / maxStep);
      // Gövdenin iki yanına sırayla diz
      final side = order.isEven ? 1 : -1;
      final step = order ~/ 2;
      final x = size.width / 2 + side * (r * 0.32 + appleR + step * spacing);
      return Offset(x, groundY);
    }

    final fallenSet = fallingIdx.take(fallenCount).toSet();

    // 1) Ağaç + daldaki elmalar (eğme açısıyla döner)
    canvas.save();
    canvas.translate(size.width / 2, trunkBottom);
    canvas.rotate(tilt);
    canvas.translate(-size.width / 2, -trunkBottom);
    drawMiniTree(canvas, crown, r);
    for (var i = 0; i < tokens.length; i++) {
      if (fallenSet.contains(i)) continue;
      _drawToken(canvas, slotPos(tokens[i]), tokens[i], appleR);
    }
    canvas.restore();

    // 2) Düşen / çimendeki elmalar
    for (var order = 0; order < fallenCount; order++) {
      final token = tokens[fallingIdx[order]];
      final end = groundPos(order);
      final pos =
          order >= animFrom ? Offset.lerp(slotPos(token), end, dropT)! : end;
      _drawToken(canvas, pos, token, appleR);
    }
  }

  void _drawToken(Canvas c, Offset o, _AppleToken t, double r) {
    if (t.value == 10) {
      final rr = r * 1.15;
      c.drawCircle(o, rr, Paint()..color = AppColors.star);
      c.drawCircle(
        o,
        rr,
        Paint()
          ..color = AppColors.woodDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '10',
          style: TextStyle(
            fontSize: rr * 0.95,
            fontWeight: FontWeight.w900,
            color: AppColors.woodText,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
    } else {
      drawMiniApple(c, o, r);
    }
  }

  @override
  bool shouldRepaint(covariant _TreeScenePainter old) => true;
}