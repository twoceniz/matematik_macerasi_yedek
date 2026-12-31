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

class _GraphCategory {
  const _GraphCategory({
    required this.emoji,
    required this.name,
    required this.color,
    required this.actualValue,
  });

  final String emoji;
  final String name;
  final Color color;

  /// Gerçek veri sayısı (1. sınıfta 1..5; 2. sınıfta ölçek=2 iken çift sayı 2..10)
  final int actualValue;
}

class _GraphRound {
  const _GraphRound({
    required this.isBuildMode,
    required this.unitScale,
    required this.prompt,
    required this.categories,
    this.options = const [],
    this.correctOption = '',
  });

  /// `true`: Çetele tablosuna göre sütunlara dokunarak grafiği oluşturma turu
  /// `false`: Hazır grafiği yorumlayıp soruyu cevaplama turu
  final bool isBuildMode;

  /// 1. sınıfta 1 (her sembol = 1 veri), 2. sınıfta 2 (her ⭐ = 2 veri)
  final int unitScale;
  final String prompt;
  final List<_GraphCategory> categories;
  final List<String> options;
  final String correctOption;
}

/// 📊 VERİYE DAYALI ARAŞTIRMA OYUNU: Orman Grafiği
///
/// - 1. Sınıf 7. Tema (MAT.1.4.1): Çetele tablosu, sıklık tablosu ve nesne grafiği (her sembol = 1 birim).
/// - 2. Sınıf 6. Tema (MAT.2.4.1): Çetele tablosu ve ölçekli şekil grafiği (her ⭐ = 2 birim) oluşturma ve yorumlama.
class DataGraphGameScreen extends StatefulWidget {
  const DataGraphGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<DataGraphGameScreen> createState() => _DataGraphGameScreenState();
}

class _DataGraphGameScreenState extends State<DataGraphGameScreen> {
  static const int _totalRounds = 5;
  static const int _maxSymbolsPerCol = 5;

  final math.Random _rng = math.Random();

  int _roundIndex = 1;
  int _firstTryCorrect = 0;
  bool _mistakeThisRound = false;

  late _GraphRound _round;
  List<int> _playerSymbols = [0, 0, 0];
  final Set<String> _wrongOptions = {};
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;

  @override
  void initState() {
    super.initState();
    _setupRound(_roundIndex);
  }

  void _setupRound(int roundNum) {
    _round = _buildRound(roundNum);
    _playerSymbols = _round.isBuildMode
        ? [0, 0, 0]
        : _round.categories
            .map((c) => c.actualValue ~/ _round.unitScale)
            .toList();
    _wrongOptions.clear();
    _mistakeThisRound = false;
    _isCorrect = null;
    _feedback = '';
  }

  _GraphRound _buildRound(int roundNum) {
    final scale = _grade == 1 ? 1 : 2;
    const themes = [
      [('🍎', 'Elma'), ('🍓', 'Çilek'), ('🍌', 'Muz')],
      [('🦊', 'Tilki'), ('🐰', 'Tavşan'), ('🐼', 'Panda')],
      [('⚽', 'Futbol'), ('🏀', 'Basket'), ('🎾', 'Tenis')],
    ];
    const palette = [AppColors.pinkDark, AppColors.green, AppColors.orange];
    final group = themes[(roundNum - 1) % themes.length];

    // Birbirinden farklı 3 sembol sayısı seç (1..5 sembol -> scale ile çarpılır)
    final symbolCounts = [1, 2, 3, 4, 5]..shuffle(_rng);
    final cats = List<_GraphCategory>.generate(3, (i) {
      return _GraphCategory(
        emoji: group[i].$1,
        name: group[i].$2,
        color: palette[i],
        actualValue: symbolCounts[i] * scale,
      );
    });

    // 1., 3. ve 5. turlarda Çetele -> Grafik Oluşturma; 2. ve 4. turlarda Grafik Yorumlama
    if (roundNum.isOdd) {
      return _GraphRound(
        isBuildMode: true,
        unitScale: scale,
        prompt: scale == 1
            ? 'Çetele tablosuna göre sütunlara dokunup nesne grafiğini tamamla!'
            : 'Çetele tablosuna göre şekil grafiğini tamamla! (Her ⭐ = 2 oy)',
        categories: cats,
      );
    }

    // Yorumlama turu
    if (roundNum == 2) {
      final total = cats.fold<int>(0, (s, c) => s + c.actualValue);
      final opts = <int>{
        total,
        math.max(3, total - scale),
        total + scale,
      }.map((e) => '$e').toList()
        ..sort();
      return _GraphRound(
        isBuildMode: false,
        unitScale: scale,
        prompt: 'Grafiğe göre ankete TOPLAM kaç kişi katılmıştır?',
        categories: cats,
        options: opts,
        correctOption: '$total',
      );
    } else {
      // Fark veya en çok karşılaştırması
      final sorted = List<_GraphCategory>.from(cats)
        ..sort((a, b) => b.actualValue.compareTo(a.actualValue));
      final most = sorted.first;
      final least = sorted.last;
      final diff = most.actualValue - least.actualValue;
      final opts = <int>{
        diff,
        diff + scale,
        math.max(1, diff - scale),
      }.map((e) => '$e').toList()
        ..sort();
      return _GraphRound(
        isBuildMode: false,
        unitScale: scale,
        prompt:
            '${most.name} sevenler, ${least.name} sevenlerden KAÇ FAZLADIR?',
        categories: cats,
        options: opts,
        correctOption: '$diff',
      );
    }
  }

  void _changeColumn(int col, int delta) {
    if (!_round.isBuildMode || _isCorrect == true) return;
    final next = (_playerSymbols[col] + delta).clamp(0, _maxSymbolsPerCol);
    if (next == _playerSymbols[col]) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _playerSymbols[col] = next;
      _isCorrect = null;
    });
  }

  Future<void> _checkBuildGraph() async {
    if (_isCorrect == true) return;
    var ok = true;
    for (var i = 0; i < _round.categories.length; i++) {
      if (_playerSymbols[i] * _round.unitScale !=
          _round.categories[i].actualValue) {
        ok = false;
        break;
      }
    }

    if (ok) {
      await _handleSuccess(
          'Harika! Grafiği çetele tablosuna göre doğru kurdun!');
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _isCorrect = false;
        _feedback = _round.unitScale == 2
            ? 'Unutma: Her ⭐ 2 çizgiyi gösteriyor! Tekrar kontrol edelim.'
            : 'Çetele çizgilerini sayıp sütunları tekrar ayarlayalım!';
      });
    }
  }

  Future<void> _selectAnswer(String option) async {
    if (_isCorrect == true) return;
    if (option == _round.correctOption) {
      await _handleSuccess('Doğru! Grafiği çok güzel yorumladın!');
    } else {
      _mistakeThisRound = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _wrongOptions.add(option);
        _isCorrect = false;
        _feedback = _round.unitScale == 2
            ? 'Her ⭐ sembolünü 2\'şer sayarak tekrar bakalım!'
            : 'Grafikteki sembolleri tekrar sayıp deneyelim!';
      });
    }
  }

  Future<void> _handleSuccess(String msg) async {
    DeviceService.instance.feedbackCorrect();
    if (!_mistakeThisRound) _firstTryCorrect++;
    setState(() {
      _isCorrect = true;
      _feedback = msg;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1150));
    if (!mounted) return;

    if (_roundIndex < _totalRounds) {
      setState(() {
        _roundIndex++;
        _setupRound(_roundIndex);
      });
    } else {
      await _finishGame();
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
                builder: (_) => DataGraphGameScreen(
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
              GameTopBar(title: widget.game.title),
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
              PromptCard(
                text: _round.prompt,
                subText: _round.unitScale == 1
                    ? 'Not: Her sembol 1 birimi gösterir.'
                    : 'Not: Grafikteki her ⭐ sembolü 2 birimi gösterir!',
              ),
              const SizedBox(height: 8),

              // 1) Çetele Tablosu (Oluşturma modunda gösterilir)
              if (_round.isBuildMode)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(240),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                    child: Row(
                      children: [
                        for (final cat in _round.categories)
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '${cat.emoji} ${cat.name}',
                                  style: AppTheme.font(
                                    size: 13,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  height: 24,
                                  width: 68,
                                  child: CustomPaint(
                                    painter: _TallyMarksPainter(
                                      count: cat.actualValue,
                                      color: cat.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 8),

              // 2) Etkileşimli Nesne / Şekil Grafiği Sütunları
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(232),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < _round.categories.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: _GraphColumnWidget(
                              category: _round.categories[i],
                              symbolCount: _playerSymbols[i],
                              maxSymbols: _maxSymbolsPerCol,
                              useStarSymbol: _round.unitScale == 2,
                              editable: _round.isBuildMode,
                              onIncrement: () => _changeColumn(i, 1),
                              onDecrement: () => _changeColumn(i, -1),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              if (_isCorrect != null)
                FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

              // 3) Alt Kontrol Butonu veya Yorumlama Seçenekleri
              if (_round.isBuildMode)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: BigButton(
                    label: 'Grafiği Kontrol Et',
                    icon: Icons.bar_chart_rounded,
                    color: AppColors.green,
                    height: 58,
                    fontSize: 20,
                    onTap: _checkBuildGraph,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      for (var i = 0; i < _round.options.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _GraphChoiceCard(
                            label: _round.options[i],
                            isCorrect: _isCorrect == true &&
                                _round.options[i] == _round.correctOption,
                            isWrong: _wrongOptions.contains(_round.options[i]),
                            onTap: () => _selectAnswer(_round.options[i]),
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

class _GraphColumnWidget extends StatelessWidget {
  const _GraphColumnWidget({
    required this.category,
    required this.symbolCount,
    required this.maxSymbols,
    required this.useStarSymbol,
    required this.editable,
    required this.onIncrement,
    required this.onDecrement,
  });

  final _GraphCategory category;
  final int symbolCount;
  final int maxSymbols;
  final bool useStarSymbol;
  final bool editable;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (editable)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SmallRoundBtn(
                icon: Icons.remove_rounded,
                color: AppColors.pink,
                onTap: onDecrement,
              ),
              const SizedBox(width: 6),
              _SmallRoundBtn(
                icon: Icons.add_rounded,
                color: AppColors.green,
                onTap: onIncrement,
              ),
            ],
          ),
        if (editable) const SizedBox(height: 6),
        Expanded(
          child: GestureDetector(
            onTap: editable ? onIncrement : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.pastelOf(category.color),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var s = 0; s < symbolCount; s++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1.5),
                      child: Text(
                        useStarSymbol ? '⭐' : category.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${category.emoji} ${category.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.font(size: 13, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SmallRoundBtn extends StatelessWidget {
  const _SmallRoundBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(color: Color(0x18384052), offset: Offset(0, 2)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _GraphChoiceCard extends StatelessWidget {
  const _GraphChoiceCard({
    required this.label,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String label;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isCorrect
        ? AppColors.green
        : (isWrong ? AppColors.pastelOf(AppColors.pink) : Colors.white);
    final border = isCorrect
        ? AppColors.greenDark
        : (isWrong ? AppColors.pinkDark : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x1E384052), offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isCorrect || isWrong) ...[
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.close_rounded,
                size: 18,
                color: isCorrect ? Colors.white : AppColors.pinkDark,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTheme.font(
                size: 24,
                weight: FontWeight.w700,
                color: isCorrect ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gerçek MEB çetele tablosu çizimi (her 5. çizgi grubu yatay/çapraz bağlar).
class _TallyMarksPainter extends CustomPainter {
  const _TallyMarksPainter({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final groups = (count / 5).ceil();
    final totalW = groups * 24.0;
    var startX = (size.width - totalW) / 2 + 3;

    var rem = count;
    while (rem > 0) {
      final inGroup = math.min(5, rem);
      final verticals = math.min(4, inGroup);
      for (var i = 0; i < verticals; i++) {
        final x = startX + i * 5.0;
        canvas.drawLine(Offset(x, 3), Offset(x, size.height - 3), p);
      }
      if (inGroup == 5) {
        canvas.drawLine(
          Offset(startX - 2, size.height - 5),
          Offset(startX + 17, 5),
          p,
        );
      }
      rem -= inGroup;
      startX += 26;
    }
  }

  @override
  bool shouldRepaint(covariant _TallyMarksPainter old) =>
      old.count != count || old.color != color;
}