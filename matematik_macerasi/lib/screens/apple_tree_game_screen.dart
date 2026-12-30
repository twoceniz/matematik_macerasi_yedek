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
import '../widgets/fox_mascot.dart';
import '../widgets/game_art.dart';
import '../widgets/ui_kit.dart';
import 'result_screen.dart';

class _AppleToken {
  const _AppleToken({
    required this.value,
    required this.slot,
  });

  final int value;
  final Offset slot;
}

/// 6. ELMA AĞACI (Toplama) ve DÜŞEN ELMALAR (Çıkarma) Oyunu.
class AppleTreeGameScreen extends StatefulWidget {
  const AppleTreeGameScreen({
    super.key,
    required this.profile,
    required this.game,
    required this.isSubtraction,
  });

  final UserProfile? profile;
  final GameInfo game;
  final bool isSubtraction;

  @override
  State<AppleTreeGameScreen> createState() => _AppleTreeGameScreenState();
}

class _AppleTreeGameScreenState extends State<AppleTreeGameScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalRounds = 5;

  static const List<Offset> _crownSlots = [
    Offset(-0.48, -0.18),
    Offset(0.0, -0.42),
    Offset(0.48, -0.18),
    Offset(-0.26, 0.08),
    Offset(0.26, 0.08),
    Offset(-0.56, 0.22),
    Offset(0.0, 0.28),
    Offset(0.56, 0.22),
    Offset(-0.28, -0.34),
    Offset(0.28, -0.34),
    Offset(-0.14, -0.10),
    Offset(0.16, -0.10),
    Offset(-0.40, 0.36),
    Offset(0.40, 0.36),
  ];

  final math.Random _rng = math.Random();

  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _tiltAngle = 0.0;
  bool _shakeFlash = false;
  DateTime _lastShakeAt = DateTime.fromMillisecondsSinceEpoch(0);

  late final AnimationController _wobbleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool _showVisualIntro = true;
  int _round = 1;
  int _firstTryCorrectCount = 0;
  bool _mistakeInCurrentRound = false;

  int _startNumber = 3;
  int _changeNumber = 2;
  int _targetAnswer = 5;
  List<int> _options = [4, 5, 6];
  int? _selectedOption;

  List<_AppleToken> _initialTokens = [];
  List<_AppleToken> _changeTokens = [];
  int _appliedTokenCount = 0;

  bool? _isAnswerCorrect;
  String _feedbackText = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';
  bool get _allStepsApplied => _appliedTokenCount >= _changeTokens.length;

  @override
  void initState() {
    super.initState();
    _generateRound();
    _startAccelerometer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(_introSpeechText);
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _wobbleController.dispose();
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  String get _introSpeechText => widget.isSubtraction
      ? 'Telefonu salla ya da ağaca dokun, düşen elmalarla çıkarmayı bul!'
      : 'Telefonu salla ya da sepete dokun, ağaca elma ekleyip toplamı bul!';

  String get _roundPromptText {
    if (widget.isSubtraction) {
      return 'Ağaçta $_startNumber değerinde elma var.\n$_changeNumber çıkar, kaç kaldı?';
    }
    return 'Ağaca $_changeNumber değerinde elma daha ekle.\nToplam kaç oldu?';
  }

  String get _roundSpeechText {
    if (widget.isSubtraction) {
      return 'Ağaçta $_startNumber elma var. Telefonu salla, $_changeNumber elma düşsün. Kaç elma kaldı?';
    }
    return 'Ağaçta $_startNumber elma var. Ağaca $_changeNumber elma daha ekle. Toplam kaç elma var?';
  }

  /// Telefonun ivmeölçer sensörünü (`sensors_plus`) dinler.
  void _startAccelerometer() {
    try {
      _accelSub = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          if (!mounted) return;

          final targetTilt = (-event.x * 0.018).clamp(-0.09, 0.09);
          if ((targetTilt - _tiltAngle).abs() > 0.006) {
            setState(() => _tiltAngle = targetTilt);
          }

          final gForce = math.sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          final now = DateTime.now();
          if ((gForce - 9.8).abs() > 3.2 &&
              now.difference(_lastShakeAt).inMilliseconds > 450) {
            _lastShakeAt = now;
            _onPhoneShaken();
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  void _onPhoneShaken() {
    if (_showVisualIntro) {
      setState(() => _showVisualIntro = false);
      DeviceService.instance.vibrateShake();
      DeviceService.instance.speak(_roundSpeechText);
      return;
    }

    _wobbleController.forward(from: 0);
    DeviceService.instance.vibrateShake();
    setState(() => _shakeFlash = true);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _shakeFlash = false);
    });

    if (!_allStepsApplied) {
      setState(() {
        if (widget.isSubtraction) {
          _appliedTokenCount = _changeTokens.length;
        } else {
          _appliedTokenCount++;
        }
      });
    }
  }

  void _applyOneStepByTouch() {
    if (_allStepsApplied) return;
    _wobbleController.forward(from: 0);
    DeviceService.instance.vibrateTap();
    setState(() {
      _appliedTokenCount++;
    });
  }

  List<_AppleToken> _buildTokens(int amount, int startSlotIndex) {
    final tokens = <_AppleToken>[];
    var slotIdx = startSlotIndex;
    Offset nextSlot() {
      final base = _crownSlots[slotIdx % _crownSlots.length];
      slotIdx++;
      return base;
    }

    if (_grade == 1) {
      for (var i = 0; i < amount; i++) {
        tokens.add(_AppleToken(value: 1, slot: nextSlot()));
      }
    } else {
      final tens = amount ~/ 10;
      final ones = amount % 10;
      for (var i = 0; i < tens; i++) {
        tokens.add(_AppleToken(value: 10, slot: nextSlot()));
      }
      for (var i = 0; i < ones; i++) {
        tokens.add(_AppleToken(value: 1, slot: nextSlot()));
      }
    }
    return tokens;
  }

  void _generateRound() {
    _mistakeInCurrentRound = false;
    _selectedOption = null;
    _isAnswerCorrect = null;
    _feedbackText = '';
    _appliedTokenCount = 0;

    if (_grade == 1) {
      if (!widget.isSubtraction) {
        _startNumber = 2 + _rng.nextInt(7);
        final maxAdd = math.min(6, 14 - _startNumber);
        _changeNumber = 1 + _rng.nextInt(maxAdd);
        _targetAnswer = _startNumber + _changeNumber;
        _initialTokens = _buildTokens(_startNumber, 0);
        _changeTokens = _buildTokens(_changeNumber, _initialTokens.length);
      } else {
        _startNumber = 4 + _rng.nextInt(9);
        _changeNumber = 1 + _rng.nextInt(math.min(5, _startNumber - 1));
        _targetAnswer = _startNumber - _changeNumber;
        _initialTokens = _buildTokens(_startNumber, 0);
        _changeTokens = _initialTokens
            .sublist(_initialTokens.length - _changeNumber);
      }
    } else {
      if (!widget.isSubtraction) {
        final t1 = 1 + _rng.nextInt(4);
        final o1 = 1 + _rng.nextInt(5);
        final t2 = 1 + _rng.nextInt(3);
        final o2 = 1 + _rng.nextInt(4);
        _startNumber = t1 * 10 + o1;
        _changeNumber = t2 * 10 + o2;
        _targetAnswer = _startNumber + _changeNumber;
        _initialTokens = _buildTokens(_startNumber, 0);
        _changeTokens = _buildTokens(_changeNumber, _initialTokens.length);
      } else {
        final t1 = 2 + _rng.nextInt(4);
        final o1 = 2 + _rng.nextInt(5);
        final t2 = 1 + _rng.nextInt(t1 - 1);
        final o2 = 1 + _rng.nextInt(o1 - 1);
        _startNumber = t1 * 10 + o1;
        _changeNumber = t2 * 10 + o2;
        _targetAnswer = _startNumber - _changeNumber;

        final all = _buildTokens(_startNumber, 0);
        final falling = <_AppleToken>[];
        final kept = <_AppleToken>[];
        var needTen = t2;
        var needOne = o2;
        for (final tok in all.reversed) {
          if (tok.value == 10 && needTen > 0) {
            falling.add(tok);
            needTen--;
          } else if (tok.value == 1 && needOne > 0) {
            falling.add(tok);
            needOne--;
          } else {
            kept.add(tok);
          }
        }
        _initialTokens = [...kept.reversed, ...falling];
        _changeTokens = falling;
      }
    }

    final set = <int>{_targetAnswer};
    final step = _grade == 1 ? 1 : (_rng.nextBool() ? 1 : 10);
    var offset = 1;
    while (set.length < 3) {
      final candidate = _rng.nextBool()
          ? _targetAnswer + offset * step
          : _targetAnswer - offset * step;
      if (candidate >= 0 && candidate <= (_grade == 1 ? 20 : 100)) {
        set.add(candidate);
      }
      offset++;
    }
    _options = set.toList()..sort();
  }

  Future<void> _checkAnswer() async {
    if (_selectedOption == null || _isAnswerCorrect == true) return;

    if (!_allStepsApplied) {
      setState(() => _appliedTokenCount = _changeTokens.length);
    }

    if (_selectedOption == _targetAnswer) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeInCurrentRound) {
        _firstTryCorrectCount++;
      }
      setState(() {
        _isAnswerCorrect = true;
        _feedbackText = 'Doğru! Cevap $_targetAnswer!';
      });
      DeviceService.instance.speak('Harikasın, doğru cevap!');

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;

      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateRound();
        });
        DeviceService.instance.speak(_roundSpeechText);
      } else {
        await _finishGame();
      }
    } else {
      _mistakeInCurrentRound = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _isAnswerCorrect = false;
        _feedbackText = 'Elmaları tekrar sayıp deneyelim!';
      });
      DeviceService.instance.speak('Bir daha sayalım mı?');
    }
  }

  Future<void> _finishGame() async {
    final ratio = _firstTryCorrectCount / _totalRounds;
    final stars = ratio >= 0.8 ? 3 : (ratio >= 0.5 ? 2 : 1);
    final codes = widget.game.outcomeCodesFor(_grade);

    final updatedProfile = await DatabaseHelper.instance.recordGameResult(
      gameId: widget.game.id,
      correct: _firstTryCorrectCount,
      total: _totalRounds,
      earnedStars: stars,
      outcomeCodes: codes,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          profile: updatedProfile ?? widget.profile,
          gameTitle: widget.game.title,
          correctCount: _firstTryCorrectCount,
          totalCount: _totalRounds,
          earnedStars: stars,
          outcomeCodes: codes,
          onReplay: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => AppleTreeGameScreen(
                  profile: updatedProfile ?? widget.profile,
                  game: widget.game,
                  isSubtraction: widget.isSubtraction,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appliedValue = _changeTokens
        .take(_appliedTokenCount)
        .fold<int>(0, (sum, t) => sum + t.value);

    return Scaffold(
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        _RoundTopButton(
                          icon: Icons.home_rounded,
                          label: 'Ana Sayfa',
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: WoodSign(widget.game.title, fontSize: 20),
                          ),
                        ),
                        _RoundTopButton(
                          icon: Icons.volume_up_rounded,
                          label: 'Sesli Oku',
                          onTap: () =>
                              DeviceService.instance.speak(_roundSpeechText),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _round / _totalRounds,
                              minHeight: 11,
                              backgroundColor: Colors.white.withAlpha(190),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                widget.game.color,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$_round / $_totalRounds',
                          style: AppTheme.font(
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _shakeFlash
                                ? AppColors.green
                                : Colors.white.withAlpha(225),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.vibration_rounded,
                                size: 15,
                                color: _shakeFlash
                                    ? Colors.white
                                    : AppColors.orangeDark,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _shakeFlash ? 'Sallandı!' : 'Sensör',
                                style: AppTheme.font(
                                  size: 11.5,
                                  weight: FontWeight.w700,
                                  color: _shakeFlash
                                      ? Colors.white
                                      : AppColors.textSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(242),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x16384052),
                            offset: Offset(0, 4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            _roundPromptText,
                            textAlign: TextAlign.center,
                            style: AppTheme.font(
                              size: 16.5,
                              weight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          if (_grade == 2) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Altın elma = 10 (Onluk)  •  Kırmızı elma = 1 (Birlik)',
                              style: AppTheme.font(
                                size: 12,
                                color: AppColors.textSoft,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: GestureDetector(
                      onTap: _applyOneStepByTouch,
                      child: AnimatedBuilder(
                        animation: _wobbleController,
                        builder: (context, _) {
                          final shakeWave = math.sin(
                                _wobbleController.value * math.pi * 4,
                              ) *
                              (1 - _wobbleController.value) *
                              0.08;
                          return _AppleTreeStage(
                            tiltAngle: _tiltAngle + shakeWave,
                            isSubtraction: widget.isSubtraction,
                            initialTokens: _initialTokens,
                            changeTokens: _changeTokens,
                            appliedTokenCount: _appliedTokenCount,
                            startNumber: _startNumber,
                            appliedValue: appliedValue,
                            targetChange: _changeNumber,
                            onActionTap: _applyOneStepByTouch,
                          );
                        },
                      ),
                    ),
                  ),

                  if (_isAnswerCorrect != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _isAnswerCorrect!
                              ? AppColors.pastelOf(AppColors.green)
                              : AppColors.pastelOf(AppColors.pink),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _isAnswerCorrect!
                                ? AppColors.greenDark
                                : AppColors.pinkDark,
                            width: 2.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isAnswerCorrect!
                                  ? Icons.check_circle_rounded
                                  : Icons.refresh_rounded,
                              color: _isAnswerCorrect!
                                  ? AppColors.greenDark
                                  : AppColors.pinkDark,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _feedbackText,
                                style: AppTheme.font(
                                  size: 15.5,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: [
                        for (var i = 0; i < _options.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: _NumberOptionCard(
                              number: _options[i],
                              selected: _selectedOption == _options[i],
                              isCorrectSelection: _isAnswerCorrect == true &&
                                  _selectedOption == _options[i],
                              onTap: () {
                                if (_isAnswerCorrect == true) return;
                                DeviceService.instance.vibrateTap();
                                setState(() {
                                  _selectedOption = _options[i];
                                  _isAnswerCorrect = null;
                                });
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Row(
                      children: [
                        FoxMascot(
                          character: _character,
                          size: 62,
                          pose: _isAnswerCorrect == true
                              ? FoxPose.cheer
                              : FoxPose.wave,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BigButton(
                            label: 'Kontrol Et',
                            icon: Icons.check_rounded,
                            color: _selectedOption == null
                                ? AppColors.locked
                                : AppColors.orange,
                            height: 58,
                            fontSize: 21,
                            onTap: _selectedOption == null ? null : _checkAnswer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (_showVisualIntro)
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.text.withAlpha(115),
                    child: Center(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GameArt(kind: widget.game.kind, size: 88),
                                const SizedBox(width: 12),
                                FoxMascot(
                                  character: _character,
                                  size: 88,
                                  pose: FoxPose.point,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pastelOf(AppColors.orange),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.vibration_rounded,
                                    color: AppColors.orangeDark,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Telefonu Sallama Özelliği Aktif!',
                                    style: AppTheme.font(
                                      size: 13.5,
                                      weight: FontWeight.w700,
                                      color: AppColors.orangeDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.isSubtraction
                                  ? 'Telefonu salla (veya ağaca dokun),\nelmaları düşür ve kalanları bul!'
                                  : 'Telefonu salla (veya elmaya dokun),\nağaca elma ekle ve toplamı bul!',
                              textAlign: TextAlign.center,
                              style: AppTheme.font(
                                size: 19,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            BigButton(
                              label: 'Oyuna Başla!',
                              icon: Icons.play_arrow_rounded,
                              color: widget.game.color,
                              height: 62,
                              fontSize: 22,
                              onTap: () {
                                setState(() => _showVisualIntro = false);
                                DeviceService.instance.speak(_roundSpeechText);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppleTreeStage extends StatelessWidget {
  const _AppleTreeStage({
    required this.tiltAngle,
    required this.isSubtraction,
    required this.initialTokens,
    required this.changeTokens,
    required this.appliedTokenCount,
    required this.startNumber,
    required this.appliedValue,
    required this.targetChange,
    required this.onActionTap,
  });

  final double tiltAngle;
  final bool isSubtraction;
  final List<_AppleToken> initialTokens;
  final List<_AppleToken> changeTokens;
  final int appliedTokenCount;
  final int startNumber;
  final int appliedValue;
  final int targetChange;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    final done = appliedTokenCount >= changeTokens.length;
    final opSymbol = isSubtraction ? '−' : '+';

    final treeTokens = isSubtraction
        ? initialTokens.sublist(0, initialTokens.length - appliedTokenCount)
        : [...initialTokens, ...changeTokens.take(appliedTokenCount)];

    final bottomTokens = isSubtraction
        ? changeTokens.take(appliedTokenCount).toList()
        : changeTokens.skip(appliedTokenCount).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final treeSize = math.min(
          constraints.maxWidth * 0.72,
          constraints.maxHeight * 0.74,
        );

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(225),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$startNumber $opSymbol ${done ? targetChange : appliedValue} = ?',
                style: AppTheme.font(
                  size: 19,
                  weight: FontWeight.w700,
                  color: AppColors.woodText,
                ),
              ),
            ),
            const SizedBox(height: 4),

            SizedBox(
              width: treeSize,
              height: treeSize * 0.92,
              child: Transform.rotate(
                angle: tiltAngle,
                alignment: Alignment.bottomCenter,
                child: CustomPaint(
                  painter: _InteractiveTreePainter(tokens: treeTokens),
                ),
              ),
            ),

            GestureDetector(
              onTap: onActionTap,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.pastelOf(AppColors.green)
                      : Colors.white.withAlpha(235),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: done ? AppColors.green : AppColors.orange,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.vibration_rounded,
                      size: 20,
                      color: done ? AppColors.greenDark : AppColors.orangeDark,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        done
                            ? (isSubtraction
                                ? 'Düşen: $targetChange! Şimdi kalanı seç.'
                                : 'Eklendi: +$targetChange! Şimdi toplamı seç.')
                            : (isSubtraction
                                ? 'Telefonu salla / dokun ($appliedValue/$targetChange düştü)'
                                : 'Telefonu salla / dokun (+$appliedValue/$targetChange eklendi)'),
                        style: AppTheme.font(
                          size: 13.5,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (bottomTokens.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        '🍎×${bottomTokens.length}',
                        style: AppTheme.font(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: AppColors.pinkDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InteractiveTreePainter extends CustomPainter {
  _InteractiveTreePainter({required this.tokens});

  final List<_AppleToken> tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final crownCenter = Offset(cx, size.height * 0.42);
    final crownRadius = size.shortestSide * 0.40;

    drawMiniTree(canvas, crownCenter, crownRadius);

    final appleRadius = (crownRadius * 0.21).clamp(11.0, 18.0);
    for (final tok in tokens) {
      final pos = crownCenter +
          Offset(
            tok.slot.dx * crownRadius * 1.15,
            tok.slot.dy * crownRadius * 0.92,
          );
      if (tok.value == 10) {
        _drawTenApple(canvas, pos, appleRadius * 1.12);
      } else {
        drawMiniApple(canvas, pos, appleRadius);
      }
    }
  }

  void _drawTenApple(Canvas c, Offset o, double r) {
    c.drawCircle(o, r, Paint()..color = AppColors.star);
    c.drawCircle(
      o,
      r,
      Paint()
        ..color = AppColors.woodDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    c.drawLine(
      o + Offset(0, -r),
      o + Offset(r * 0.15, -r * 1.35),
      Paint()
        ..color = AppColors.woodDark
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '10',
        style: TextStyle(
          fontSize: r * 0.95,
          fontWeight: FontWeight.w900,
          color: AppColors.woodText,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _InteractiveTreePainter old) =>
      old.tokens.length != tokens.length || old.tokens != tokens;
}

class _NumberOptionCard extends StatelessWidget {
  const _NumberOptionCard({
    required this.number,
    required this.selected,
    required this.isCorrectSelection,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final bool isCorrectSelection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isCorrectSelection
        ? AppColors.green
        : (selected ? AppColors.pastelOf(AppColors.orange) : Colors.white);
    final borderColor = isCorrectSelection
        ? AppColors.greenDark
        : (selected ? AppColors.orange : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 68,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 3.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F384052),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$number',
              style: AppTheme.font(
                size: 30,
                weight: FontWeight.w700,
                color: isCorrectSelection ? Colors.white : AppColors.text,
              ),
            ),
            if (selected)
              Positioned(
                top: 5,
                right: 7,
                child: Icon(
                  isCorrectSelection
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_checked_rounded,
                  size: 18,
                  color:
                      isCorrectSelection ? Colors.white : AppColors.orangeDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundTopButton extends StatelessWidget {
  const _RoundTopButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () {
          DeviceService.instance.vibrateTap();
          onTap();
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.woodLight,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.woodDark, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Color(0x28A86A2C), offset: Offset(0, 3)),
            ],
          ),
          child: Icon(icon, color: AppColors.woodText, size: 25),
        ),
      ),
    );
  }
}