import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/game_widgets.dart';
import '../widgets/ui_kit.dart';
import 'result_screen.dart';

class _MoneyUnit {
  const _MoneyUnit({
    required this.valueInKurus,
    required this.label,
    required this.isCoin,
    required this.color,
  });

  final int valueInKurus;
  final String label;
  final bool isCoin;
  final Color color;
}

class _MoneyRound {
  const _MoneyRound({
    required this.itemEmoji,
    required this.itemName,
    required this.targetKurus,
    required this.targetLabel,
    required this.speech,
    required this.availableUnits,
    required this.useKurusDisplay,
  });

  final String itemEmoji;
  final String itemName;
  final int targetKurus;
  final String targetLabel;
  final String speech;
  final List<_MoneyUnit> availableUnits;
  final bool useKurusDisplay;
}

/// 🪙 PARA KONUSU OYUNU: Kumbara ve Paralarımız
///
/// - 1. Sınıf (MAT.1.1.9): 1 TL, 5 TL, 10 TL, 20 TL, 50 TL, 100 TL ve 200 TL paralarımızı tanıma ve birleştirme.
/// - 2. Sınıf (MAT.2.1.8): Kuruş (10 kr, 25 kr, 50 kr) ve Türk lirası (1 TL = 100 kr) ilişkisi ve alışveriş hesabı.
class MoneyGameScreen extends StatefulWidget {
  const MoneyGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<MoneyGameScreen> createState() => _MoneyGameScreenState();
}

class _MoneyGameScreenState extends State<MoneyGameScreen> {
  static const int _totalRounds = 5;

  static const _u10kr = _MoneyUnit(
    valueInKurus: 10,
    label: '10 kr',
    isCoin: true,
    color: Color(0xFFD99B66),
  );
  static const _u25kr = _MoneyUnit(
    valueInKurus: 25,
    label: '25 kr',
    isCoin: true,
    color: Color(0xFFC2C8D1),
  );
  static const _u50kr = _MoneyUnit(
    valueInKurus: 50,
    label: '50 kr',
    isCoin: true,
    color: AppColors.star,
  );
  static const _u1tl = _MoneyUnit(
    valueInKurus: 100,
    label: '1 TL',
    isCoin: true,
    color: AppColors.starDark,
  );
  static const _u5tl = _MoneyUnit(
    valueInKurus: 500,
    label: '5 TL',
    isCoin: false,
    color: AppColors.purple,
  );
  static const _u10tl = _MoneyUnit(
    valueInKurus: 1000,
    label: '10 TL',
    isCoin: false,
    color: AppColors.pink,
  );
  static const _u20tl = _MoneyUnit(
    valueInKurus: 2000,
    label: '20 TL',
    isCoin: false,
    color: AppColors.green,
  );
  static const _u50tl = _MoneyUnit(
    valueInKurus: 5000,
    label: '50 TL',
    isCoin: false,
    color: AppColors.orange,
  );
  static const _u100tl = _MoneyUnit(
    valueInKurus: 10000,
    label: '100 TL',
    isCoin: false,
    color: AppColors.blue,
  );
  static const _u200tl = _MoneyUnit(
    valueInKurus: 20000,
    label: '200 TL',
    isCoin: false,
    color: Color(0xFFE6B450),
  );

  final math.Random _rng = math.Random();

  int _roundIndex = 1;
  int _firstTryCorrect = 0;
  bool _mistakeThisRound = false;

  late _MoneyRound _round;
  final List<_MoneyUnit> _tray = [];
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;
  int get _currentKurus =>
      _tray.fold<int>(0, (sum, item) => sum + item.valueInKurus);

  @override
  void initState() {
    super.initState();
    _round = _buildRound(_roundIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(_round.speech);
    });
  }

  @override
  void dispose() {
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  String _formatAmount(int kurus, {required bool useKurus}) {
    if (!useKurus) return '${kurus ~/ 100} TL';
    if (kurus == 0) return '0 kr';
    if (kurus < 100) return '$kurus kr';
    final tl = kurus ~/ 100;
    final kr = kurus % 100;
    if (kr == 0) return '$tl TL (=$kurus kr)';
    return '$tl TL $kr kr';
  }

  _MoneyRound _buildRound(int roundNum) {
    if (_grade == 1) {
      // 1. Sınıf MEB MAT.1.1.9: 1 TL, 5 TL, 10 TL, 20 TL, 50 TL, 100 TL ve 200 TL
      const items1 = [
        ('✏️', 'Kurşun Kalem', [6, 7, 8, 11, 12], [_u1tl, _u5tl, _u10tl]),
        ('🎨', 'Boya Kalemi', [15, 25, 30, 35], [_u5tl, _u10tl, _u20tl]),
        (
          '📘',
          'Masal Kitabı',
          [40, 55, 60, 70],
          [_u5tl, _u10tl, _u20tl, _u50tl]
        ),
        ('🎒', 'Okul Çantası', [120, 150, 170], [_u20tl, _u50tl, _u100tl]),
        ('🛴', 'Orman Scooterı', [200, 250, 300], [_u50tl, _u100tl, _u200tl]),
      ];
      final entry = items1[(roundNum - 1) % items1.length];
      final priceTl = entry.$3[_rng.nextInt(entry.$3.length)];
      return _MoneyRound(
        itemEmoji: entry.$1,
        itemName: entry.$2,
        targetKurus: priceTl * 100,
        targetLabel: '$priceTl TL',
        speech:
            '${entry.$2} $priceTl Türk lirası. Kumbaraya $priceTl lira ekle.',
        availableUnits: entry.$4,
        useKurusDisplay: false,
      );
    }

    // 2. Sınıf MEB MAT.2.1.8: Kuruş - TL ilişkisi (100 kr = 1 TL) ve alışveriş
    if (roundNum.isOdd) {
      // Kuruş ve 1 TL dönüşüm turları
      const kurusTargets = [
        ('🍬', 'Meyveli Şeker', 75, '75 kr', [_u10kr, _u25kr, _u50kr]),
        ('✏️', 'Renkli Silgi', 100, '1 TL (100 kr)', [_u25kr, _u50kr, _u1tl]),
        ('📎', 'Defter Etiketi', 150, '1 TL 50 kr', [_u25kr, _u50kr, _u1tl]),
      ];
      final pick = kurusTargets[(roundNum ~/ 2) % kurusTargets.length];
      return _MoneyRound(
        itemEmoji: pick.$1,
        itemName: pick.$2,
        targetKurus: pick.$3,
        targetLabel: pick.$4,
        speech:
            '${pick.$2} fiyatı ${pick.$4}. Kuruş ve liraları kumbarada birleştir.',
        availableUnits: pick.$5,
        useKurusDisplay: true,
      );
    } else {
      const tlTargets = [
        ('📒', 'Resim Defteri', [36, 42, 47], [_u1tl, _u5tl, _u10tl, _u20tl]),
        ('🧩', 'Orman Yapbozu', [65, 75, 85], [_u5tl, _u10tl, _u20tl, _u50tl]),
      ];
      final pick = tlTargets[(roundNum ~/ 2 - 1) % tlTargets.length];
      final priceTl = pick.$3[_rng.nextInt(pick.$3.length)];
      return _MoneyRound(
        itemEmoji: pick.$1,
        itemName: pick.$2,
        targetKurus: priceTl * 100,
        targetLabel: '$priceTl TL',
        speech: '${pick.$2} $priceTl lira. Doğru paraları kumbaraya ekle.',
        availableUnits: pick.$4,
        useKurusDisplay: false,
      );
    }
  }

  void _addUnit(_MoneyUnit unit) {
    if (_isCorrect == true || _tray.length >= 10) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _tray.add(unit);
      _isCorrect = null;
    });
  }

  void _removeAt(int index) {
    if (_isCorrect == true) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _tray.removeAt(index);
      _isCorrect = null;
    });
  }

  void _clearTray() {
    if (_isCorrect == true || _tray.isEmpty) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _tray.clear();
      _isCorrect = null;
    });
  }

  Future<void> _checkPayment() async {
    if (_isCorrect == true) return;

    if (_currentKurus == _round.targetKurus) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeThisRound) _firstTryCorrect++;
      setState(() {
        _isCorrect = true;
        _feedback = 'Harika! Tam ${_round.targetLabel} topladın!';
      });
      DeviceService.instance.speak('Harika! Tam tutarı topladın.');

      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;

      if (_roundIndex < _totalRounds) {
        setState(() {
          _roundIndex++;
          _mistakeThisRound = false;
          _tray.clear();
          _isCorrect = null;
          _feedback = '';
          _round = _buildRound(_roundIndex);
        });
        DeviceService.instance.speak(_round.speech);
      } else {
        await _finishGame();
      }
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      final more = _currentKurus > _round.targetKurus;
      setState(() {
        _isCorrect = false;
        _feedback = more
            ? 'Biraz fazla oldu! Kumbaradaki bir paraya dokunup çıkarabilirsin.'
            : 'Henüz eksik! Kumbaraya biraz daha para ekleyelim.';
      });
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
                builder: (_) => MoneyGameScreen(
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
    final currentText = _formatAmount(
      _currentKurus,
      useKurus: _round.useKurusDisplay,
    );
    final exactMatch = _currentKurus == _round.targetKurus;

    return Scaffold(
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Column(
            children: [
              GameTopBar(
                title: widget.game.title,
                onSpeak: () => DeviceService.instance.speak(_round.speech),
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
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.orange,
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

              // 1) Ürün ve Fiyat Etiketi Kartı
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(244),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          _round.itemEmoji,
                          style: const TextStyle(fontSize: 34),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _round.itemName,
                              style: AppTheme.font(
                                size: 19,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _round.useKurusDisplay
                                  ? 'Not: 100 kr = 1 TL'
                                  : 'Paraları kumbaraya ekle!',
                              style: AppTheme.font(
                                size: 13,
                                color: AppColors.textSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          _round.targetLabel,
                          style: AppTheme.font(
                            size: 19,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 2) Kumbara Tepsisi (Eklenen paralar, dokununca geri alınır)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: exactMatch
                          ? AppColors.pastelOf(AppColors.green)
                          : Colors.white.withAlpha(225),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: exactMatch ? AppColors.greenDark : Colors.white,
                        width: 3,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              exactMatch
                                  ? Icons.check_circle_rounded
                                  : Icons.savings_rounded,
                              color: exactMatch
                                  ? AppColors.greenDark
                                  : AppColors.orangeDark,
                              size: 24,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Kumbarada: $currentText',
                                style: AppTheme.font(
                                  size: 17,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (_tray.isNotEmpty)
                              GestureDetector(
                                onTap: _clearTray,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.refresh_rounded,
                                        size: 16,
                                        color: AppColors.pinkDark,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Temizle',
                                        style: AppTheme.font(
                                          size: 12.5,
                                          weight: FontWeight.w700,
                                          color: AppColors.pinkDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Divider(height: 16),
                        Expanded(
                          child: _tray.isEmpty
                              ? Center(
                                  child: Text(
                                    'Aşağıdaki madeni veya kâğıt paralara\ndokunarak kumbaraya at!',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.font(
                                      size: 15,
                                      color: AppColors.textSoft,
                                    ),
                                  ),
                                )
                              : SingleChildScrollView(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (var i = 0; i < _tray.length; i++)
                                        GestureDetector(
                                          onTap: () => _removeAt(i),
                                          child: _MoneyVisualToken(
                                            unit: _tray[i],
                                            compact: true,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              if (_isCorrect != null)
                FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

              // 3) Seçilebilir Madeni ve Kâğıt Paralarımız
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final unit in _round.availableUnits)
                      GestureDetector(
                        onTap: () => _addUnit(unit),
                        child: _MoneyVisualToken(unit: unit),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 4) Öde & Kontrol Et Butonu
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: BigButton(
                  label: 'Ödemeyi Kontrol Et',
                  icon: Icons.check_circle_rounded,
                  color: _tray.isEmpty ? AppColors.locked : AppColors.green,
                  height: 58,
                  fontSize: 20,
                  onTap: _tray.isEmpty ? null : _checkPayment,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyVisualToken extends StatelessWidget {
  const _MoneyVisualToken({required this.unit, this.compact = false});

  final _MoneyUnit unit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (unit.isCoin) {
      final d = compact ? 52.0 : 62.0;
      return Container(
        width: d,
        height: d,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: unit.color,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x22384052), offset: Offset(0, 3)),
          ],
        ),
        child: Container(
          width: d * 0.72,
          height: d * 0.72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(185),
          ),
          child: Text(
            unit.label,
            textAlign: TextAlign.center,
            style: AppTheme.font(
              size: compact ? 11.5 : 13,
              weight: FontWeight.w700,
              color: AppColors.woodText,
            ),
          ),
        ),
      );
    }

    // Kâğıt Türk Lirası Banknot görünümü
    return Container(
      width: compact ? 78 : 92,
      height: compact ? 44 : 54,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: unit.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x22384052), offset: Offset(0, 3)),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Colors.white.withAlpha(190), width: 1.5),
        ),
        child: Text(
          unit.label,
          style: AppTheme.font(
            size: compact ? 14 : 16.5,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}