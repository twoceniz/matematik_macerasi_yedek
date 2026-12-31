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

enum _SceneKind {
  mascotSteps, // Maskot başlangıç sayısından ileri/geri adım atar
  pencilSpanMeasure, // Ece'nin kalemi + karış yayları sayı doğrusunda ölçülür
  rulerObjectMeasure, // Cetvel (cm) üzerinde boya kalemi ölçümü
  clockTimeScale, // Analog saat + dakika/saat sayı doğrusu (2. sınıf MAT.2.1.9)
  pitcherCupScale, // Sürahi-bardak sıvı ölçeği (2. sınıf MAT.2.3.5)
  patternHops, // Ritmik zıplama yayları ve '?'
  nearestTenFlag, // En yakın onluk bayrağı (2. sınıf MAT.2.1.3)
}

class _NumberLineRound {
  const _NumberLineRound({
    required this.scene,
    required this.prompt,
    required this.speech,
    required this.ticks,
    required this.target,
    required this.options,
    this.unitSuffix = '',
    this.startIndex,
    this.endIndex,
    this.stepCount,
    this.hiddenTickValue,
    this.flagNumber,
    this.clockHour,
    this.clockMinute,
    this.pitcherCount,
  });

  final _SceneKind scene;
  final String prompt;
  final String speech;
  final List<int> ticks;
  final int target;
  final List<int> options;
  final String unitSuffix;

  /// Maskot yürüyüşü veya nesne ölçümünde başlangıç çentiği indeksi (0..5)
  final int? startIndex;

  /// Nesnenin (kalem / boya kalemi) bittiği çentik indeksi (0..5)
  final int? endIndex;

  /// Maskotun kaç adım attığı (+ileri, -geri)
  final int? stepCount;

  /// Örüntü sorularında '?' ile gizlenen sayı
  final int? hiddenTickValue;

  /// En yakın onluk sorularında bayrağın durduğu ara sayı (örn. 37)
  final int? flagNumber;

  /// Saat sorularında analog saat akrep/yelkovan değeri
  final int? clockHour;
  final int? clockMinute;

  /// Sıvı ölçmede gösterilecek sürahi sayısı
  final int? pitcherCount;
}

/// 7. EKRAN: ZENGİNLEŞTİRİLMİŞ SAYI DOĞRUSU OYUNU
///
/// Sayı doğrusunu soyut bir çizgi olmaktan çıkarıp hikâyeli bir sahneye dönüştürür:
/// 1) Maskot Adımları: Seçilen maskot başlangıç sayısında durur, ileri/geri adım atar.
/// 2) Karışla Kalem Ölçme: Ece'nin kalemi ve karış yayları sayı doğrusunun üstünde çizilir.
/// 3) Cetvelle (cm) Ölçme: Boya kalemi cetvel ölçeğinde ölçülür.
/// 4) Saat & Sürahi Ölçeği: Zaman ve sıvı ölçme sayı doğrusunda modellenir.
/// 5) Kaydırma + Dokunma: Çocuk parmağını sayı doğrusunda kaydırarak veya dokunarak hedefe gider.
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

  String get _characterName {
    switch (_character) {
      case 'rabbit':
        return 'Tavşan';
      case 'panda':
        return 'Panda';
      case 'bear':
        return 'Ayıcık';
      default:
        return 'Tilki';
    }
  }

  @override
  void initState() {
    super.initState();
    _current = _buildRound();
    _activePinValue = _initialPinFor(_current);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(_current.speech);
    });
  }

  @override
  void dispose() {
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  int? _initialPinFor(_NumberLineRound r) {
    if (r.scene == _SceneKind.mascotSteps && r.startIndex != null) {
      return r.ticks[r.startIndex!];
    }
    return null;
  }

  _NumberLineRound _buildRound() {
    final code = widget.focusOutcomeCode;
    return _grade == 1 ? _buildGrade1Round(code) : _buildGrade2Round(code);
  }

  // ---------------------------------------------------------------------------
  // 1. SINIF HİKÂYELİ SAYI DOĞRUSU SENARYOLARI
  // ---------------------------------------------------------------------------
  _NumberLineRound _buildGrade1Round(String? code) {
    final int mode;
    if (code == 'MAT.1.1.8') {
      mode = _roundIndex.isOdd ? 0 : 1; // Karışla kalem ve adım ölçme!
    } else if (code == 'MAT.1.3.1') {
      mode = 2; // Maskot yön ve adım yönergeleri
    } else if (code == 'MAT.1.1.5' || code == 'MAT.1.1.6') {
      mode = 3; // Ritmik zıplama ve örüntü
    } else if (code == 'MAT.1.1.3' || code == 'MAT.1.1.4') {
      mode = 4; // Sıra sayısı ve karşılaştırma yürüyüşü
    } else {
      // Karma turlarda ağırlıklı olarak Karış Ölçme + Maskot Adımları + Örüntü döner
      mode = (_roundIndex - 1) % 5;
    }

    switch (mode) {
      case 0: // Ece'nin kalemini karışla sayı doğrusunda ölçme (MAT.1.1.8)
        const ticks = [0, 1, 2, 3, 4, 5];
        final spans = 2 + _rng.nextInt(4); // 2..5 karış
        const kidNames = ['Ece', 'Ali', 'Zeynep', 'Kerem'];
        final kid = kidNames[_rng.nextInt(kidNames.length)];
        final giveNumberInStory = _roundIndex.isOdd;
        final prompt = giveNumberInStory
            ? '$kid kalemini karışlarıyla ölçüyor; uzunluğu $spans karış geliyor.\nSayı doğrusunda $kid\'nin bulduğu sayıya git!'
            : '$kid kalemini 0\'dan başlayarak karışlarıyla ölçtü.\nKalemin ucunun geldiği karış sayısına git!';
        return _NumberLineRound(
          scene: _SceneKind.pencilSpanMeasure,
          prompt: prompt,
          speech: prompt.replaceAll('\n', ' '),
          ticks: ticks,
          target: spans,
          options: const [1, 2, 3, 4, 5],
          unitSuffix: 'karış',
          startIndex: 0,
          endIndex: spans,
        );

      case 1: // Parçalı karış / adım ölçümü (2 karış + 3 karış -> sayı doğrusunda git)
        const ticks = [0, 1, 2, 3, 4, 5];
        final first = 1 + _rng.nextInt(2); // 1..2
        final second = 1 + _rng.nextInt(3); // 1..3 (toplam 2..5)
        final total = first + second;
        return _NumberLineRound(
          scene: _SceneKind.pencilSpanMeasure,
          prompt:
              'Defterin boyu önce $first karış, devamında $second karış daha ölçüldü.\nSayı doğrusunda toplam kaç karış olduğuna git!',
          speech:
              'Defter önce $first karış, sonra $second karış daha ölçüldü. Sayı doğrusunda toplam karış sayısına git.',
          ticks: ticks,
          target: total,
          options: const [1, 2, 3, 4, 5],
          unitSuffix: 'karış',
          startIndex: 0,
          endIndex: total,
        );

      case 2: // Maskot ileri veya geri adım atıyor (MAT.1.3.1 & MAT.1.1.1)
        final base = _rng.nextInt(14); // 0..13 -> en çok 18
        final ticks = List<int>.generate(6, (i) => base + i);
        final goForward = _rng.nextBool();
        final int startIdx;
        final int steps;
        if (goForward) {
          startIdx = _rng.nextInt(3); // 0..2
          steps = 2 + _rng.nextInt(3); // +2..+4
        } else {
          startIdx = 3 + _rng.nextInt(3); // 3..5
          steps = -(2 + _rng.nextInt(3)); // -2..-4
        }
        final endIdx = (startIdx + steps).clamp(0, 5);
        final actualSteps = endIdx - startIdx;
        final startVal = ticks[startIdx];
        final target = ticks[endIdx];
        final dirWord = actualSteps > 0 ? 'sağa (ileri)' : 'sola (geriye)';
        return _NumberLineRound(
          scene: _SceneKind.mascotSteps,
          prompt:
              '$_characterName $startVal sayısında duruyor. ${actualSteps.abs()} adım $dirWord ilerledi!\nSayı doğrusunda nereye geldi?',
          speech:
              '$_characterName $startVal sayısında duruyor. ${actualSteps.abs()} adım $dirWord yürüdü. Hangi sayıya geldi?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          startIndex: startIdx,
          stepCount: actualSteps,
        );

      case 4: // Sıra sayısı & az/çok karşılaştırma adımı (MAT.1.1.3 & MAT.1.1.4)
        final base = 2 + _rng.nextInt(12);
        final ticks = List<int>.generate(6, (i) => base + i);
        final startIdx = 1 + _rng.nextInt(3);
        final more = _rng.nextBool();
        final delta = more ? 2 : -1;
        final target = ticks[startIdx + delta];
        final phrase = more ? '2 fazla (sağda)' : '1 az (solda)';
        return _NumberLineRound(
          scene: _SceneKind.mascotSteps,
          prompt:
              '$_characterName ${ticks[startIdx]} sayısında. Bundan $phrase olan sayıya git!',
          speech:
              '${ticks[startIdx]} sayısından $phrase olan sayıyı sayı doğrusunda bul.',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          startIndex: startIdx,
          stepCount: delta,
        );

      default: // Ritmik sayma zıplama yayları (MAT.1.1.5 & MAT.1.1.6)
        final step = [2, 5, 10][_rng.nextInt(3)];
        final forward = step != 2 ? true : _rng.nextBool();
        final ticks = forward
            ? List<int>.generate(
                6,
                (i) =>
                    (step == 2 ? 2 * (1 + _rng.nextInt(4)) : step) + i * step,
              )
            : List<int>.generate(6, (i) => 20 - i * 2);
        final missingIdx = 3 + _rng.nextInt(2);
        final target = ticks[missingIdx];
        return _NumberLineRound(
          scene: _SceneKind.patternHops,
          prompt:
              '$_characterName eşit adımlarla zıplıyor! ? işaretli taşa hangi sayı gelir?',
          speech:
              '$_characterName ritmik zıplıyor. Soru işareti olan taşa hangi sayı gelmeli?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          hiddenTickValue: target,
        );
    }
  }

  // ---------------------------------------------------------------------------
  // 2. SINIF HİKÂYELİ SAYI DOĞRUSU SENARYOLARI
  // ---------------------------------------------------------------------------
  _NumberLineRound _buildGrade2Round(String? code) {
    final int mode;
    if (code == 'MAT.2.1.10' || code == 'MAT.2.1.11') {
      mode = 0; // Cetvelle cm ölçümü
    } else if (code == 'MAT.2.3.6') {
      mode = 1; // Yön ve mesafe adımları
    } else if (code == 'MAT.2.1.9') {
      mode = 2; // Saat ve dakika zaman doğrusu
    } else if (code == 'MAT.2.3.5') {
      mode = 3; // Sürahi - bardak sıvı ölçeği
    } else if (code == 'MAT.2.1.3') {
      mode = 4; // En yakın onluk bayrağı
    } else if (code == 'MAT.2.1.4' || code == 'MAT.2.1.5') {
      mode = 5; // 2,3,4,5,10 ritmik zıplama
    } else {
      mode = (_roundIndex - 1) % 5;
    }

    switch (mode) {
      case 0: // Cetvelle boya kalemi ölçümü (MAT.2.1.10 & MAT.2.1.11)
        const step = 5;
        final ticks = List<int>.generate(6, (i) => i * step); // 0..25 cm
        final endIdx = 2 + _rng.nextInt(4); // 10, 15, 20 veya 25 cm
        final target = ticks[endIdx];
        return _NumberLineRound(
          scene: _SceneKind.rulerObjectMeasure,
          prompt:
              'Mert boya kalemini cetvelin 0 çizgisinden başlatıp ölçüyor.\nKalemin ucunun gösterdiği santimetreye (cm) git!',
          speech:
              'Mert boya kalemini cetvelle ölçüyor. Kalemin ucu kaç santimetreyi gösteriyor? Sayı doğrusunda o sayıya git.',
          ticks: ticks,
          target: target,
          options: const [5, 10, 15, 20, 25],
          unitSuffix: 'cm',
          startIndex: 0,
          endIndex: endIdx,
        );

      case 1: // 100 içinde maskot yön ve mesafe yürüyüşü (MAT.2.3.6 & MAT.2.1.1)
        final step = [1, 5, 10][_rng.nextInt(3)];
        final startBase = step == 10
            ? (1 + _rng.nextInt(4)) * 10
            : (step == 5 ? (2 + _rng.nextInt(10)) * 5 : 20 + _rng.nextInt(65));
        final ticks = List<int>.generate(6, (i) => startBase + i * step);
        final forward = _rng.nextBool();
        final startIdx = forward ? _rng.nextInt(2) : 3 + _rng.nextInt(3);
        final hops = forward ? (2 + _rng.nextInt(3)) : -(2 + _rng.nextInt(3));
        final endIdx = (startIdx + hops).clamp(0, 5);
        final actualHops = endIdx - startIdx;
        final target = ticks[endIdx];
        final unitText = step == 1
            ? '${actualHops.abs()} birim'
            : '${actualHops.abs()} adım (${(actualHops.abs() * step)} birim)';
        final dir = actualHops > 0 ? 'sağa (ileri)' : 'sola (geri)';
        return _NumberLineRound(
          scene: _SceneKind.mascotSteps,
          prompt:
              '$_characterName ${ticks[startIdx]} noktasından $unitText $dir ilerledi.\nSayı doğrusunda ulaştığı noktaya git!',
          speech:
              '$_characterName ${ticks[startIdx]} noktasından $unitText $dir ilerledi. Hangi sayıya ulaştı?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          startIndex: startIdx,
          stepCount: actualHops,
        );

      case 2: // Saat ve dakika zaman doğrusu (MAT.2.1.9)
        const ticks = [0, 15, 30, 45, 60, 75];
        final pick = [
          1,
          2,
          4
        ][_rng.nextInt(3)]; // 15 (çeyrek), 30 (buçuk), 60 (1 tam saat)
        final target = ticks[pick];
        final hour = 2 + _rng.nextInt(8);
        final minute = target == 60 ? 0 : target;
        final label = target == 15
            ? 'çeyrek geçiyor (15 dk)'
            : (target == 30
                ? 'buçuk / yarım saat (30 dk)'
                : '1 tam saat (60 dk)');
        return _NumberLineRound(
          scene: _SceneKind.clockTimeScale,
          prompt:
              'Saate bak: $label!\nDakika sayı doğrusunda karşılık gelen sayıya git.',
          speech:
              'Saatte $label gösteriliyor. Dakika sayı doğrusunda doğru dakikaya git.',
          ticks: ticks,
          target: target,
          options: const [0, 15, 30, 45, 60],
          unitSuffix: 'dk',
          clockHour: hour,
          clockMinute: minute,
        );

      case 3: // Sürahi & bardak sıvı ölçeği (MAT.2.3.5)
        const ticks = [0, 2, 4, 6, 8, 10];
        final pitchers = 1 + _rng.nextInt(2); // 1 veya 2 sürahi
        final cupsPerPitcher = pitchers == 1 ? 4 : [3, 4, 5][_rng.nextInt(3)];
        final target = pitchers * cupsPerPitcher;
        return _NumberLineRound(
          scene: _SceneKind.pitcherCupScale,
          prompt:
              '1 sürahi $cupsPerPitcher bardak su alıyor. Masada $pitchers dolu sürahi var!\nÖlçekli sayı doğrusunda toplam bardak sayısına git.',
          speech:
              'Bir sürahi $cupsPerPitcher bardak su alıyor. $pitchers sürahi kaç bardak eder? Sayı doğrusunda bul.',
          ticks: ticks,
          target: target,
          options: const [2, 4, 6, 8, 10],
          unitSuffix: 'bardak',
          pitcherCount: pitchers,
        );

      case 4: // En yakın onluk bayrağı (MAT.2.1.3)
        final ten = (1 + _rng.nextInt(8)) * 10;
        final ones = [2, 3, 4, 6, 7, 8][_rng.nextInt(6)];
        final flagNum = ten + ones;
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
          scene: _SceneKind.nearestTenFlag,
          prompt:
              'Bayrak $flagNum sayısında duruyor!\nSayı doğrusunda $flagNum sayısına EN YAKIN ONLUĞA git.',
          speech:
              'Bayrak $flagNum sayısında. $ten mu daha yakın, ${ten + 10} mu? Yakın olan onluğa git.',
          ticks: ticks,
          target: target,
          options: opts.take(5).toList(),
          flagNumber: flagNum,
        );

      default: // 2, 3, 4, 5, 10'ar ritmik zıplama (MAT.2.1.4 & MAT.2.1.5)
        final step = [2, 3, 4, 5, 10][_rng.nextInt(5)];
        final maxLimit = step <= 4 ? step * 10 : 100;
        final maxStartStep = (maxLimit ~/ step) - 6;
        final startMult = 1 + _rng.nextInt(math.max(1, maxStartStep));
        final ticks = List<int>.generate(6, (i) => (startMult + i) * step);
        final missingIdx = 2 + _rng.nextInt(3);
        final target = ticks[missingIdx];
        return _NumberLineRound(
          scene: _SceneKind.patternHops,
          prompt:
              "$_characterName $step'er $step'er zıplıyor! ? olan taşa hangi sayı gelir?",
          speech:
              '$_characterName ritmik zıplıyor. Soru işareti olan yere hangi sayı gelir?',
          ticks: ticks,
          target: target,
          options: _fiveOptionsFromTicks(ticks, target),
          hiddenTickValue: target,
        );
    }
  }

  List<int> _fiveOptionsFromTicks(List<int> ticks, int target) {
    final copy = List<int>.from(ticks);
    for (final v in copy) {
      if (v != target) {
        copy.remove(v);
        break;
      }
    }
    return copy..sort();
  }

  void _previewDragTick(int value) {
    if (_isCorrect == true || _activePinValue == value) return;
    DeviceService.instance.vibrateTap();
    setState(() => _activePinValue = value);
  }

  Future<void> _selectValue(int value) async {
    if (_isCorrect == true) return;

    setState(() => _activePinValue = value);

    if (value == _current.target) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeThisRound) _firstTryCorrect++;
      final suffix =
          _current.unitSuffix.isEmpty ? '' : ' ${_current.unitSuffix}';
      setState(() {
        _isCorrect = true;
        _feedback = 'Doğru! Cevap ${_current.target}$suffix';
      });
      DeviceService.instance.speak('Harika! Doğru noktaya gittin.');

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
          _activePinValue = _initialPinFor(_current);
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
        _feedback = 'Sayı doğrusunda biraz $dir gidelim!';
      });
      DeviceService.instance.speak('Biraz $dir gidelim.');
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
              const SizedBox(height: 6),
              PromptCard(text: _current.prompt),

              // Ortada Görsel Hikâyeli + Kaydırılabilir Sayı Doğrusu Sahnesi
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _RichNumberLineStage(
                      round: _current,
                      character: _character,
                      activeValue: _activePinValue,
                      isCorrect: _isCorrect == true,
                      wrongPicks: _wrongPicks,
                      onDragPreview: _previewDragTick,
                      onSelect: _selectValue,
                    ),
                  ),
                ),
              ),

              if (_isCorrect != null)
                FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FoxMascot(
                      character: _character,
                      size: 74,
                      pose: _isCorrect == true ? FoxPose.cheer : FoxPose.point,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(242),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                        child: Text(
                          _isCorrect == true
                              ? 'Harika ölçüm!'
                              : 'Sayı doğrusunda noktaya dokun veya kaydır!',
                          style: AppTheme.font(
                            size: 14.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Altta 5 Büyük Sayı Seçenek Butonu
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                child: Row(
                  children: [
                    for (var i = 0; i < _current.options.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _BottomNumberButton(
                          value: _current.options[i],
                          unitSuffix: _current.unitSuffix,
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

class _RichNumberLineStage extends StatelessWidget {
  const _RichNumberLineStage({
    required this.round,
    required this.character,
    required this.activeValue,
    required this.isCorrect,
    required this.wrongPicks,
    required this.onDragPreview,
    required this.onSelect,
  });

  final _NumberLineRound round;
  final String character;
  final int? activeValue;
  final bool isCorrect;
  final Set<int> wrongPicks;
  final ValueChanged<int> onDragPreview;
  final ValueChanged<int> onSelect;

  int _indexForDx(double dx, double width) {
    final colW = width / round.ticks.length;
    return (dx ~/ colW).clamp(0, round.ticks.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final ticks = round.ticks;
    final hiddenValue = isCorrect ? null : round.hiddenTickValue;
    final isRuler = round.scene == _SceneKind.rulerObjectMeasure;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      decoration: BoxDecoration(
        color: isRuler ? const Color(0xFFFFF5DC) : Colors.white.withAlpha(225),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isRuler ? AppColors.wood : Colors.white,
          width: 3,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stageW = constraints.maxWidth;
          final colW = stageW / ticks.length;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) =>
                onDragPreview(ticks[_indexForDx(d.localPosition.dx, stageW)]),
            onHorizontalDragUpdate: (d) =>
                onDragPreview(ticks[_indexForDx(d.localPosition.dx, stageW)]),
            onHorizontalDragEnd: (_) {
              if (activeValue != null) onSelect(activeValue!);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1) ÜST GÖRSEL SAHNE (Maskot adımları / Kalem & Karış / Cetvel / Saat / Sürahi)
                SizedBox(
                  height: 92,
                  width: stageW,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _AboveAxisScenePainter(round: round),
                        ),
                      ),
                      if (round.scene == _SceneKind.mascotSteps &&
                          round.startIndex != null)
                        Positioned(
                          left: colW * (round.startIndex! + 0.5) - 30,
                          bottom: 2,
                          child: FoxMascot(
                            character: character,
                            size: 60,
                            pose: FoxPose.wave,
                          ),
                        ),
                    ],
                  ),
                ),

                // 2) Turuncu / Yeşil Konum İşaretçisi Satırı
                Row(
                  children: [
                    for (final val in ticks)
                      Expanded(
                        child: Center(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 150),
                            opacity: activeValue == val ? 1 : 0,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isCorrect
                                        ? AppColors.green
                                        : AppColors.orange,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    isCorrect
                                        ? Icons.check_rounded
                                        : Icons.place_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                CustomPaint(
                                  size: const Size(10, 6),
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

                // 3) Yatay Ok Uçlu Sayı Doğrusu (veya Cetvel Çizgileri)
                SizedBox(
                  height: 26,
                  width: stageW,
                  child: CustomPaint(
                    painter: _AxisLinePainter(
                      tickCount: ticks.length,
                      isRuler: isRuler,
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // 4) Yuvarlak Sayı Noktaları
                Row(
                  children: [
                    for (final val in ticks)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => onSelect(val),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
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
                              if (round.unitSuffix.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    round.unitSuffix,
                                    style: AppTheme.font(
                                      size: 10.5,
                                      color: AppColors.textSoft,
                                    ),
                                  ),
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
        },
      ),
    );
  }
}

/// Sayı doğrusunun üstündeki görsel sahneyi (kalem + karışlar, boya kalemi,
/// maskot zıplama yayları, analog saat, sürahi veya bayrak) çizer.
class _AboveAxisScenePainter extends CustomPainter {
  const _AboveAxisScenePainter({required this.round});

  final _NumberLineRound round;

  @override
  void paint(Canvas canvas, Size size) {
    final n = round.ticks.length;
    final colW = size.width / n;
    double xOf(int idx) => colW * (idx + 0.5);

    switch (round.scene) {
      case _SceneKind.pencilSpanMeasure:
        final sIdx = round.startIndex ?? 0;
        final eIdx = round.endIndex ?? 3;
        final x1 = xOf(sIdx);
        final x2 = xOf(eIdx);

        // 1) Kurşun Kalem çizimi (x1'den x2'ye tam hizalı!)
        const py = 58.0;
        const ph = 18.0;
        final eraserW = math.min(16.0, (x2 - x1) * 0.16);
        final tipW = math.min(20.0, (x2 - x1) * 0.20);

        // Pembe silgi
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x1, py, eraserW, ph),
            topLeft: const Radius.circular(6),
            bottomLeft: const Radius.circular(6),
          ),
          Paint()..color = AppColors.pinkDark,
        );
        // Sarı/turuncu kalem gövdesi
        canvas.drawRect(
          Rect.fromLTWH(x1 + eraserW, py, (x2 - x1) - eraserW - tipW, ph),
          Paint()..color = AppColors.star,
        );
        canvas.drawLine(
          Offset(x1 + eraserW, py + ph / 2),
          Offset(x2 - tipW, py + ph / 2),
          Paint()
            ..color = AppColors.orangeDark
            ..strokeWidth = 2,
        );
        // Kalem ahşap ucu + kurşun tepe noktası tam x2'de!
        final tipPath = Path()
          ..moveTo(x2 - tipW, py)
          ..lineTo(x2, py + ph / 2)
          ..lineTo(x2 - tipW, py + ph)
          ..close();
        canvas.drawPath(tipPath, Paint()..color = AppColors.woodLight);
        final leadPath = Path()
          ..moveTo(x2 - tipW * 0.35, py + ph * 0.32)
          ..lineTo(x2, py + ph / 2)
          ..lineTo(x2 - tipW * 0.35, py + ph * 0.68)
          ..close();
        canvas.drawPath(leadPath, Paint()..color = AppColors.text);

        // Bitiş kesikli hiza çizgisi
        _drawVerticalGuide(canvas, x1, py + ph, size.height);
        _drawVerticalGuide(canvas, x2, py + ph / 2, size.height);

        // 2) Üstte her birim için "Karış" ölçüm yayları (✋)
        for (var i = sIdx; i < eIdx; i++) {
          final ax = xOf(i);
          final bx = xOf(i + 1);
          final arcRect = Rect.fromLTRB(ax + 2, 18, bx - 2, 54);
          canvas.drawArc(
            arcRect,
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = AppColors.orangeDark
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6,
          );
          _paintLabel(
            canvas,
            '✋',
            Offset((ax + bx) / 2, 14),
            13,
            AppColors.woodText,
          );
        }

      case _SceneKind.rulerObjectMeasure:
        final sIdx = round.startIndex ?? 0;
        final eIdx = round.endIndex ?? 3;
        final x1 = xOf(sIdx);
        final x2 = xOf(eIdx);
        const cy = 44.0;
        const ch = 22.0;
        final tipW = math.min(22.0, (x2 - x1) * 0.2);

        // Mavi boya kalemi (pastel boya)
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x1, cy, (x2 - x1) - tipW, ch),
            topLeft: const Radius.circular(5),
            bottomLeft: const Radius.circular(5),
          ),
          Paint()..color = AppColors.blueDark,
        );
        canvas.drawRect(
          Rect.fromLTWH(x1 + 10, cy, 8, ch),
          Paint()..color = Colors.white.withAlpha(180),
        );
        final crayonTip = Path()
          ..moveTo(x2 - tipW, cy + 2)
          ..lineTo(x2, cy + ch / 2)
          ..lineTo(x2 - tipW, cy + ch - 2)
          ..close();
        canvas.drawPath(crayonTip, Paint()..color = AppColors.blue);
        _drawVerticalGuide(canvas, x1, cy + ch, size.height);
        _drawVerticalGuide(canvas, x2, cy + ch / 2, size.height);
        _paintLabel(
          canvas,
          'Boya Kalemi (? cm)',
          Offset((x1 + x2) / 2, 22),
          12.5,
          AppColors.blueDark,
        );

      case _SceneKind.mascotSteps:
        final sIdx = round.startIndex ?? 0;
        final steps = round.stepCount ?? 2;
        final dir = steps >= 0 ? 1 : -1;
        for (var k = 0; k < steps.abs(); k++) {
          final a = xOf(sIdx + k * dir);
          final b = xOf(sIdx + (k + 1) * dir);
          final left = math.min(a, b);
          final right = math.max(a, b);
          final rect = Rect.fromLTRB(left + 2, 34, right - 2, 82);
          canvas.drawArc(
            rect,
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = AppColors.orangeDark
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
          // Ok ucu
          final tipX = dir > 0 ? right - 3 : left + 3;
          canvas.drawCircle(
            Offset(tipX, 58),
            4,
            Paint()..color = AppColors.orangeDark,
          );
          _paintLabel(
            canvas,
            '${k + 1}.',
            Offset((left + right) / 2, 24),
            11.5,
            AppColors.orangeDark,
          );
        }

      case _SceneKind.patternHops:
        for (var i = 0; i < n - 1; i++) {
          final a = xOf(i);
          final b = xOf(i + 1);
          final diff = round.ticks[i + 1] - round.ticks[i];
          final sign = diff >= 0 ? '+$diff' : '$diff';
          canvas.drawArc(
            Rect.fromLTRB(a + 3, 36, b - 3, 82),
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = AppColors.blueDark
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6,
          );
          _paintLabel(
            canvas,
            sign,
            Offset((a + b) / 2, 24),
            12,
            AppColors.blueDark,
          );
        }

      case _SceneKind.nearestTenFlag:
        final flagNum = round.flagNumber ?? round.ticks.first;
        final minV = round.ticks.first;
        final maxV = round.ticks.last;
        final t = ((flagNum - minV) / math.max(1, maxV - minV)).clamp(0.0, 1.0);
        final fx = xOf(0) + (xOf(n - 1) - xOf(0)) * t;
        // Bayrak direği
        canvas.drawLine(
          Offset(fx, 22),
          Offset(fx, size.height),
          Paint()
            ..color = AppColors.pinkDark
            ..strokeWidth = 3,
        );
        final flag = Path()
          ..moveTo(fx, 22)
          ..lineTo(fx + 34, 33)
          ..lineTo(fx, 44)
          ..close();
        canvas.drawPath(flag, Paint()..color = AppColors.pinkDark);
        _paintLabel(
            canvas, '$flagNum', Offset(fx + 14, 12), 14, AppColors.pinkDark);

      case _SceneKind.clockTimeScale:
        // Ortada sevimli analog saat
        final center = Offset(size.width / 2, 46);
        const r = 34.0;
        canvas.drawCircle(center, r, Paint()..color = Colors.white);
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = AppColors.orangeDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        for (var k = 0; k < 12; k++) {
          final ang = -math.pi / 2 + k * math.pi / 6;
          canvas.drawCircle(
            center + Offset(math.cos(ang), math.sin(ang)) * (r - 6),
            k % 3 == 0 ? 2.4 : 1.3,
            Paint()..color = AppColors.text,
          );
        }
        final minVal = round.clockMinute ?? 30;
        final hrVal = round.clockHour ?? 3;
        final minAng = -math.pi / 2 + (minVal / 60) * 2 * math.pi;
        final hrAng =
            -math.pi / 2 + ((hrVal % 12 + minVal / 60) / 12) * 2 * math.pi;
        // Akrep (kısa)
        canvas.drawLine(
          center,
          center + Offset(math.cos(hrAng), math.sin(hrAng)) * (r * 0.50),
          Paint()
            ..color = AppColors.text
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
        // Yelkovan (uzun)
        canvas.drawLine(
          center,
          center + Offset(math.cos(minAng), math.sin(minAng)) * (r * 0.74),
          Paint()
            ..color = AppColors.pinkDark
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(center, 3.5, Paint()..color = AppColors.orangeDark);

      case _SceneKind.pitcherCupScale:
        final count = round.pitcherCount ?? 2;
        for (var i = 0; i < count; i++) {
          final cx = size.width / 2 + (i - (count - 1) / 2) * 64;
          final rect = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, 50), width: 34, height: 42),
            const Radius.circular(8),
          );
          canvas.drawRRect(rect, Paint()..color = AppColors.blue);
          canvas.drawRRect(
            rect,
            Paint()
              ..color = AppColors.blueDark
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
          // Sürahi kulpu
          canvas.drawArc(
            Rect.fromLTWH(cx + 12, 36, 14, 24),
            -math.pi / 2,
            math.pi,
            false,
            Paint()
              ..color = AppColors.blueDark
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
        }
    }
  }

  void _drawVerticalGuide(Canvas c, double x, double y1, double y2) {
    final p = Paint()
      ..color = AppColors.woodDark.withAlpha(150)
      ..strokeWidth = 2;
    for (var y = y1; y < y2; y += 6) {
      c.drawLine(Offset(x, y), Offset(x, math.min(y + 3, y2)), p);
    }
  }

  void _paintLabel(
    Canvas c,
    String text,
    Offset center,
    double fontSize,
    Color color,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AboveAxisScenePainter old) =>
      old.round != round;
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
  const _AxisLinePainter({required this.tickCount, this.isRuler = false});

  final int tickCount;
  final bool isRuler;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final p = Paint()
      ..color = isRuler ? AppColors.woodText : AppColors.text
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(6, y), Offset(size.width - 6, y), p);
    if (!isRuler) {
      canvas.drawLine(Offset(14, y - 7), Offset(5, y), p);
      canvas.drawLine(Offset(14, y + 7), Offset(5, y), p);
    }
    canvas.drawLine(
      Offset(size.width - 14, y - 7),
      Offset(size.width - 5, y),
      p,
    );
    canvas.drawLine(
      Offset(size.width - 14, y + 7),
      Offset(size.width - 5, y),
      p,
    );

    final colWidth = size.width / tickCount;
    for (var i = 0; i < tickCount; i++) {
      final cx = colWidth * (i + 0.5);
      canvas.drawLine(Offset(cx, y - 9), Offset(cx, y + 9), p);
      // Cetvel modunda ara milimetre/yarım çentikleri
      if (isRuler && i < tickCount - 1) {
        final mid = cx + colWidth / 2;
        canvas.drawLine(
          Offset(mid, y - 5),
          Offset(mid, y + 5),
          Paint()
            ..color = AppColors.woodDark
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AxisLinePainter old) =>
      old.tickCount != tickCount || old.isRuler != isRuler;
}

class _BottomNumberButton extends StatelessWidget {
  const _BottomNumberButton({
    required this.value,
    required this.unitSuffix,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final int value;
  final String unitSuffix;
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