import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/game_widgets.dart';
import 'result_screen.dart';

class _NumberLineRound {
  const _NumberLineRound({
    required this.prompt,
    required this.speech,
    required this.ticks,
    required this.target,
    required this.options,
    this.hiddenTickValue,
    this.referenceMarker,
  });

  final String prompt;
  final String speech;

  /// Sayı doğrusunda soldan sağa gösterilecek 6 nokta
  final List<int> ticks;

  /// Doğru cevap
  final int target;

  /// Alttaki 5 büyük sayı butonu
  final List<int> options;

  /// Örüntü / ritmik sayma sorularında '?' gösterilecek nokta
  final int? hiddenTickValue;

  /// En yakın onluk veya karşılaştırma sorularında başlangıç işaretçisi
  final int? referenceMarker;
}

/// 7. EKRAN: SAYI DOĞRUSU OYUNU (Sayma, Sıralama, Ritmik Sayma, Örüntü ve En Yakın Onluk)
///
/// Tasarım görseli 7. ekran ile birebir uyumlu:
/// - Üstte ahşap tabela "Sayı Doğrusu", soru kartı ("3 sayısını bul.")
/// - Ortada ok uçlu yatay sayı doğrusu, turuncu damla işaretçi ve yıldız
/// - Altta maskot + konuşma balonu ("Doğru sayıyı seç!") ve 5 büyük sayı butonu
/// - Çocuk ister sayı doğrusundaki noktalara ister alttaki sayı butonlarına dokunabilir.
class NumberLineGameScreen extends StatefulWidget {
  const NumberLineGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<NumberLineGameScreen> createState() => _NumberLineGameScreenState();
}

class _NumberLineGameScreenState extends State<NumberLineGameScreen> {
  static const int _totalRounds = 5;
  final math.Random _rng = math.Random();

  int _roundIndex = 1;
  int _firstTryCorrect = 0;
  bool _mistakeThisRound = false;

  late _NumberLineRound _current;
  int? _activePinValue;
  final Set<int> _wrongPicks = {};
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';

  @override
  void initState() {
    super.initState();
    _current = _buildRound();
    _activePinValue = _current.referenceMarker;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(_current.speech);
    });
  }

  @override
  void dispose() {
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  _NumberLineRound _buildRound() {
    final code = widget.focusOutcomeCode;
    if (_grade == 1) {
      return _buildGrade1Round(code);
    }
    return _buildGrade2Round(code);
  }

  /// 1. Sınıf MEB: MAT.1.1.1 (0-20 sayılar), MAT.1.1.3 (sıra sayısı),
  /// MAT.1.1.4 (az/çok), MAT.1.1.5 (ritmik sayma), MAT.1.1.6 (örüntü), MAT.1.1.8 (uzunluk).
  _NumberLineRound _buildGrade1Round(String? code) {
    final int mode;
    if (code == 'MAT.1.1.3') {
      mode = 1;
    } else if (code == 'MAT.1.1.4') {
      mode = 2;
    } else if (code == 'MAT.1.1.5' || code == 'MAT.1.1.6') {
      mode = 3;
    } else if (code == 'MAT.1.1.8') {
      mode = 4;
    } else {
      mode = (_roundIndex - 1) % 4;
    }

    switch (mode) {
      case 0: // Sayı doğrusunda sayıyı bul (MAT.1.1.1 & MAT.1.1.7)
        final start = _rng.nextInt(15); // 0..14 -> en çok 19
        final ticks = List<int>.generate(6, (i) => start + i);
        final target = ticks[1 + _rng.nextInt(4)];
        return _NumberLineRound(
          prompt: '$target sayısını bul.',
          speech: 'Sayı doğrusunda $target sayısını bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
        );

      case 1: // Sıra sayısı (MAT.1.1.3)
        final start = 1 + _rng.nextInt(6);
        final ticks = List<int>.generate(6, (i) => start + i);
        final ord = 2 + _rng.nextInt(4); // 2., 3., 4. veya 5.
        final target = ticks[ord - 1];
        return _NumberLineRound(
          prompt: 'Soldan $ord. sayıyı bul.',
          speech: 'Sayı doğrusunda soldan $ord\'üncü sayıyı bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
        );

      case 2: // Daha çok / daha az karşılaştırma (MAT.1.1.4)
        final start = _rng.nextInt(13);
        final ticks = List<int>.generate(6, (i) => start + i);
        final baseIdx = 1 + _rng.nextInt(4);
        final base = ticks[baseIdx];
        final more = _rng.nextBool();
        final target = more ? base + 1 : base - 1;
        final word = more ? '1 fazla (daha çok)' : '1 az (daha az)';
        return _NumberLineRound(
          prompt: '$base sayısından $word olan sayıyı bul.',
          speech: '$base sayısından $word olan sayıyı bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          referenceMarker: base,
        );

      case 4: // Standart olmayan uzunluk birimi (MAT.1.1.8)
        final ticks = [0, 1, 2, 3, 4, 5];
        final target = 2 + _rng.nextInt(4);
        return _NumberLineRound(
          prompt: 'Kalemin boyu $target karış. $target sayısını göster!',
          speech:
              'Kalemin boyu $target karış. Sayı doğrusunda $target sayısını bul.',
          ticks: ticks,
          target: target,
          options: const [1, 2, 3, 4, 5],
        );

      default: // Ritmik sayma ve örüntü (MAT.1.1.5 & MAT.1.1.6)
        final step = [2, 5, 10][_rng.nextInt(3)];
        final forward = step != 2 ? true : _rng.nextBool();
        final List<int> ticks;
        if (forward) {
          final first = step == 2 ? 2 * (1 + _rng.nextInt(4)) : step;
          ticks = List<int>.generate(6, (i) => first + i * step);
        } else {
          // 20'den geriye ikişer
          ticks = List<int>.generate(6, (i) => 20 - i * 2);
        }
        final missingIdx = 3 + _rng.nextInt(2);
        final target = ticks[missingIdx];
        return _NumberLineRound(
          prompt: 'Örüntüde ? yerine gelen sayıyı bul.',
          speech: 'Ritmik saymada soru işareti yerine hangi sayı gelmeli?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          hiddenTickValue: target,
        );
    }
  }

  /// 2. Sınıf MEB: MAT.2.1.1 (100'e kadar), MAT.2.1.3 (sıralama ve en yakın onluk),
  /// MAT.2.1.4 (2,3,4,5,10 ritmik), MAT.2.1.5 (örüntü), MAT.2.1.10 (standart uzunluk cm/m).
  _NumberLineRound _buildGrade2Round(String? code) {
    final int mode;
    if (code == 'MAT.2.1.3') {
      mode = 1;
    } else if (code == 'MAT.2.1.4' || code == 'MAT.2.1.5') {
      mode = 2;
    } else if (code == 'MAT.2.1.10') {
      mode = 3;
    } else {
      mode = (_roundIndex - 1) % 3;
    }

    switch (mode) {
      case 0: // 100'e kadar sayı doğrusunda yer bulma (MAT.2.1.1 & MAT.2.1.6)
        final start = 10 + _rng.nextInt(84); // 10..93
        final ticks = List<int>.generate(6, (i) => start + i);
        final target = ticks[1 + _rng.nextInt(4)];
        return _NumberLineRound(
          prompt: '$target sayısını sayı doğrusunda bul.',
          speech: 'Sayı doğrusunda $target sayısını bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
        );

      case 1: // En yakın onluğa yuvarlama (MAT.2.1.3)
        final ten = (1 + _rng.nextInt(8)) * 10; // 10..80
        final ones = [2, 3, 4, 6, 7, 8][_rng.nextInt(6)];
        final numVal = ten + ones;
        final target = ones < 5 ? ten : ten + 10;
        final ticks = [ten, ten + 2, ten + 4, ten + 6, ten + 8, ten + 10];
        final opts = <int>{
          ten,
          ten + 10,
          math.max(0, ten - 10),
          math.min(100, ten + 20),
          ten + 5,
        }.toList()
          ..sort();
        while (opts.length < 5) {
          opts.add(opts.last + 5);
        }
        return _NumberLineRound(
          prompt: '$numVal sayısına EN YAKIN ONLUĞU bul.',
          speech:
              '$numVal sayısı hangi onluğa daha yakındır? $ten mu, ${ten + 10} mu?',
          ticks: ticks,
          target: target,
          options: opts.take(5).toList(),
        );

      case 3: // Cetvel / santimetre ölçümü (MAT.2.1.10)
        final start = 5 * (1 + _rng.nextInt(5));
        final ticks = List<int>.generate(6, (i) => start + i * 5);
        final target = ticks[2 + _rng.nextInt(3)];
        return _NumberLineRound(
          prompt: 'Cetvelde $target cm noktasını göster.',
          speech: 'Cetvel üzerinde $target santimetre noktasını bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
        );

      default: // 2, 3, 4, 5, 10'ar ritmik sayma ve örüntü (MAT.2.1.4 & MAT.2.1.5)
        final step = [2, 3, 4, 5, 10][_rng.nextInt(5)];
        // MEB sınırı: 2'şer (20), 3'er (30), 4'er (40), 5 ve 10'ar (100)
        final maxLimit = step <= 4 ? step * 10 : 100;
        final maxStartStep = (maxLimit ~/ step) - 6;
        final startMult = 1 + _rng.nextInt(math.max(1, maxStartStep));
        final ticks = List<int>.generate(6, (i) => (startMult + i) * step);
        final missingIdx = 2 + _rng.nextInt(3);
        final target = ticks[missingIdx];
        return _NumberLineRound(
          prompt: "$step'er ritmik saymada ? yerine ne gelir?",
          speech: 'Ritmik saymada soru işareti olan yere hangi sayı gelir?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          hiddenTickValue: target,
        );
    }
  }

  List<int> _fiveOptionsFromTicks(List<int> ticks, int target) {
    // 6 noktanın içinden hedefi kesin içeren 5 sıralı seçenek üretir
    final copy = List<int>.from(ticks);
    for (final v in copy) {
      if (v != target) {
        copy.remove(v);
        break;
      }
    }
    return copy..sort();
  }

  Future<void> _selectValue(int value) async {
    if (_isCorrect == true) return;

    setState(() => _activePinValue = value);

    if (value == _current.target) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeThisRound) _firstTryCorrect++;
      setState(() {
        _isCorrect = true;
        _feedback = 'Doğru! Cevap ${_current.target}';
      });
      DeviceService.instance.speak('Harika! Doğru sayıyı buldun.');

      await Future<void>.delayed(const Duration(milliseconds: 1250));
      if (!mounted) return;

      if (_roundIndex < _totalRounds) {
        setState(() {
          _roundIndex++;
          _mistakeThisRound = false;
          _wrongPicks.clear();
          _isCorrect = null;
          _feedback = '';
          _current = _buildRound();
          _activePinValue = _current.referenceMarker;
        });
        DeviceService.instance.speak(_current.speech);
      } else {
        await _finishGame();
      }
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      final dir =
          value < _current.target ? 'sağa (daha büyüğe)' : 'sola (daha küçüğe)';
      setState(() {
        _wrongPicks.add(value);
        _isCorrect = false;
        _feedback = 'Sayı doğrusunda biraz $dir bakalım!';
      });
      DeviceService.instance.speak('Biraz $dir bakalım.');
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
                builder: (_) => NumberLineGameScreen(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Column(
            children: [
              GameTopBar(
                title: widget.game.title,
                onSpeak: () => DeviceService.instance.speak(_current.speech),
              ),
              // İlerleme çubuğu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _roundIndex / _totalRounds,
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
                      '$_roundIndex / $_totalRounds',
                      style: AppTheme.font(size: 14, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              PromptCard(text: _current.prompt),

              // Ortada Etkileşimli Sayı Doğrusu Sahnesi
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _InteractiveNumberLine(
                      ticks: _current.ticks,
                      activeValue: _activePinValue,
                      hiddenValue:
                          _isCorrect == true ? null : _current.hiddenTickValue,
                      isCorrect: _isCorrect == true,
                      wrongPicks: _wrongPicks,
                      onTickTap: _selectValue,
                    ),
                  ),
                ),
              ),

              if (_isCorrect != null)
                FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

              // Maskot ve konuşma balonu (Tasarım görseli 7. ekran)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FoxMascot(
                      character: _character,
                      size: 86,
                      pose: _isCorrect == true ? FoxPose.cheer : FoxPose.point,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(242),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Text(
                          _isCorrect == true
                              ? 'Harika buldun!'
                              : 'Doğru sayıyı seç!',
                          style: AppTheme.font(
                            size: 16,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Altta 5 Büyük Sayı Seçenek Butonu ([1] [2] [3] [4] [5])
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                child: Row(
                  children: [
                    for (var i = 0; i < _current.options.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _BottomNumberButton(
                          value: _current.options[i],
                          isCorrect: _isCorrect == true &&
                              _current.options[i] == _current.target,
                          isWrong: _wrongPicks.contains(_current.options[i]),
                          onTap: () => _selectValue(_current.options[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InteractiveNumberLine extends StatelessWidget {
  const _InteractiveNumberLine({
    required this.ticks,
    required this.activeValue,
    required this.hiddenValue,
    required this.isCorrect,
    required this.wrongPicks,
    required this.onTickTap,
  });

  final List<int> ticks;
  final int? activeValue;
  final int? hiddenValue;
  final bool isCorrect;
  final Set<int> wrongPicks;
  final ValueChanged<int> onTickTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(215),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Üst damla işaretçi satırı
          Row(
            children: [
              for (final val in ticks)
                Expanded(
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: activeValue == val ? 1 : 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: isCorrect
                                  ? AppColors.green
                                  : AppColors.orange,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2.5),
                            ),
                            child: Icon(
                              isCorrect
                                  ? Icons.check_rounded
                                  : Icons.place_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          CustomPaint(
                            size: const Size(12, 7),
                            painter: _PinTrianglePainter(
                              color: isCorrect
                                  ? AppColors.green
                                  : AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),

          // Yatay ok uçlu sayı doğrusu çizgisi ve dikey çentikler
          SizedBox(
            height: 28,
            width: double.infinity,
            child: CustomPaint(
              painter: _AxisLinePainter(tickCount: ticks.length),
            ),
          ),
          const SizedBox(height: 6),

          // Yuvarlak sayı etiketleri + altında yıldız
          Row(
            children: [
              for (final val in ticks)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onTickTap(val),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeValue == val
                                ? (isCorrect
                                    ? AppColors.green
                                    : AppColors.orange)
                                : (wrongPicks.contains(val)
                                    ? AppColors.pastelOf(AppColors.pink)
                                    : AppColors.cream),
                            border: Border.all(
                              color: activeValue == val
                                  ? Colors.white
                                  : (wrongPicks.contains(val)
                                      ? AppColors.pinkDark
                                      : AppColors.locked),
                              width: 2.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18384052),
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            hiddenValue == val ? '?' : '$val',
                            style: AppTheme.font(
                              size: val >= 100 ? 15 : 18,
                              weight: FontWeight.w700,
                              color: activeValue == val
                                  ? Colors.white
                                  : AppColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 20,
                          child: activeValue == val
                              ? const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.star,
                                  size: 20,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PinTrianglePainter extends CustomPainter {
  const _PinTrianglePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinTrianglePainter old) => old.color != color;
}

class _AxisLinePainter extends CustomPainter {
  const _AxisLinePainter({required this.tickCount});

  final int tickCount;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final p = Paint()
      ..color = AppColors.text
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Ana yatay çizgi
    canvas.drawLine(Offset(6, y), Offset(size.width - 6, y), p);
    // Sol ok
    canvas.drawLine(Offset(14, y - 7), Offset(5, y), p);
    canvas.drawLine(Offset(14, y + 7), Offset(5, y), p);
    // Sağ ok
    canvas.drawLine(
        Offset(size.width - 14, y - 7), Offset(size.width - 5, y), p);
    canvas.drawLine(
        Offset(size.width - 14, y + 7), Offset(size.width - 5, y), p);

    // Çentikler (her Expanded sütunun tam ortasına hizalı)
    final colWidth = size.width / tickCount;
    for (var i = 0; i < tickCount; i++) {
      final cx = colWidth * (i + 0.5);
      canvas.drawLine(Offset(cx, y - 9), Offset(cx, y + 9), p);
    }
  }

  @override
  bool shouldRepaint(covariant _AxisLinePainter old) =>
      old.tickCount != tickCount;
}

class _BottomNumberButton extends StatelessWidget {
  const _BottomNumberButton({
    required this.value,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final int value;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isCorrect
        ? AppColors.green
        : (isWrong ? AppColors.pastelOf(AppColors.pink) : AppColors.cream);
    final border = isCorrect
        ? AppColors.greenDark
        : (isWrong ? AppColors.pinkDark : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 62,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x1E384052), offset: Offset(0, 4)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$value',
              style: AppTheme.font(
                size: value >= 100 ? 20 : 24,
                weight: FontWeight.w700,
                color: isCorrect ? Colors.white : AppColors.text,
              ),
            ),
            if (isCorrect || isWrong)
              Positioned(
                top: 3,
                right: 4,
                child: Icon(
                  isCorrect ? Icons.check_circle_rounded : Icons.close_rounded,
                  size: 15,
                  color: isCorrect ? Colors.white : AppColors.pinkDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}