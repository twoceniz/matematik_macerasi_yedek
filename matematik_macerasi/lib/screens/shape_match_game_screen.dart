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

/// Sol sütundaki günlük yaşam nesneleri ve sağ sütundaki basit şekil/cisimler.
enum _CardArt {
  // 1. Sınıf – Günlük Nesneler
  objRoof, // Çatı
  objWindow, // Pencere
  objDoor, // Kapı
  objWheel, // Tekerlek
  objWallClock, // Duvar saati
  objTrafficSign, // Üçgen trafik levhası

  // 1. Sınıf – İki Boyutlu Geometrik Şekiller
  shapeTriangle, // Üçgen
  shapeSquare, // Kare
  shapeRectangle, // Dikdörtgen
  shapeCircle, // Daire

  // 2. Sınıf – Günlük Nesneler
  objTinCan, // Konserve kutusu
  objSoccerBall, // Futbol topu
  objDice, // Zar
  objIceCreamCone, // Dondurma külahı
  objGiftBox, // Dikdörtgen hediye kutusu

  // 2. Sınıf – Geometrik Cisimler
  solidCylinder, // Silindir
  solidSphere, // Küre
  solidCube, // Küp
  solidCone, // Koni
  solidRectPrism, // Dikdörtgenler prizması
}

class _MatchCardItem {
  const _MatchCardItem({
    required this.matchKey,
    required this.art,
    required this.label,
    required this.accentColor,
  });

  /// Sol nesne ile sağ şekil/cismi bağlayan eşleşme anahtarı
  final String matchKey;
  final _CardArt art;
  final String label;
  final Color accentColor;
}

class _MatchPairDef {
  const _MatchPairDef({
    required this.leftObject,
    required this.rightTarget,
  });

  final _MatchCardItem leftObject;
  final _MatchCardItem rightTarget;
}

class _ShapeRound {
  const _ShapeRound({
    required this.left,
    required this.right,
  });

  final List<_MatchCardItem> left;
  final List<_MatchCardItem> right;
}

/// 8. EKRAN: ŞEKİL EŞLEŞTİRME OYUNU
///
/// Amaç: Günlük hayattaki nesneler ile geometrik şekilleri (1. sınıf) ve
/// geometrik cisimleri (2. sınıf) ok sürükleyerek ilişkilendirmek.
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
  static const int _itemsPerRound = 3;
  static const double _cardWidth = 126.0;
  static const double _gapY = 14.0;

  final math.Random _rng = math.Random();

  late List<_ShapeRound> _rounds;
  int _roundIndex = 1;
  int _cleanMatches = 0;
  final Set<int> _mistakenLeftIndices = {};

  // Canlı ok sürükleme durumu
  int? _draggingLeft;
  Offset? _dragPos;
  int? _hoveredRight;

  /// Sol kart indeksi -> Eşleştiği sağ kart indeksi
  final Map<int, int> _matchedLeftToRight = {};
  bool? _lastFeedbackGood;
  String _feedbackText = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';
  _ShapeRound get _round => _rounds[_roundIndex - 1];

  // ===========================================================================
  // 1. SINIF HAVUZU (Günlük Nesneler -> İki Boyutlu Şekiller)
  // ===========================================================================
  static const _targetTriangle = _MatchCardItem(
    matchKey: 'triangle',
    art: _CardArt.shapeTriangle,
    label: 'Üçgen',
    accentColor: AppColors.purpleDark,
  );
  static const _targetSquare = _MatchCardItem(
    matchKey: 'square',
    art: _CardArt.shapeSquare,
    label: 'Kare',
    accentColor: AppColors.greenDark,
  );
  static const _targetRectangle = _MatchCardItem(
    matchKey: 'rectangle',
    art: _CardArt.shapeRectangle,
    label: 'Dikdörtgen',
    accentColor: AppColors.blueDark,
  );
  static const _targetCircle = _MatchCardItem(
    matchKey: 'circle',
    art: _CardArt.shapeCircle,
    label: 'Daire',
    accentColor: AppColors.pinkDark,
  );

  static const _pairRoof = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'triangle',
      art: _CardArt.objRoof,
      label: 'Çatı',
      accentColor: AppColors.orangeDark,
    ),
    rightTarget: _targetTriangle,
  );
  static const _pairWindow = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'square',
      art: _CardArt.objWindow,
      label: 'Pencere',
      accentColor: AppColors.blueDark,
    ),
    rightTarget: _targetSquare,
  );
  static const _pairDoor = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'rectangle',
      art: _CardArt.objDoor,
      label: 'Kapı',
      accentColor: AppColors.woodDark,
    ),
    rightTarget: _targetRectangle,
  );
  static const _pairWheel = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'circle',
      art: _CardArt.objWheel,
      label: 'Tekerlek',
      accentColor: AppColors.text,
    ),
    rightTarget: _targetCircle,
  );
  static const _pairClock = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'circle',
      art: _CardArt.objWallClock,
      label: 'Duvar Saati',
      accentColor: AppColors.orange,
    ),
    rightTarget: _targetCircle,
  );
  static const _pairTrafficSign = _MatchPairDef(
    leftObject: _MatchCardItem(
      matchKey: 'triangle',
      art: _CardArt.objTrafficSign,
      label: 'Trafik Levhası',
      accentColor: AppColors.pinkDark,
    ),
    rightTarget: _targetTriangle,
  );

  // ===========================================================================
  // 2. SINIF HAVUZU (Günlük Nesneler -> Geometrik Cisimler)
  // ===========================================================================
  static const _grade2Pool = <_MatchPairDef>[
    _MatchPairDef(
      leftObject: _MatchCardItem(
        matchKey: 'cylinder',
        art: _CardArt.objTinCan,
        label: 'Konserve Kutusu',
        accentColor: AppColors.orangeDark,
      ),
      rightTarget: _MatchCardItem(
        matchKey: 'cylinder',
        art: _CardArt.solidCylinder,
        label: 'Silindir',
        accentColor: AppColors.orange,
      ),
    ),
    _MatchPairDef(
      leftObject: _MatchCardItem(
        matchKey: 'sphere',
        art: _CardArt.objSoccerBall,
        label: 'Futbol Topu',
        accentColor: AppColors.blueDark,
      ),
      rightTarget: _MatchCardItem(
        matchKey: 'sphere',
        art: _CardArt.solidSphere,
        label: 'Küre',
        accentColor: AppColors.pinkDark,
      ),
    ),
    _MatchPairDef(
      leftObject: _MatchCardItem(
        matchKey: 'cube',
        art: _CardArt.objDice,
        label: 'Zar',
        accentColor: AppColors.purpleDark,
      ),
      rightTarget: _MatchCardItem(
        matchKey: 'cube',
        art: _CardArt.solidCube,
        label: 'Küp',
        accentColor: AppColors.blueDark,
      ),
    ),
    _MatchPairDef(
      leftObject: _MatchCardItem(
        matchKey: 'cone',
        art: _CardArt.objIceCreamCone,
        label: 'Dondurma Külahı',
        accentColor: AppColors.woodDark,
      ),
      rightTarget: _MatchCardItem(
        matchKey: 'cone',
        art: _CardArt.solidCone,
        label: 'Koni',
        accentColor: AppColors.purpleDark,
      ),
    ),
    _MatchPairDef(
      leftObject: _MatchCardItem(
        matchKey: 'rect_prism',
        art: _CardArt.objGiftBox,
        label: 'Hediye Kutusu',
        accentColor: AppColors.pinkDark,
      ),
      rightTarget: _MatchCardItem(
        matchKey: 'rect_prism',
        art: _CardArt.solidRectPrism,
        label: 'Dikdörtgenler\nPrizması',
        accentColor: AppColors.greenDark,
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _rounds = _buildRounds();
  }

  /// Sol ve sağ sütunları karışık sırada oluşturur (aynı satırda karşılıklı gelmemesine özen gösterir).
  _ShapeRound _makeShuffledRound(List<_MatchPairDef> pairs) {
    final shuffledPairs = List<_MatchPairDef>.from(pairs)..shuffle(_rng);
    final left = shuffledPairs.map((p) => p.leftObject).toList();
    final right = shuffledPairs.map((p) => p.rightTarget).toList()
      ..shuffle(_rng);

    var sameRowCount = 0;
    for (var i = 0; i < left.length; i++) {
      if (left[i].matchKey == right[i].matchKey) sameRowCount++;
    }
    if (sameRowCount == left.length && right.length > 1) {
      final first = right.removeAt(0);
      right.add(first);
    }
    return _ShapeRound(left: left, right: right);
  }

  List<_ShapeRound> _buildRounds() {
    if (_grade == 1) {
      // 6 günlük nesnenin tamamı 3 turda gösterilir ve her ekranda 3 farklı şekil yer alır:
      // 1. Tur: Çatı (Üçgen), Pencere (Kare), Tekerlek (Daire)
      // 2. Tur: Trafik Levhası (Üçgen), Kapı (Dikdörtgen), Duvar Saati (Daire)
      // 3. Tur: Karışık pekiştirme (Kare + Dikdörtgen + Üçgen/Daire)
      final thirdTriOrCircle = _rng.nextBool()
          ? (_rng.nextBool() ? _pairRoof : _pairTrafficSign)
          : (_rng.nextBool() ? _pairWheel : _pairClock);
      return [
        _makeShuffledRound([_pairRoof, _pairWindow, _pairWheel]),
        _makeShuffledRound([_pairTrafficSign, _pairDoor, _pairClock]),
        _makeShuffledRound([_pairWindow, _pairDoor, thirdTriOrCircle]),
      ];
    }

    // 2. Sınıf: 5 günlük nesnenin tamamı 3 turda kapsanır (her ekranda 3 eşleştirme)
    final pool = List<_MatchPairDef>.from(_grade2Pool)..shuffle(_rng);
    final round1 = pool.sublist(0, 3);
    final remaining = pool.sublist(3); // kalan 2 nesne
    final extraForRound2 =
        (List<_MatchPairDef>.from(round1)..shuffle(_rng)).first;
    final round2 = [...remaining, extraForRound2];
    final round3 =
        (List<_MatchPairDef>.from(_grade2Pool)..shuffle(_rng)).sublist(0, 3);

    return [
      _makeShuffledRound(round1),
      _makeShuffledRound(round2),
      _makeShuffledRound(round3),
    ];
  }

  // ---------------------------------------------------------------------------
  // GENİŞ DOKUNMA VE OK SÜRÜKLEME HESAPLARI
  // ---------------------------------------------------------------------------
  int? _hitLeftIndex(Offset pos, double cardH, int count) {
    if (pos.dx < -10 || pos.dx > _cardWidth + 42) return null;
    for (var i = 0; i < count; i++) {
      final top = i * (cardH + _gapY) - 8;
      final bottom = top + cardH + 16;
      if (pos.dy >= top && pos.dy <= bottom) {
        if (_matchedLeftToRight.containsKey(i)) return null;
        return i;
      }
    }
    return null;
  }

  int? _hitRightIndex(Offset pos, double boardW, double cardH, int count) {
    if (pos.dx < boardW - _cardWidth - 44 || pos.dx > boardW + 14) return null;
    for (var i = 0; i < count; i++) {
      final top = i * (cardH + _gapY) - 8;
      final bottom = top + cardH + 16;
      if (pos.dy >= top && pos.dy <= bottom) {
        if (_matchedLeftToRight.containsValue(i)) return null;
        return i;
      }
    }
    return null;
  }

  void _handlePanStart(DragStartDetails d, double cardH, int count) {
    final idx = _hitLeftIndex(d.localPosition, cardH, count);
    if (idx == null) return;
    DeviceService.instance.vibrateTap();
    setState(() {
      _draggingLeft = idx;
      _dragPos = d.localPosition;
      _hoveredRight = null;
      _lastFeedbackGood = null;
    });
  }

  void _handlePanUpdate(
    DragUpdateDetails d,
    double boardW,
    double cardH,
    int count,
  ) {
    if (_draggingLeft == null) return;
    final hover = _hitRightIndex(d.localPosition, boardW, cardH, count);
    if (hover != _hoveredRight && hover != null) {
      DeviceService.instance.vibrateTap();
    }
    setState(() {
      _dragPos = d.localPosition;
      _hoveredRight = hover;
    });
  }

  Future<void> _handlePanEnd() async {
    final l = _draggingLeft;
    final r = _hoveredRight;

    if (l == null) return;
    if (r == null) {
      setState(() {
        _draggingLeft = null;
        _dragPos = null;
        _hoveredRight = null;
      });
      return;
    }

    final leftItem = _round.left[l];
    final rightItem = _round.right[r];

    if (leftItem.matchKey == rightItem.matchKey) {
      DeviceService.instance.vibrateShake();
      DeviceService.instance.feedbackCorrect();
      if (!_mistakenLeftIndices.contains(l)) {
        _cleanMatches++;
      }
      setState(() {
        _matchedLeftToRight[l] = r;
        _draggingLeft = null;
        _dragPos = null;
        _hoveredRight = null;
        _lastFeedbackGood = true;
        _feedbackText = 'Harika! Doğru eşleştirdin!';
      });

      if (_matchedLeftToRight.length == _round.left.length) {
        await Future<void>.delayed(const Duration(milliseconds: 1000));
        if (!mounted) return;

        if (_roundIndex < _totalRounds) {
          setState(() {
            _roundIndex++;
            _matchedLeftToRight.clear();
            _mistakenLeftIndices.clear();
            _lastFeedbackGood = null;
            _feedbackText = '';
          });
        } else {
          await _finishGame();
        }
      }
    } else {
      _mistakenLeftIndices.add(l);
      DeviceService.instance.feedbackWrong();
      setState(() {
        _draggingLeft = null;
        _dragPos = null;
        _hoveredRight = null;
        _lastFeedbackGood = false;
        _feedbackText = 'Tekrar deneyelim!';
      });
    }
  }

  void _handlePanCancel() {
    if (_draggingLeft == null) return;
    setState(() {
      _draggingLeft = null;
      _dragPos = null;
      _hoveredRight = null;
    });
  }

  Future<void> _finishGame() async {
    const totalPairs = _totalRounds * _itemsPerRound;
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
    final promptText = _grade == 1
        ? 'Nesneleri şekillerle eşleştir.'
        : 'Nesneleri cisimlerle eşleştir.';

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
              const SizedBox(height: 8),
              PromptCard(text: promptText),
              const SizedBox(height: 10),

              // Az Sayıda (3'lü) Büyük Eşleştirme Alanı
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final count = _round.left.length;
                      final boardW = constraints.maxWidth;
                      final cardH =
                          ((constraints.maxHeight - _gapY * (count - 1)) /
                                  count)
                              .clamp(90.0, 124.0);
                      final totalH = cardH * count + _gapY * (count - 1);

                      return Center(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (d) => _handlePanStart(d, cardH, count),
                          onPanUpdate: (d) =>
                              _handlePanUpdate(d, boardW, cardH, count),
                          onPanEnd: (_) => _handlePanEnd(),
                          onPanCancel: _handlePanCancel,
                          child: SizedBox(
                            width: boardW,
                            height: totalH,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Sol Sütun: Gerçek Hayattan Nesneler
                                    SizedBox(
                                      width: _cardWidth,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          for (var i = 0; i < count; i++)
                                            _MatchTile(
                                              height: cardH,
                                              item: _round.left[i],
                                              highlighted: _draggingLeft == i,
                                              matched: _matchedLeftToRight
                                                  .containsKey(i),
                                            ),
                                        ],
                                      ),
                                    ),

                                    // Sağ Sütun: Basit Geometrik Şekil/Cisim + İsim
                                    SizedBox(
                                      width: _cardWidth,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          for (var i = 0; i < count; i++)
                                            _MatchTile(
                                              height: cardH,
                                              item: _round.right[i],
                                              highlighted: _hoveredRight == i,
                                              matched: _matchedLeftToRight
                                                  .containsValue(i),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // Bağlantı Noktaları, Sabitlenen Oklar ve Sürüklenen Canlı Ok
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _ArrowBoardPainter(
                                        itemCount: count,
                                        cardWidth: _cardWidth,
                                        cardHeight: cardH,
                                        gapY: _gapY,
                                        matches: _matchedLeftToRight,
                                        draggingLeft: _draggingLeft,
                                        dragPos: _dragPos,
                                        hoveredRight: _hoveredRight,
                                        leftItems: _round.left,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                text: _draggingLeft != null
                    ? 'Oku doğru şeklin üzerine bırak!'
                    : (_matchedLeftToRight.isEmpty
                        ? 'Nesneden doğru şekle ok sürükle!'
                        : 'Harika gidiyorsun!'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.height,
    required this.item,
    required this.highlighted,
    required this.matched,
  });

  final double height;
  final _MatchCardItem item;
  final bool highlighted;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final bg = matched
        ? AppColors.pastelOf(AppColors.green)
        : (highlighted ? AppColors.pastelOf(AppColors.orange) : Colors.white);
    final border = matched
        ? AppColors.greenDark
        : (highlighted ? AppColors.orange : Colors.white);

    final artSize = (height * 0.56).clamp(46.0, 68.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border, width: 3.5),
        boxShadow: const [
          BoxShadow(color: Color(0x1A384052), offset: Offset(0, 4)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: artSize,
                height: artSize,
                child: CustomPaint(painter: _ObjectAndShapePainter(item: item)),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.font(
                  size: item.label.contains('\n') ? 11.5 : 13.5,
                  weight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ],
          ),
          if (matched || highlighted)
            Positioned(
              top: 0,
              right: 0,
              child: Icon(
                matched ? Icons.check_circle_rounded : Icons.ads_click_rounded,
                size: 18,
                color: matched ? AppColors.greenDark : AppColors.orangeDark,
              ),
            ),
        ],
      ),
    );
  }
}

class _ArrowBoardPainter extends CustomPainter {
  const _ArrowBoardPainter({
    required this.itemCount,
    required this.cardWidth,
    required this.cardHeight,
    required this.gapY,
    required this.matches,
    required this.draggingLeft,
    required this.dragPos,
    required this.hoveredRight,
    required this.leftItems,
  });

  final int itemCount;
  final double cardWidth;
  final double cardHeight;
  final double gapY;
  final Map<int, int> matches;
  final int? draggingLeft;
  final Offset? dragPos;
  final int? hoveredRight;
  final List<_MatchCardItem> leftItems;

  double _centerY(int idx) => idx * (cardHeight + gapY) + cardHeight / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final leftDotX = cardWidth + 10.0;
    final rightDotX = size.width - cardWidth - 10.0;

    for (var i = 0; i < itemCount; i++) {
      final y = _centerY(i);
      final leftDone = matches.containsKey(i);
      final rightDone = matches.containsValue(i);

      canvas.drawCircle(
        Offset(leftDotX, y),
        7.5,
        Paint()
          ..color = leftDone
              ? AppColors.greenDark
              : (draggingLeft == i ? AppColors.orange : AppColors.woodDark),
      );
      canvas.drawCircle(
        Offset(leftDotX, y),
        3.2,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        Offset(rightDotX, y),
        7.5,
        Paint()
          ..color = rightDone
              ? AppColors.greenDark
              : (hoveredRight == i ? AppColors.orange : AppColors.locked),
      );
    }

    // Doğru eşleşmelerde sabit kalan oklar
    for (final entry in matches.entries) {
      final start = Offset(leftDotX, _centerY(entry.key));
      final end = Offset(rightDotX - 3, _centerY(entry.value));
      _drawCurvedArrow(
        canvas,
        start,
        end,
        leftItems[entry.key].accentColor,
      );
    }

    // Parmakla sürüklenen canlı ok
    if (draggingLeft != null && dragPos != null) {
      final start = Offset(leftDotX, _centerY(draggingLeft!));
      final end = hoveredRight != null
          ? Offset(rightDotX - 3, _centerY(hoveredRight!))
          : dragPos!;
      _drawCurvedArrow(
        canvas,
        start,
        end,
        AppColors.orangeDark,
        strokeWidth: 5.2,
      );
    }
  }

  void _drawCurvedArrow(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    double strokeWidth = 4.6,
  }) {
    if ((end - start).distance < 8) return;

    final midX = (start.dx + end.dx) / 2;
    final c1 = Offset(midX, start.dy);
    final c2 = Offset(midX, end.dy);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    final tangentVec = (end - c2).distance > 2 ? (end - c2) : (end - start);
    final angle = math.atan2(tangentVec.dy, tangentVec.dx);
    const headLen = 14.5;
    const headAngle = 0.55;

    final p1 = end -
        Offset(
          headLen * math.cos(angle - headAngle),
          headLen * math.sin(angle - headAngle),
        );
    final p2 = end -
        Offset(
          headLen * math.cos(angle + headAngle),
          headLen * math.sin(angle + headAngle),
        );

    final headPath = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArrowBoardPainter old) => true;
}

/// Günlük yaşam nesnelerinin ve basit geometrik şekil/cisimlerin büyük, net çizimleri.
class _ObjectAndShapePainter extends CustomPainter {
  const _ObjectAndShapePainter({required this.item});

  final _MatchCardItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    canvas.save();
    canvas.translate(c.dx, c.dy);

    final fill = Paint()..color = item.accentColor;
    final stroke = Paint()
      ..color = AppColors.shadowOf(item.accentColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    switch (item.art) {
      // ==================== 1. SINIF GÜNLÜK NESNELER ====================
      case _CardArt.objRoof:
        // Evin üst duvar şeridi + kiremitli üçgen çatı + baca
        canvas.drawRect(
          Rect.fromLTRB(-r * 0.68, r * 0.36, r * 0.68, r * 0.72),
          Paint()..color = AppColors.cream,
        );
        canvas.drawRect(
          Rect.fromLTWH(r * 0.28, -r * 0.68, r * 0.24, r * 0.48),
          Paint()..color = AppColors.woodDark,
        );
        final roof = Path()
          ..moveTo(0, -r * 0.82)
          ..lineTo(r * 0.96, r * 0.40)
          ..lineTo(-r * 0.96, r * 0.40)
          ..close();
        canvas.drawPath(roof, Paint()..color = const Color(0xFFE56B4E));
        canvas.drawPath(
          roof,
          Paint()
            ..color = AppColors.woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );

      case _CardArt.objWindow:
        // Kare ahşap çerçeveli dört bölmeli pencere
        final outer = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.62,
            height: r * 1.62,
          ),
          const Radius.circular(5),
        );
        canvas.drawRRect(outer, Paint()..color = AppColors.wood);
        final glass = Rect.fromCenter(
          center: Offset.zero,
          width: r * 1.32,
          height: r * 1.32,
        );
        canvas.drawRect(glass, Paint()..color = AppColors.sky);
        final bar = Paint()
          ..color = AppColors.woodDark
          ..strokeWidth = 3.2;
        canvas.drawRect(
          glass,
          Paint()
            ..color = AppColors.woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        canvas.drawLine(Offset(0, glass.top), Offset(0, glass.bottom), bar);
        canvas.drawLine(Offset(glass.left, 0), Offset(glass.right, 0), bar);

      case _CardArt.objDoor:
        // Dikdörtgen ahşap kapı + iç paneller + kapı kolu
        final door = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.12,
            height: r * 1.84,
          ),
          const Radius.circular(5),
        );
        canvas.drawRRect(door, Paint()..color = AppColors.wood);
        canvas.drawRRect(
          door,
          Paint()
            ..color = AppColors.woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        final panelPaint = Paint()
          ..color = AppColors.woodDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        canvas.drawRect(
          Rect.fromLTRB(-r * 0.34, -r * 0.68, r * 0.34, -r * 0.10),
          panelPaint,
        );
        canvas.drawRect(
          Rect.fromLTRB(-r * 0.34, r * 0.12, r * 0.34, r * 0.68),
          panelPaint,
        );
        canvas.drawCircle(
          Offset(r * 0.34, 0),
          r * 0.11,
          Paint()..color = AppColors.star,
        );

      case _CardArt.objWheel:
        // Araba/bisiklet tekerleği (daire biçimli)
        canvas.drawCircle(
          Offset.zero,
          r * 0.86,
          Paint()..color = AppColors.text,
        );
        canvas.drawCircle(
          Offset.zero,
          r * 0.56,
          Paint()..color = const Color(0xFFD5DCE6),
        );
        final spoke = Paint()
          ..color = AppColors.textSoft
          ..strokeWidth = 2.2;
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawLine(
            Offset.zero,
            Offset(math.cos(a), math.sin(a)) * (r * 0.54),
            spoke,
          );
        }
        canvas.drawCircle(
          Offset.zero,
          r * 0.16,
          Paint()..color = AppColors.orange,
        );

      case _CardArt.objWallClock:
        // Yuvarlak duvar saati
        canvas.drawCircle(
          Offset.zero,
          r * 0.86,
          Paint()..color = AppColors.orange,
        );
        canvas.drawCircle(
          Offset.zero,
          r * 0.70,
          Paint()..color = Colors.white,
        );
        for (var k = 0; k < 12; k++) {
          final a = -math.pi / 2 + k * math.pi / 6;
          canvas.drawCircle(
            Offset(math.cos(a), math.sin(a)) * (r * 0.56),
            k % 3 == 0 ? 2.4 : 1.3,
            Paint()..color = AppColors.text,
          );
        }
        // Akrep ve yelkovan
        canvas.drawLine(
          Offset.zero,
          Offset(r * 0.34, 0),
          Paint()
            ..color = AppColors.text
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          Offset.zero,
          Offset(0, -r * 0.48),
          Paint()
            ..color = AppColors.pinkDark
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset.zero, 3, Paint()..color = AppColors.text);

      case _CardArt.objTrafficSign:
        // Üçgen biçiminde kırmızı çerçeveli trafik uyarı levhası
        final outerTri = Path()
          ..moveTo(0, -r * 0.88)
          ..lineTo(r * 0.94, r * 0.76)
          ..lineTo(-r * 0.94, r * 0.76)
          ..close();
        canvas.drawPath(outerTri, Paint()..color = const Color(0xFFE64848));
        final innerTri = Path()
          ..moveTo(0, -r * 0.52)
          ..lineTo(r * 0.62, r * 0.56)
          ..lineTo(-r * 0.62, r * 0.56)
          ..close();
        canvas.drawPath(innerTri, Paint()..color = Colors.white);
        // Ünlem işareti
        canvas.drawLine(
          Offset(0, -r * 0.16),
          Offset(0, r * 0.22),
          Paint()
            ..color = AppColors.text
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(0, r * 0.40),
          2.6,
          Paint()..color = AppColors.text,
        );

      // ==================== 1. SINIF BASİT ŞEKİLLER ====================
      case _CardArt.shapeTriangle:
        final p = Path()
          ..moveTo(0, -r * 0.86)
          ..lineTo(r * 0.88, r * 0.76)
          ..lineTo(-r * 0.88, r * 0.76)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);

      case _CardArt.shapeSquare:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.54,
            height: r * 1.54,
          ),
          const Radius.circular(5),
        );
        canvas.drawRRect(rect, fill);
        canvas.drawRRect(rect, stroke);

      case _CardArt.shapeRectangle:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.86,
            height: r * 1.12,
          ),
          const Radius.circular(5),
        );
        canvas.drawRRect(rect, fill);
        canvas.drawRRect(rect, stroke);

      case _CardArt.shapeCircle:
        canvas.drawCircle(Offset.zero, r * 0.82, fill);
        canvas.drawCircle(Offset.zero, r * 0.82, stroke);

      // ==================== 2. SINIF GÜNLÜK NESNELER ====================
      case _CardArt.objTinCan:
        // Silindir konserve kutusu (metal kapaklar + orta etiket)
        final w = r * 1.22;
        final h = r * 1.20;
        final body = Rect.fromCenter(
          center: Offset(0, r * 0.08),
          width: w,
          height: h,
        );
        canvas.drawRect(body, Paint()..color = const Color(0xFFBDC5D1));
        // Orta renkli etiket
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(0, r * 0.10),
            width: w,
            height: h * 0.56,
          ),
          Paint()..color = AppColors.orange,
        );
        canvas.drawCircle(
          Offset(0, r * 0.10),
          r * 0.18,
          Paint()..color = const Color(0xFFE64848),
        );
        // Alt ve üst metal kapaklar
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.bottom),
            width: w,
            height: r * 0.36,
          ),
          Paint()..color = const Color(0xFF9EA7B5),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.top),
            width: w,
            height: r * 0.36,
          ),
          Paint()..color = const Color(0xFFDDE3EC),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.top),
            width: w,
            height: r * 0.36,
          ),
          Paint()
            ..color = AppColors.textSoft
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );

      case _CardArt.objSoccerBall:
        // Küre futbol topu
        final rad = r * 0.84;
        canvas.drawCircle(Offset.zero, rad, Paint()..color = Colors.white);
        canvas.drawCircle(
          Offset.zero,
          rad,
          Paint()
            ..color = AppColors.text
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        // Merkez beşgen
        final pent = Path();
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          final pt = Offset(math.cos(a), math.sin(a)) * (rad * 0.34);
          i == 0 ? pent.moveTo(pt.dx, pt.dy) : pent.lineTo(pt.dx, pt.dy);
        }
        pent.close();
        canvas.drawPath(pent, Paint()..color = AppColors.text);
        final seam = Paint()
          ..color = AppColors.text
          ..strokeWidth = 2;
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          final inner = Offset(math.cos(a), math.sin(a)) * (rad * 0.32);
          final outer = Offset(math.cos(a), math.sin(a)) * (rad * 0.82);
          canvas.drawLine(inner, outer, seam);
          canvas.drawCircle(
            Offset(math.cos(a), math.sin(a)) * (rad * 0.78),
            rad * 0.14,
            Paint()..color = AppColors.text,
          );
        }

      case _CardArt.objDice:
        // 3 boyutlu küp zar + zar noktaları
        final s = r * 1.06;
        final off = r * 0.34;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.38, off * 0.38),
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
        final borderP = Paint()
          ..color = AppColors.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawPath(top, Paint()..color = const Color(0xFFF6F7FB));
        canvas.drawPath(side, Paint()..color = const Color(0xFFDCE1EC));
        canvas.drawRect(front, Paint()..color = Colors.white);
        canvas.drawPath(top, borderP);
        canvas.drawPath(side, borderP);
        canvas.drawRect(front, borderP);
        // Ön yüzde 3 nokta, üst yüzde 1 nokta
        final pip = Paint()..color = AppColors.text;
        for (final k in const [-0.28, 0.0, 0.28]) {
          canvas.drawCircle(
            front.center + Offset(k * s, k * s),
            r * 0.09,
            pip,
          );
        }
        canvas.drawCircle(
          Offset(front.center.dx + off * 0.5, front.top - off * 0.5),
          r * 0.08,
          Paint()..color = const Color(0xFFE64848),
        );

      case _CardArt.objIceCreamCone:
        // Waffle dokulu koni dondurma külahı
        final conePath = Path()
          ..moveTo(0, r * 0.90)
          ..lineTo(r * 0.64, -r * 0.52)
          ..lineTo(-r * 0.64, -r * 0.52)
          ..close();
        canvas.drawPath(conePath, Paint()..color = AppColors.wood);
        canvas.save();
        canvas.clipPath(conePath);
        final waffle = Paint()
          ..color = AppColors.woodDark.withAlpha(150)
          ..strokeWidth = 1.6;
        for (var d = -r; d <= r; d += r * 0.34) {
          canvas.drawLine(
              Offset(d - r * 0.5, -r), Offset(d + r * 0.5, r), waffle);
          canvas.drawLine(
              Offset(d + r * 0.5, -r), Offset(d - r * 0.5, r), waffle);
        }
        canvas.restore();
        canvas.drawPath(
          conePath,
          Paint()
            ..color = AppColors.woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        // Külah ağız halkası
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -r * 0.52),
            width: r * 1.28,
            height: r * 0.32,
          ),
          Paint()..color = AppColors.woodLight,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -r * 0.52),
            width: r * 1.28,
            height: r * 0.32,
          ),
          Paint()
            ..color = AppColors.woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );

      case _CardArt.objGiftBox:
        // Dikdörtgen biçiminde kurdeleli hediye kutusu
        final w = r * 1.42;
        final h = r * 0.78;
        final off = r * 0.30;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.38, off * 0.42),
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
        final boxStroke = Paint()
          ..color = AppColors.pinkDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawPath(
            top, Paint()..color = AppColors.pastelOf(AppColors.pink));
        canvas.drawPath(side, Paint()..color = AppColors.pinkDark);
        canvas.drawRect(front, Paint()..color = AppColors.pink);
        canvas.drawPath(top, boxStroke);
        canvas.drawPath(side, boxStroke);
        canvas.drawRect(front, boxStroke);
        // Sarı kurdele şeridi + üst fiyonk
        final ribbon = Paint()
          ..color = AppColors.star
          ..strokeWidth = 5;
        canvas.drawLine(
          Offset(front.center.dx, front.top),
          Offset(front.center.dx, front.bottom),
          ribbon,
        );
        canvas.drawLine(
          Offset(front.center.dx, front.top),
          Offset(front.center.dx + off, front.top - off),
          ribbon,
        );
        final bowCenter = Offset(
          front.center.dx + off * 0.45,
          front.top - off * 0.65,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: bowCenter + Offset(-r * 0.16, -r * 0.06),
            width: r * 0.30,
            height: r * 0.18,
          ),
          Paint()..color = AppColors.starDark,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: bowCenter + Offset(r * 0.16, -r * 0.06),
            width: r * 0.30,
            height: r * 0.18,
          ),
          Paint()..color = AppColors.starDark,
        );

      // ==================== 2. SINIF GEOMETRİK CİSİMLER ====================
      case _CardArt.solidCylinder:
        final w = r * 1.18;
        final h = r * 1.14;
        final body = Rect.fromCenter(
          center: Offset(0, r * 0.10),
          width: w,
          height: h,
        );
        canvas.drawRect(body, fill);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.bottom),
            width: w,
            height: r * 0.38,
          ),
          fill,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.top),
            width: w,
            height: r * 0.38,
          ),
          Paint()..color = AppColors.pastelOf(item.accentColor),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, body.top),
            width: w,
            height: r * 0.38,
          ),
          stroke,
        );

      case _CardArt.solidSphere:
        canvas.drawCircle(Offset.zero, r * 0.82, fill);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-r * 0.26, -r * 0.26),
            width: r * 0.42,
            height: r * 0.28,
          ),
          Paint()..color = Colors.white.withAlpha(180),
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.62,
            height: r * 0.56,
          ),
          0,
          math.pi,
          false,
          stroke,
        );

      case _CardArt.solidCube:
        final s = r * 1.04;
        final off = r * 0.35;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.38, off * 0.38),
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
        canvas.drawPath(
            top, Paint()..color = AppColors.pastelOf(item.accentColor));
        canvas.drawPath(
            side, Paint()..color = AppColors.shadowOf(item.accentColor));
        canvas.drawRect(front, fill);
        canvas.drawRect(front, stroke);
        canvas.drawPath(top, stroke);
        canvas.drawPath(side, stroke);

      case _CardArt.solidCone:
        // Basit 3 boyutlu koni (elips taban + tepe noktası)
        final baseCenter = Offset(0, r * 0.56);
        final coneBody = Path()
          ..moveTo(0, -r * 0.84)
          ..lineTo(r * 0.72, baseCenter.dy)
          ..lineTo(-r * 0.72, baseCenter.dy)
          ..close();
        canvas.drawPath(coneBody, fill);
        canvas.drawOval(
          Rect.fromCenter(
            center: baseCenter,
            width: r * 1.44,
            height: r * 0.42,
          ),
          Paint()..color = AppColors.shadowOf(item.accentColor),
        );
        canvas.drawLine(
          Offset(0, -r * 0.84),
          Offset(r * 0.72, baseCenter.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(0, -r * 0.84),
          Offset(-r * 0.72, baseCenter.dy),
          stroke,
        );

      case _CardArt.solidRectPrism:
        final w = r * 1.42;
        final h = r * 0.78;
        final off = r * 0.30;
        final front = Rect.fromCenter(
          center: Offset(-off * 0.38, off * 0.38),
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
        canvas.drawPath(
            top, Paint()..color = AppColors.pastelOf(item.accentColor));
        canvas.drawPath(
            side, Paint()..color = AppColors.shadowOf(item.accentColor));
        canvas.drawRect(front, fill);
        canvas.drawRect(front, stroke);
        canvas.drawPath(top, stroke);
        canvas.drawPath(side, stroke);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ObjectAndShapePainter old) =>
      old.item.art != item.art || old.item.accentColor != item.accentColor;
}