import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/game_widgets.dart';
import 'result_screen.dart';

enum _ShapeGlyph {
  triangle,
  square,
  rectangle,
  circleRing, // Çember (içi boş halka)
  filledDisc, // Daire (2. sınıf içi dolu)
  cube3d,
  cylinder3d,
  sphere3d,
  prism3d,
  fractionWhole,
  fractionHalf,
  fractionQuarter,
  symmetricButterfly,
}

class _ShapeCardSpec {
  const _ShapeCardSpec({
    required this.pairId,
    required this.glyph,
    required this.color,
    this.rotation = 0,
    this.scale = 1.0,
    this.caption,
  });

  final String pairId;
  final _ShapeGlyph glyph;
  final Color color;
  final double rotation;
  final double scale;
  final String? caption;
}

class _ShapeRound {
  const _ShapeRound({
    required this.prompt,
    required this.speech,
    required this.left,
    required this.right,
  });

  final String prompt;
  final String speech;
  final List<_ShapeCardSpec> left;
  final List<_ShapeCardSpec> right;
}

/// 8. EKRAN: ŞEKİL EŞLEŞTİRME OYUNU (1. ve 2. Sınıf MEB Nesnelerin Geometrisi)
///
/// Tasarım görseli 8. ekran ile birebir uyumlu:
/// - İki dikey sütunda 4'er şekil kartı ve ortada bağlantı noktaları
/// - Eşleşen kartlar arasında renkli kavisli çizgi ve onay ikonu (✓)
/// - Altta maskot ve "Harika yapıyorsun!" konuşma balonu
class ShapeMatchGameScreen extends StatefulWidget {
  const ShapeMatchGameScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;

  @override
  State<ShapeMatchGameScreen> createState() => _ShapeMatchGameScreenState();
}

class _ShapeMatchGameScreenState extends State<ShapeMatchGameScreen> {
  static const int _totalRounds = 3;
  final math.Random _rng = math.Random();

  int _roundIndex = 1;
  int _cleanMatches = 0; // İlk denemede doğru eşleşen çift sayısı (toplam 12)
  final Set<String> _mistakenPairs = {};

  late _ShapeRound _round;
  int? _selectedLeft;
  int? _selectedRight;

  /// Sol indeks -> Eşleştiği sağ indeks
  final Map<int, int> _matchedLeftToRight = {};
  bool? _lastFeedbackGood;
  String _feedbackText = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';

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

  _ShapeRound _buildRound(int roundNum) {
    final code = widget.focusOutcomeCode;

    List<_ShapeCardSpec> shuffleRight(List<_ShapeCardSpec> items) {
      final copy = List<_ShapeCardSpec>.from(items)..shuffle(_rng);
      // Tamamen aynı sırada denk gelirse bir kez kaydır
      var allSame = true;
      for (var i = 0; i < items.length; i++) {
        if (copy[i].pairId != items[i].pairId) {
          allSame = false;
          break;
        }
      }
      if (allSame && copy.length > 1) {
        final first = copy.removeAt(0);
        copy.add(first);
      }
      return copy;
    }

    if (_grade == 1) {
      // 1. SINIF MEB: Üçgen, Kare, Dikdörtgen, Çember ve Eş Nesneler
      if (code == 'MAT.1.3.2' || (code == null && roundNum == 2)) {
        // MAT.1.3.2: Nesnelerin eşliği (hem biçimi hem büyüklüğü aynı olanlar eştir)
        const left = [
          _ShapeCardSpec(
            pairId: 'big_sq',
            glyph: _ShapeGlyph.square,
            color: AppColors.blueDark,
            scale: 1.08,
          ),
          _ShapeCardSpec(
            pairId: 'small_sq',
            glyph: _ShapeGlyph.square,
            color: AppColors.pinkDark,
            scale: 0.68,
          ),
          _ShapeCardSpec(
            pairId: 'big_tri',
            glyph: _ShapeGlyph.triangle,
            color: AppColors.greenDark,
            scale: 1.08,
          ),
          _ShapeCardSpec(
            pairId: 'small_tri',
            glyph: _ShapeGlyph.triangle,
            color: AppColors.orangeDark,
            scale: 0.68,
          ),
        ];
        return _ShapeRound(
          prompt: 'Biçimi ve büyüklüğü EŞ olan şekilleri eşleştir.',
          speech: 'Biçimi ve büyüklüğü birebir eş olan şekilleri eşleştir.',
          left: left,
          right: shuffleRight(left),
        );
      }

      if (code == 'MAT.1.3.3' ||
          code == 'MAT.1.3.4' ||
          (code == null && roundNum == 3)) {
        // MAT.1.3.4 & 1.3.5: Şekilleri adlarıyla eşleştir
        const left = [
          _ShapeCardSpec(
            pairId: 'tri',
            glyph: _ShapeGlyph.triangle,
            color: AppColors.blueDark,
          ),
          _ShapeCardSpec(
            pairId: 'sq',
            glyph: _ShapeGlyph.square,
            color: AppColors.greenDark,
          ),
          _ShapeCardSpec(
            pairId: 'rect',
            glyph: _ShapeGlyph.rectangle,
            color: AppColors.orangeDark,
          ),
          _ShapeCardSpec(
            pairId: 'ring',
            glyph: _ShapeGlyph.circleRing,
            color: AppColors.pinkDark,
          ),
        ];
        const rightRaw = [
          _ShapeCardSpec(
            pairId: 'tri',
            glyph: _ShapeGlyph.triangle,
            color: AppColors.blueDark,
            scale: 0.72,
            caption: 'Üçgen',
          ),
          _ShapeCardSpec(
            pairId: 'sq',
            glyph: _ShapeGlyph.square,
            color: AppColors.greenDark,
            scale: 0.72,
            caption: 'Kare',
          ),
          _ShapeCardSpec(
            pairId: 'rect',
            glyph: _ShapeGlyph.rectangle,
            color: AppColors.orangeDark,
            scale: 0.72,
            caption: 'Dikdörtgen',
          ),
          _ShapeCardSpec(
            pairId: 'ring',
            glyph: _ShapeGlyph.circleRing,
            color: AppColors.pinkDark,
            scale: 0.72,
            caption: 'Çember',
          ),
        ];
        return _ShapeRound(
          prompt: 'Geometrik şekilleri isimleriyle eşleştir.',
          speech: 'Üçgen, kare, dikdörtgen ve çemberi isimleriyle eşleştir.',
          left: left,
          right: shuffleRight(rightRaw),
        );
      }

      // Tur 1 (Varsayılan MAT.1.3.5): Aynı şekilleri eşleştir (Üçgen, Kare, Dikdörtgen, Çember)
      const left = [
        _ShapeCardSpec(
          pairId: 'ring',
          glyph: _ShapeGlyph.circleRing,
          color: AppColors.pinkDark,
        ),
        _ShapeCardSpec(
          pairId: 'tri',
          glyph: _ShapeGlyph.triangle,
          color: AppColors.blueDark,
        ),
        _ShapeCardSpec(
          pairId: 'rect',
          glyph: _ShapeGlyph.rectangle,
          color: AppColors.orangeDark,
        ),
        _ShapeCardSpec(
          pairId: 'sq',
          glyph: _ShapeGlyph.square,
          color: AppColors.greenDark,
        ),
      ];
      return _ShapeRound(
        prompt: 'Aynı şekilleri eşleştir.',
        speech: 'Sol ve sağ sütundaki aynı geometrik şekilleri eşleştir.',
        left: left,
        right: shuffleRight(left),
      );
    }

    // 2. SINIF MEB: Cisimler (MAT.2.3.1), Dönme/Büyüklük değişmezliği (MAT.2.3.4),
    // Kesirler (MAT.2.1.7) ve Simetri (MAT.2.3.7)
    if (code == 'MAT.2.3.1' ||
        code == 'MAT.2.3.2' ||
        (code == null && roundNum == 2)) {
      const left = [
        _ShapeCardSpec(
          pairId: 'cube',
          glyph: _ShapeGlyph.cube3d,
          color: AppColors.blueDark,
        ),
        _ShapeCardSpec(
          pairId: 'cyl',
          glyph: _ShapeGlyph.cylinder3d,
          color: AppColors.orangeDark,
        ),
        _ShapeCardSpec(
          pairId: 'sph',
          glyph: _ShapeGlyph.sphere3d,
          color: AppColors.pinkDark,
        ),
        _ShapeCardSpec(
          pairId: 'pri',
          glyph: _ShapeGlyph.prism3d,
          color: AppColors.greenDark,
        ),
      ];
      const rightRaw = [
        _ShapeCardSpec(
          pairId: 'cube',
          glyph: _ShapeGlyph.cube3d,
          color: AppColors.blueDark,
          scale: 0.72,
          caption: 'Küp',
        ),
        _ShapeCardSpec(
          pairId: 'cyl',
          glyph: _ShapeGlyph.cylinder3d,
          color: AppColors.orangeDark,
          scale: 0.72,
          caption: 'Silindir',
        ),
        _ShapeCardSpec(
          pairId: 'sph',
          glyph: _ShapeGlyph.sphere3d,
          color: AppColors.pinkDark,
          scale: 0.72,
          caption: 'Küre',
        ),
        _ShapeCardSpec(
          pairId: 'pri',
          glyph: _ShapeGlyph.prism3d,
          color: AppColors.greenDark,
          scale: 0.72,
          caption: 'Prizma',
        ),
      ];
      return _ShapeRound(
        prompt: 'Geometrik cisimleri adlarıyla eşleştir.',
        speech: 'Küp, silindir, küre ve prizmayı doğru kartlarla eşleştir.',
        left: left,
        right: shuffleRight(rightRaw),
      );
    }

    if (code == 'MAT.2.1.7' ||
        code == 'MAT.2.3.7' ||
        (code == null && roundNum == 3)) {
      const left = [
        _ShapeCardSpec(
          pairId: 'whole',
          glyph: _ShapeGlyph.fractionWhole,
          color: AppColors.orange,
        ),
        _ShapeCardSpec(
          pairId: 'half',
          glyph: _ShapeGlyph.fractionHalf,
          color: AppColors.green,
        ),
        _ShapeCardSpec(
          pairId: 'quarter',
          glyph: _ShapeGlyph.fractionQuarter,
          color: AppColors.blueDark,
        ),
        _ShapeCardSpec(
          pairId: 'sym',
          glyph: _ShapeGlyph.symmetricButterfly,
          color: AppColors.purpleDark,
        ),
      ];
      const rightRaw = [
        _ShapeCardSpec(
          pairId: 'whole',
          glyph: _ShapeGlyph.fractionWhole,
          color: AppColors.orange,
          scale: 0.70,
          caption: 'Bütün',
        ),
        _ShapeCardSpec(
          pairId: 'half',
          glyph: _ShapeGlyph.fractionHalf,
          color: AppColors.green,
          scale: 0.70,
          caption: 'Yarım',
        ),
        _ShapeCardSpec(
          pairId: 'quarter',
          glyph: _ShapeGlyph.fractionQuarter,
          color: AppColors.blueDark,
          scale: 0.70,
          caption: 'Çeyrek',
        ),
        _ShapeCardSpec(
          pairId: 'sym',
          glyph: _ShapeGlyph.symmetricButterfly,
          color: AppColors.purpleDark,
          scale: 0.70,
          caption: 'Simetrik',
        ),
      ];
      return _ShapeRound(
        prompt: 'Bütün, yarım, çeyrek ve simetrik şekli eşleştir.',
        speech:
            'Kesir modellerini ve simetrik kelebeği doğru adlarıyla eşleştir.',
        left: left,
        right: shuffleRight(rightRaw),
      );
    }

    // MAT.2.3.3 & MAT.2.3.4: Yönü veya büyüklüğü değişse de biçimsel özelliği değişmeyen şekiller
    const left = [
      _ShapeCardSpec(
        pairId: 'tri',
        glyph: _ShapeGlyph.triangle,
        color: AppColors.blueDark,
      ),
      _ShapeCardSpec(
        pairId: 'sq',
        glyph: _ShapeGlyph.square,
        color: AppColors.greenDark,
      ),
      _ShapeCardSpec(
        pairId: 'rect',
        glyph: _ShapeGlyph.rectangle,
        color: AppColors.orangeDark,
      ),
      _ShapeCardSpec(
        pairId: 'disc',
        glyph: _ShapeGlyph.filledDisc,
        color: AppColors.pinkDark,
      ),
    ];
    const rightRotated = [
      _ShapeCardSpec(
        pairId: 'tri',
        glyph: _ShapeGlyph.triangle,
        color: AppColors.purpleDark,
        rotation: math.pi, // Ters dönmüş üçgen yine üçgendir!
        scale: 0.85,
      ),
      _ShapeCardSpec(
        pairId: 'sq',
        glyph: _ShapeGlyph.square,
        color: AppColors.orange,
        rotation: math.pi / 4, // 45° dönmüş kare yine karedir!
        scale: 0.88,
      ),
      _ShapeCardSpec(
        pairId: 'rect',
        glyph: _ShapeGlyph.rectangle,
        color: AppColors.blue,
        rotation: math.pi / 2, // Dik duran dikdörtgen yine dikdörtgendir!
        scale: 0.88,
      ),
      _ShapeCardSpec(
        pairId: 'disc',
        glyph: _ShapeGlyph.filledDisc,
        color: AppColors.green,
        scale: 0.82,
        caption: 'Daire',
      ),
    ];
    return _ShapeRound(
      prompt: 'Yönü veya boyutu değişse de aynı olan şekilleri eşleştir.',
      speech:
          'Dönmüş ya da küçülmüş olsa bile aynı türdeki şekilleri eşleştir.',
      left: left,
      right: shuffleRight(rightRotated),
    );
  }

  void _onLeftTap(int index) {
    if (_matchedLeftToRight.containsKey(index)) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _selectedLeft = _selectedLeft == index ? null : index;
      _lastFeedbackGood = null;
    });
    _tryMatch();
  }

  void _onRightTap(int index) {
    if (_matchedLeftToRight.containsValue(index)) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _selectedRight = _selectedRight == index ? null : index;
      _lastFeedbackGood = null;
    });
    _tryMatch();
  }

  Future<void> _tryMatch() async {
    final l = _selectedLeft;
    final r = _selectedRight;
    if (l == null || r == null) return;

    final leftSpec = _round.left[l];
    final rightSpec = _round.right[r];

    if (leftSpec.pairId == rightSpec.pairId) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakenPairs.contains(leftSpec.pairId)) {
        _cleanMatches++;
      }
      setState(() {
        _matchedLeftToRight[l] = r;
        _selectedLeft = null;
        _selectedRight = null;
        _lastFeedbackGood = true;
        _feedbackText = 'Harika eşleşme!';
      });

      if (_matchedLeftToRight.length == _round.left.length) {
        DeviceService.instance.speak('Tebrikler, hepsini eşleştirdin!');
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        if (!mounted) return;

        if (_roundIndex < _totalRounds) {
          setState(() {
            _roundIndex++;
            _matchedLeftToRight.clear();
            _mistakenPairs.clear();
            _lastFeedbackGood = null;
            _feedbackText = '';
            _round = _buildRound(_roundIndex);
          });
          DeviceService.instance.speak(_round.speech);
        } else {
          await _finishGame();
        }
      }
    } else {
      _mistakenPairs.add(leftSpec.pairId);
      DeviceService.instance.feedbackWrong();
      setState(() {
        _selectedLeft = null;
        _selectedRight = null;
        _lastFeedbackGood = false;
        _feedbackText = 'Kenar ve köşe özelliklerine dikkat edelim!';
      });
    }
  }

  Future<void> _finishGame() async {
    const totalPairs = _totalRounds * 4;
    final ratio = _cleanMatches / totalPairs;
    final stars = ratio >= 0.8 ? 3 : (ratio >= 0.5 ? 2 : 1);
    final codes = <String>[
      if (widget.focusOutcomeCode != null) widget.focusOutcomeCode!,
      ...widget.game.outcomeCodesFor(_grade),
    ];

    final updated = await DatabaseHelper.instance.recordGameResult(
      gameId: widget.game.id,
      correct: _cleanMatches,
      total: totalPairs,
      earnedStars: stars,
      outcomeCodes: codes,
    );
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          profile: updated ?? widget.profile,
          gameTitle: widget.game.title,
          correctCount: _cleanMatches,
          totalCount: totalPairs,
          earnedStars: stars,
          outcomeCodes: codes.toSet().toList(),
          onReplay: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ShapeMatchGameScreen(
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
              PromptCard(text: _round.prompt),
              const SizedBox(height: 8),

              // İki Sütunlu Şekil Eşleştirme Alanı + Ortadaki Çizgiler
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final count = _round.left.length;
                      const gapY = 10.0;
                      final cardH =
                          ((constraints.maxHeight - gapY * (count - 1)) / count)
                              .clamp(62.0, 92.0);
                      final totalH = cardH * count + gapY * (count - 1);

                      return Center(
                        child: SizedBox(
                          height: totalH,
                          child: Row(
                            children: [
                              // Sol sütun
                              SizedBox(
                                width: 108,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (var i = 0; i < count; i++)
                                      _ShapeTile(
                                        height: cardH,
                                        spec: _round.left[i],
                                        selected: _selectedLeft == i,
                                        matched:
                                            _matchedLeftToRight.containsKey(i),
                                        onTap: () => _onLeftTap(i),
                                      ),
                                  ],
                                ),
                              ),

                              // Orta bağlantı noktaları ve eşleşme çizgileri
                              Expanded(
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: _MatchLinesPainter(
                                    itemCount: count,
                                    cardHeight: cardH,
                                    gapY: gapY,
                                    matches: _matchedLeftToRight,
                                    selectedLeft: _selectedLeft,
                                    selectedRight: _selectedRight,
                                    leftSpecs: _round.left,
                                  ),
                                ),
                              ),

                              // Sağ sütun
                              SizedBox(
                                width: 108,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (var i = 0; i < count; i++)
                                      _ShapeTile(
                                        height: cardH,
                                        spec: _round.right[i],
                                        selected: _selectedRight == i,
                                        matched: _matchedLeftToRight
                                            .containsValue(i),
                                        onTap: () => _onRightTap(i),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              if (_lastFeedbackGood != null)
                FeedbackBanner(
                  isCorrect: _lastFeedbackGood!,
                  text: _feedbackText,
                ),

              MascotHint(
                character: _character,
                cheer: _lastFeedbackGood == true,
                text: _matchedLeftToRight.isEmpty
                    ? 'Soldan bir şekle, sonra sağdaki eşine dokun!'
                    : 'Harika yapıyorsun!',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShapeTile extends StatelessWidget {
  const _ShapeTile({
    required this.height,
    required this.spec,
    required this.selected,
    required this.matched,
    required this.onTap,
  });

  final double height;
  final _ShapeCardSpec spec;
  final bool selected;
  final bool matched;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = matched
        ? AppColors.pastelOf(AppColors.green)
        : (selected ? AppColors.pastelOf(AppColors.orange) : Colors.white);
    final border = matched
        ? AppColors.greenDark
        : (selected ? AppColors.orange : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x18384052), offset: Offset(0, 4)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: spec.caption != null ? height * 0.50 : height * 0.64,
                  height: spec.caption != null ? height * 0.50 : height * 0.64,
                  child: CustomPaint(
                    painter: _GlyphPainter(spec: spec),
                  ),
                ),
                if (spec.caption != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    spec.caption!,
                    style: AppTheme.font(size: 12.5, weight: FontWeight.w700),
                  ),
                ],
              ],
            ),
            if (matched || selected)
              Positioned(
                top: 4,
                right: 5,
                child: Icon(
                  matched
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_checked_rounded,
                  size: 17,
                  color: matched ? AppColors.greenDark : AppColors.orangeDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatchLinesPainter extends CustomPainter {
  const _MatchLinesPainter({
    required this.itemCount,
    required this.cardHeight,
    required this.gapY,
    required this.matches,
    required this.selectedLeft,
    required this.selectedRight,
    required this.leftSpecs,
  });

  final int itemCount;
  final double cardHeight;
  final double gapY;
  final Map<int, int> matches;
  final int? selectedLeft;
  final int? selectedRight;
  final List<_ShapeCardSpec> leftSpecs;

  double _centerY(int idx) => idx * (cardHeight + gapY) + cardHeight / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const leftX = 12.0;
    final rightX = size.width - 12.0;

    // Eşleşme eğrileri
    for (final entry in matches.entries) {
      final y1 = _centerY(entry.key);
      final y2 = _centerY(entry.value);
      final lineColor = leftSpecs[entry.key].color;
      final path = Path()
        ..moveTo(leftX, y1)
        ..cubicTo(
          size.width * 0.45,
          y1,
          size.width * 0.55,
          y2,
          rightX,
          y2,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Sol ve sağ bağlantı noktaları
    for (var i = 0; i < itemCount; i++) {
      final y = _centerY(i);
      final leftDone = matches.containsKey(i);
      final rightDone = matches.containsValue(i);

      canvas.drawCircle(
        Offset(leftX, y),
        6,
        Paint()
          ..color = leftDone
              ? AppColors.greenDark
              : (selectedLeft == i ? AppColors.orange : AppColors.locked),
      );
      canvas.drawCircle(
        Offset(rightX, y),
        6,
        Paint()
          ..color = rightDone
              ? AppColors.greenDark
              : (selectedRight == i ? AppColors.orange : AppColors.locked),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MatchLinesPainter old) => true;
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({required this.spec});

  final _ShapeCardSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = (size.shortestSide / 2) * spec.scale;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (spec.rotation != 0) canvas.rotate(spec.rotation);

    final fill = Paint()..color = spec.color;
    final stroke = Paint()
      ..color = AppColors.shadowOf(spec.color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    switch (spec.glyph) {
      case _ShapeGlyph.triangle:
        final p = Path()
          ..moveTo(0, -r * 0.92)
          ..lineTo(r * 0.92, r * 0.80)
          ..lineTo(-r * 0.92, r * 0.80)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);

      case _ShapeGlyph.square:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: r * 1.55, height: r * 1.55),
          const Radius.circular(5),
        );
        canvas.drawRRect(rect, fill);
        canvas.drawRRect(rect, stroke);

      case _ShapeGlyph.rectangle:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: r * 1.85, height: r * 1.12),
          const Radius.circular(5),
        );
        canvas.drawRRect(rect, fill);
        canvas.drawRRect(rect, stroke);

      case _ShapeGlyph.circleRing:
        // Çember: İçi boş halka
        canvas.drawCircle(
          Offset.zero,
          r * 0.78,
          Paint()
            ..color = spec.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.34,
        );

      case _ShapeGlyph.filledDisc:
        // Daire: İçi dolu yuvarlak
        canvas.drawCircle(Offset.zero, r * 0.82, fill);
        canvas.drawCircle(Offset.zero, r * 0.82, stroke);

      case _ShapeGlyph.cube3d:
        final s = r * 1.05;
        final off = r * 0.36;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.4, off * 0.4),
          width: s,
          height: s,
        );
        final top = Path()
          ..moveTo(front.left, front.top)
          ..lineTo(front.left + off, front.top - off)
          ..lineTo(front.right + off, front.top - off)
          ..lineTo(front.right, front.top)
          ..close();
        final side = Path()
          ..moveTo(front.right, front.top)
          ..lineTo(front.right + off, front.top - off)
          ..lineTo(front.right + off, front.bottom - off)
          ..lineTo(front.right, front.bottom)
          ..close();
        canvas.drawPath(top, Paint()..color = AppColors.pastelOf(spec.color));
        canvas.drawPath(side, Paint()..color = AppColors.shadowOf(spec.color));
        canvas.drawRect(front, fill);
        canvas.drawRect(front, stroke);
        canvas.drawPath(top, stroke);
        canvas.drawPath(side, stroke);

      case _ShapeGlyph.prism3d:
        final w = r * 1.35;
        final h = r * 0.82;
        final off = r * 0.32;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.4, off * 0.35),
          width: w,
          height: h,
        );
        final top = Path()
          ..moveTo(front.left, front.top)
          ..lineTo(front.left + off, front.top - off)
          ..lineTo(front.right + off, front.top - off)
          ..lineTo(front.right, front.top)
          ..close();
        final side = Path()
          ..moveTo(front.right, front.top)
          ..lineTo(front.right + off, front.top - off)
          ..lineTo(front.right + off, front.bottom - off)
          ..lineTo(front.right, front.bottom)
          ..close();
        canvas.drawPath(top, Paint()..color = AppColors.pastelOf(spec.color));
        canvas.drawPath(side, Paint()..color = AppColors.shadowOf(spec.color));
        canvas.drawRect(front, fill);
        canvas.drawRect(front, stroke);
        canvas.drawPath(top, stroke);
        canvas.drawPath(side, stroke);

      case _ShapeGlyph.cylinder3d:
        final w = r * 1.2;
        final h = r * 1.15;
        final body =
            Rect.fromCenter(center: Offset(0, r * 0.1), width: w, height: h);
        canvas.drawRect(body, fill);
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, body.bottom), width: w, height: r * 0.42),
          fill,
        );
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, body.top), width: w, height: r * 0.42),
          Paint()..color = AppColors.pastelOf(spec.color),
        );
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, body.top), width: w, height: r * 0.42),
          stroke,
        );

      case _ShapeGlyph.sphere3d:
        canvas.drawCircle(Offset.zero, r * 0.84, fill);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-r * 0.26, -r * 0.26),
            width: r * 0.44,
            height: r * 0.30,
          ),
          Paint()..color = Colors.white.withAlpha(170),
        );
        canvas.drawArc(
          Rect.fromCenter(
              center: Offset.zero, width: r * 1.66, height: r * 0.62),
          0,
          math.pi,
          false,
          stroke,
        );

      case _ShapeGlyph.fractionWhole:
        canvas.drawCircle(Offset.zero, r * 0.82, fill);
        canvas.drawCircle(Offset.zero, r * 0.82, stroke);

      case _ShapeGlyph.fractionHalf:
        final rect = Rect.fromCircle(center: Offset.zero, radius: r * 0.82);
        canvas.drawCircle(
          Offset.zero,
          r * 0.82,
          Paint()..color = AppColors.cream,
        );
        canvas.drawArc(rect, -math.pi / 2, math.pi, true, fill);
        canvas.drawCircle(Offset.zero, r * 0.82, stroke);
        canvas.drawLine(Offset(0, -r * 0.82), Offset(0, r * 0.82), stroke);

      case _ShapeGlyph.fractionQuarter:
        final rect = Rect.fromCircle(center: Offset.zero, radius: r * 0.82);
        canvas.drawCircle(
          Offset.zero,
          r * 0.82,
          Paint()..color = AppColors.cream,
        );
        canvas.drawArc(rect, -math.pi / 2, math.pi / 2, true, fill);
        canvas.drawCircle(Offset.zero, r * 0.82, stroke);
        canvas.drawLine(Offset(0, -r * 0.82), Offset(0, r * 0.82), stroke);
        canvas.drawLine(Offset(-r * 0.82, 0), Offset(r * 0.82, 0), stroke);

      case _ShapeGlyph.symmetricButterfly:
        // Simetrik kelebek + ortada kesikli simetri doğrusu
        for (final dir in const [-1.0, 1.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(dir * r * 0.44, -r * 0.25),
              width: r * 0.78,
              height: r * 0.66,
            ),
            fill,
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(dir * r * 0.36, r * 0.32),
              width: r * 0.62,
              height: r * 0.54,
            ),
            Paint()..color = AppColors.pastelOf(spec.color),
          );
        }
        final axis = Paint()
          ..color = AppColors.text
          ..strokeWidth = 2.2;
        for (var y = -r * 0.85; y < r * 0.85; y += r * 0.32) {
          canvas.drawLine(Offset(0, y), Offset(0, y + r * 0.18), axis);
        }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) => old.spec != spec;
}