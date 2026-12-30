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

class _QuizQuestion {
  const _QuizQuestion({
    required this.outcomeCode,
    required this.question,
    required this.speech,
    required this.options,
    required this.correctAnswer,
    this.visualClue,
  });

  final String outcomeCode;
  final String? visualClue;
  final String question;
  final String speech;
  final List<String> options;
  final String correctAnswer;
}

/// 9. EKRAN: SORU ÇÖZME / MİNİ TEST
///
/// 3 farklı görevde çalışır:
/// 1) Kazanım Testi (`focusOutcomeCode != null`): Seçilen MEB kazanımına özel 5 soru
/// 2) Tema Değerlendirmesi (`themeId != null`): Temadaki tüm kazanımlardan 8 soru
/// 3) Serbest Mini Test (`Oyunlar` sekmesi): Sınıfa uygun karma 10 soru
///
/// Tamamlandığında `isQuiz: true` ile `sqflite`'a kaydedilir ve ilgili kazanımlar tamamlanır!
class MiniQuizScreen extends StatefulWidget {
  const MiniQuizScreen({
    super.key,
    required this.profile,
    required this.game,
    this.focusOutcomeCode,
    this.themeId,
  });

  final UserProfile? profile;
  final GameInfo game;
  final String? focusOutcomeCode;
  final String? themeId;

  @override
  State<MiniQuizScreen> createState() => _MiniQuizScreenState();
}

class _MiniQuizScreenState extends State<MiniQuizScreen> {
  static const _cardColors = [
    AppColors.pink,
    AppColors.green,
    AppColors.blue,
    AppColors.purple,
  ];

  final math.Random _rng = math.Random();

  late final List<_QuizQuestion> _questions;
  int _index = 0;
  int _firstTryCorrect = 0;
  int _scorePoints = 0;
  bool _mistakeOnCurrent = false;
  final Set<String> _wrongOptions = {};
  bool? _isCorrect;
  String _feedback = '';

  int get _grade => widget.profile?.grade ?? 1;
  String get _character => widget.profile?.avatar ?? 'fox';
  _QuizQuestion get _q => _questions[_index];

  String get _quizTitle {
    if (widget.focusOutcomeCode != null) {
      return '${widget.focusOutcomeCode} Testi';
    }
    final theme = findThemeById(widget.themeId);
    if (theme != null) {
      return '${theme.order}. Tema Değerlendirmesi';
    }
    return widget.game.title;
  }

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestionSet();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(_q.speech);
    });
  }

  @override
  void dispose() {
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  List<_QuizQuestion> _buildQuestionSet() {
    if (widget.focusOutcomeCode != null) {
      return List<_QuizQuestion>.generate(
        5,
        (i) => _generateForOutcome(widget.focusOutcomeCode!, i),
      );
    }

    if (widget.themeId != null) {
      final outcomes = outcomesForTheme(widget.themeId!);
      if (outcomes.isNotEmpty) {
        final count = math.max(6, math.min(8, outcomes.length * 2));
        return List<_QuizQuestion>.generate(
          count,
          (i) => _generateForOutcome(outcomes[i % outcomes.length].code, i),
        );
      }
    }

    final gradeOutcomes = outcomesForGrade(_grade);
    final shuffled = List<MebOutcome>.from(gradeOutcomes)..shuffle(_rng);
    return List<_QuizQuestion>.generate(
      10,
      (i) => _generateForOutcome(shuffled[i % shuffled.length].code, i),
    );
  }

  List<String> _numericFour(int correct,
      {int min = 0, int max = 100, int step = 1}) {
    final set = <int>{correct};
    var d = 1;
    while (set.length < 4) {
      final c1 = correct + d * step;
      final c2 = correct - d * step;
      if (c1 <= max) set.add(c1);
      if (set.length < 4 && c2 >= min) set.add(c2);
      d++;
    }
    final list = set.map((e) => '$e').toList()..shuffle(_rng);
    return list;
  }

  List<String> _shuffledChoices(String correct, List<String> distractors) {
    final list = <String>[correct, ...distractors.take(3)]..shuffle(_rng);
    return list;
  }

  /// Her resmî MEB kazanım kodu (MAT.1.* ve MAT.2.*) için birebir uyumlu soru üretir.
  _QuizQuestion _generateForOutcome(String code, int variant) {
    switch (code) {
      // ======================== 1. SINIF KAZANIMLARI ========================
      case 'MAT.1.1.1':
      case 'MAT.1.1.2':
      case 'MAT.1.1.7':
        final n = 5 + _rng.nextInt(15); // 5..19
        final tens = n ~/ 10;
        final ones = n % 10;
        if (tens == 1) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🔟 (10)  +  ${'🍎' * ones}',
            question: '1 onluk ve $ones birlik kaç eder?',
            speech: '1 onluk ve $ones birlik hangi sayıyı oluşturur?',
            options: _numericFour(n, min: 1, max: 20),
            correctAnswer: '$n',
          );
        }
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '⭐' * n,
          question: 'Yukarıda kaç tane yıldız var?',
          speech: 'Kutuda kaç tane yıldız var?',
          options: _numericFour(n, min: 1, max: 20),
          correctAnswer: '$n',
        );

      case 'MAT.1.1.3':
        const animals = ['🦊', '🐰', '🐼', '🐻', '🦁'];
        final pos = 1 + _rng.nextInt(animals.length);
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: animals.join('   '),
          question: 'Soldan $pos. sırada hangi hayvan var?',
          speech: 'Soldan $pos\'üncü sırada hangi hayvan duruyor?',
          options: _shuffledChoices(
            animals[pos - 1],
            animals.where((a) => a != animals[pos - 1]).toList(),
          ),
          correctAnswer: animals[pos - 1],
        );

      case 'MAT.1.1.4':
        final a = 4 + _rng.nextInt(8);
        final b = a + 2 + _rng.nextInt(5);
        final askMore = variant.isEven;
        final ans = askMore ? b : a;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: 'Sepet A: $a elma   •   Sepet B: $b elma',
          question:
              askMore ? 'Hangi sayı DAHA ÇOKTUR?' : 'Hangi sayı DAHA AZDIR?',
          speech:
              '$a ve $b sayılarından hangisi ${askMore ? "daha çoktur" : "daha azdır"}?',
          options: _numericFour(ans, min: 1, max: 20),
          correctAnswer: '$ans',
        );

      case 'MAT.1.1.5':
      case 'MAT.1.1.6':
        final step = [2, 5, 10][variant % 3];
        final start = step * (1 + _rng.nextInt(4));
        final ans = start + 3 * step;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue:
              '$start  →  ${start + step}  →  ${start + 2 * step}  →  ?',
          question: 'Sıradaki sayı kaçtır?',
          speech:
              '$start, ${start + step}, ${start + 2 * step}. Sıradaki sayı kaçtır?',
          options: _numericFour(ans, min: 0, max: 100, step: step),
          correctAnswer: '$ans',
        );

      case 'MAT.1.1.8':
        final spans = 4 + _rng.nextInt(6);
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '✋ 1 sıra = $spans karış',
          question: 'Sıradan 2 karış daha uzun masa kaç karıştır?',
          speech:
              'Sıra $spans karış. Sıradan 2 karış uzun olan masa kaç karıştır?',
          options: _numericFour(spans + 2, min: 2, max: 18),
          correctAnswer: '${spans + 2}',
        );

      case 'MAT.1.1.9':
        const coins = [5, 10, 20, 50];
        final c1 = coins[_rng.nextInt(3)]; // 5, 10, 20
        final c2 = [5, 10][_rng.nextInt(2)];
        final sum = c1 + c2;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '💵 $c1 TL  +  🪙 $c2 TL',
          question: '$c1 TL + $c2 TL = ? TL',
          speech: '$c1 Türk lirası ile $c2 Türk lirası toplam kaç lira eder?',
          options: _numericFour(sum, min: 5, max: 100, step: 5),
          correctAnswer: '$sum',
        );

      case 'MAT.1.2.1':
      case 'MAT.1.2.2':
        if (variant.isEven) {
          final a = 3 + _rng.nextInt(9);
          final b = 2 + _rng.nextInt(math.min(8, 20 - a));
          return _QuizQuestion(
            outcomeCode: code,
            question: '$a + $b = ?',
            speech: '$a artı $b kaç eder?',
            options: _numericFour(a + b, min: 1, max: 20),
            correctAnswer: '${a + b}',
          );
        } else {
          final a = 7 + _rng.nextInt(12);
          final b = 2 + _rng.nextInt(a - 2);
          return _QuizQuestion(
            outcomeCode: code,
            question: '$a − $b = ?',
            speech: '$a eksi $b kaç eder?',
            options: _numericFour(a - b, min: 0, max: 20),
            correctAnswer: '${a - b}',
          );
        }

      case 'MAT.1.2.3':
      case 'MAT.1.2.4':
        final a = 3 + _rng.nextInt(7);
        final b = 2 + _rng.nextInt(6);
        final total = a + b;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '⚖️ Eşitlik Dengesi:  $a + ? = $total',
          question: '? yerine hangi sayı gelmelidir?',
          speech: '$a ile hangi sayıyı toplarsak $total eder?',
          options: _numericFour(b, min: 1, max: 20),
          correctAnswer: '$b',
        );

      case 'MAT.1.3.1':
      case 'MAT.1.3.2':
        final f = 2 + _rng.nextInt(4);
        final more = 1 + _rng.nextInt(3);
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '🦊 $f adım ileri  →  $more adım daha ileri',
          question: 'Tilki toplam kaç adım ilerledi?',
          speech:
              'Tilki önce $f adım, sonra $more adım ilerledi. Toplam kaç adım attı?',
          options: _numericFour(f + more, min: 1, max: 15),
          correctAnswer: '${f + more}',
        );

      case 'MAT.1.3.3':
      case 'MAT.1.3.4':
      case 'MAT.1.3.5':
        final idx = variant % 3;
        if (idx == 0) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🔺',
            question: 'Üçgenin kaç kenarı vardır?',
            speech: 'Üçgenin kaç kenarı vardır?',
            options: _shuffledChoices('3', ['4', '0', '5']),
            correctAnswer: '3',
          );
        } else if (idx == 1) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '⭕',
            question: 'Köşesi ve düz kenarı OLMAYAN şekil hangisidir?',
            speech: 'Köşesi ve düz kenarı olmayan şekil hangisidir?',
            options: _shuffledChoices(
              'Çember',
              ['Kare', 'Üçgen', 'Dikdörtgen'],
            ),
            correctAnswer: 'Çember',
          );
        } else {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🟦',
            question: '4 kenarı da birbirine EŞİT olan şekil hangisidir?',
            speech: 'Dört kenarı da birbirine eşit olan şekil hangisidir?',
            options: _shuffledChoices(
              'Kare',
              ['Üçgen', 'Çember', 'Küre'],
            ),
            correctAnswer: 'Kare',
          );
        }

      case 'MAT.1.4.1':
        final apple = 3 + _rng.nextInt(4);
        final pear = 2 + _rng.nextInt(4);
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '🍎 Elma: $apple öğrenci   •   🍐 Armut: $pear öğrenci',
          question: 'Tabloya göre toplam kaç öğrenci oy verdi?',
          speech:
              'Elma seven $apple, armut seven $pear öğrenci var. Toplam kaç öğrenci var?',
          options: _numericFour(apple + pear, min: 2, max: 20),
          correctAnswer: '${apple + pear}',
        );

      // ======================== 2. SINIF KAZANIMLARI ========================
      case 'MAT.2.1.1':
      case 'MAT.2.1.2':
      case 'MAT.2.1.6':
        final tens = 2 + _rng.nextInt(7);
        final ones = 1 + _rng.nextInt(8);
        final val = tens * 10 + ones;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '$tens Onluk  +  $ones Birlik',
          question: 'Bu sayı aşağıdakilerden hangisidir?',
          speech: '$tens onluk ve $ones birlikten oluşan sayı kaçtır?',
          options: _shuffledChoices(
            '$val',
            ['${ones * 10 + tens}', '${val + 10}', '${val - 1}'],
          ),
          correctAnswer: '$val',
        );

      case 'MAT.2.1.3':
        final ten = (2 + _rng.nextInt(7)) * 10;
        final ones = [2, 3, 4, 6, 7, 8][_rng.nextInt(6)];
        final numVal = ten + ones;
        final ans = ones < 5 ? ten : ten + 10;
        return _QuizQuestion(
          outcomeCode: code,
          question: '$numVal sayısının en yakın onluğu kaçtır?',
          speech: '$numVal sayısı en yakın hangi onluğa yuvarlanır?',
          options: _numericFour(ans, min: 10, max: 100, step: 10),
          correctAnswer: '$ans',
        );

      case 'MAT.2.1.4':
      case 'MAT.2.1.5':
        final step = [3, 4, 5, 10][variant % 4];
        final mult = 1 + _rng.nextInt(4);
        final start = step * mult;
        final ans = start + 3 * step;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue:
              '$start  →  ${start + step}  →  ${start + 2 * step}  →  ?',
          question: 'Örüntüde sıradaki sayı kaçtır?',
          speech:
              '$start, ${start + step}, ${start + 2 * step}. Sıradaki sayı kaçtır?',
          options: _numericFour(ans, min: step, max: 100, step: step),
          correctAnswer: '$ans',
        );

      case 'MAT.2.1.7':
        if (variant.isEven) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🍕 1 Bütün Pizza',
            question: '1 bütün kaç ÇEYREK eder?',
            speech: 'Bir bütün kaç eş çeyrek parçadan oluşur?',
            options: _shuffledChoices(
                '4 Çeyrek', ['2 Çeyrek', '3 Çeyrek', '1 Çeyrek']),
            correctAnswer: '4 Çeyrek',
          );
        } else {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🍎🍎 2 Bütün Elma',
            question: '2 bütün elma kaç YARIM elma eder?',
            speech: 'İki bütün elma ortadan kesilirse kaç yarım elma eder?',
            options:
                _shuffledChoices('4 Yarım', ['2 Yarım', '6 Yarım', '3 Yarım']),
            correctAnswer: '4 Yarım',
          );
        }

      case 'MAT.2.1.8':
        if (variant.isEven) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🪙 50 kr  +  🪙 50 kr',
            question: 'İki tane 50 kuruş kaç TL eder?',
            speech: 'İki tane 50 kuruş toplam kaç Türk lirası eder?',
            options: _shuffledChoices('1 TL', ['2 TL', '5 TL', '10 TL']),
            correctAnswer: '1 TL',
          );
        } else {
          const a = 20;
          final b = [10, 20, 50][_rng.nextInt(3)];
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '💵 $a TL  +  💵 $b TL',
            question: '$a TL + $b TL = ? TL',
            speech: '$a lira artı $b lira kaç lira eder?',
            options: _numericFour(a + b, min: 10, max: 100, step: 10),
            correctAnswer: '${a + b}',
          );
        }

      case 'MAT.2.1.9':
        final h = 2 + _rng.nextInt(8);
        final mode = variant % 3;
        final clockStr =
            mode == 0 ? '0$h:00' : (mode == 1 ? '0$h:30' : '0$h:15');
        final correct = mode == 0
            ? 'Saat $h'
            : (mode == 1 ? '$h buçuk' : '$h\'i çeyrek geçiyor');
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '🕒 Dijital Saat:  $clockStr',
          question: 'Bu saat nasıl okunur?',
          speech: 'Dijital saatte $clockStr yazıyor. Bu saat nasıl okunur?',
          options: _shuffledChoices(correct, [
            if (mode != 0) 'Saat $h',
            if (mode != 1) '$h buçuk',
            if (mode != 2) '$h\'i çeyrek geçiyor',
            'Saat ${h + 1}',
          ]),
          correctAnswer: correct,
        );

      case 'MAT.2.1.10':
      case 'MAT.2.1.11':
        if (variant.isEven) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '📏 1 metre (m) = ? santimetre (cm)',
            question: '1 metre kaç santimetredir?',
            speech: 'Bir metre kaç santimetreye eşittir?',
            options: _shuffledChoices('100 cm', ['10 cm', '50 cm', '20 cm']),
            correctAnswer: '100 cm',
          );
        } else {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🍉 Büyük bir karpuzun kütlesi',
            question: 'Karpuzu hangi birimle tartarız?',
            speech: 'Karpuzun kütlesini hangi standart birimle ölçeriz?',
            options: _shuffledChoices(
              'Kilogram (kg)',
              ['Santimetre (cm)', 'Metre (m)', 'Saat'],
            ),
            correctAnswer: 'Kilogram (kg)',
          );
        }

      case 'MAT.2.2.4':
      case 'MAT.2.2.5':
        if (variant.isEven) {
          final a = 2 + _rng.nextInt(4); // 2..5
          final b = 2 + _rng.nextInt(5); // 2..6
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '$a tane $b  (${List.filled(a, '$b').join(' + ')})',
            question: '$a × $b = ?',
            speech: '$a kere $b kaç eder?',
            options: _numericFour(a * b, min: 2, max: 35, step: 2),
            correctAnswer: '${a * b}',
          );
        } else {
          final divisor = 2 + _rng.nextInt(4); // 2..5
          final quotient = 2 + _rng.nextInt(math.min(4, 20 ~/ divisor - 1));
          final dividend = divisor * quotient;
          return _QuizQuestion(
            outcomeCode: code,
            visualClue:
                '🍎 $dividend elma, $divisor sepete eşit paylaştırılıyor',
            question: '$dividend ÷ $divisor = ?',
            speech: '$dividend bölü $divisor kaç eder?',
            options: _numericFour(quotient, min: 1, max: 12),
            correctAnswer: '$quotient',
          );
        }

      case 'MAT.2.2.6':
        final a = 12 + _rng.nextInt(15);
        final b = 5 + _rng.nextInt(10);
        final total = a + b;
        final c = 4 + _rng.nextInt(10);
        final missing = total - c;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '⚖️ $a + $b  =  $c + ?',
          question: 'Eşitliğin bozulmaması için ? kaç olmalıdır?',
          speech:
              '$a artı $b eşittir $c artı soru işareti. Soru işareti kaç olmalıdır?',
          options: _numericFour(missing, min: 1, max: 60),
          correctAnswer: '$missing',
        );

      case 'MAT.2.3.1':
      case 'MAT.2.3.2':
      case 'MAT.2.3.3':
      case 'MAT.2.3.4':
        if (variant.isEven) {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '🎲 Zar modeli (6 eş karesel yüz)',
            question: 'Zarın geometrik cisim adı nedir?',
            speech:
                'Altı yüzü de birbirine eş kare olan zar hangi geometrik cisimdir?',
            options: _shuffledChoices('Küp', ['Küre', 'Silindir', 'Çember']),
            correctAnswer: 'Küp',
          );
        } else {
          return _QuizQuestion(
            outcomeCode: code,
            visualClue: '⚽ Top modeli (köşesi ve ayrıtı yok)',
            question: 'Top hangi geometrik cisme örnektir?',
            speech:
                'Köşesi ve düz yüzü olmayan top hangi geometrik cisme örnektir?',
            options: _shuffledChoices('Küre', ['Küp', 'Prizma', 'Kare']),
            correctAnswer: 'Küre',
          );
        }

      case 'MAT.2.3.5':
        final jugs = 2 + _rng.nextInt(3);
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '🫗 1 Sürahi = 4 Bardak su',
          question: '$jugs sürahi toplam kaç bardak su alır?',
          speech:
              'Bir sürahi 4 bardak su alıyorsa, $jugs sürahi kaç bardak su alır?',
          options: _numericFour(jugs * 4, min: 4, max: 24, step: 2),
          correctAnswer: '${jugs * 4}',
        );

      case 'MAT.2.3.6':
      case 'MAT.2.3.7':
        return _QuizQuestion(
          outcomeCode: code,
          visualClue: '🦋 Ortadan katlanınca iki yarısı tam çakışır',
          question: 'İki eş yarıya ayrılabilen şekillere ne denir?',
          speech:
              'Ortadan katlandığında iki yarısı tam üst üste gelen şekillere ne denir?',
          options: _shuffledChoices(
            'Simetrik',
            ['Asimetrik', 'Silindir', 'Örüntü'],
          ),
          correctAnswer: 'Simetrik',
        );

      case 'MAT.2.4.1':
        final stars = 2 + _rng.nextInt(4);
        final ans = stars * 2;
        return _QuizQuestion(
          outcomeCode: code,
          visualClue:
              '📊 Not: Her ⭐ = 2 öğrenci  |  Kitap Kulübü: ${'⭐' * stars}',
          question: 'Kitap kulübünde kaç öğrenci vardır?',
          speech:
              'Grafikte her yıldız 2 öğrenciyi gösteriyor. $stars yıldız kaç öğrenci eder?',
          options: _numericFour(ans, min: 2, max: 20, step: 2),
          correctAnswer: '$ans',
        );

      default: // MAT.2.2.1, MAT.2.2.2, MAT.2.2.3 ve genel 2. sınıf dört işlem
        if (variant.isEven) {
          final a = 15 + _rng.nextInt(45);
          final b = 11 + _rng.nextInt(30);
          return _QuizQuestion(
            outcomeCode: code,
            question: '$a + $b = ?',
            speech: '$a artı $b kaç eder?',
            options: _numericFour(a + b, min: 10, max: 100),
            correctAnswer: '${a + b}',
          );
        } else {
          final a = 35 + _rng.nextInt(55);
          final b = 12 + _rng.nextInt(22);
          return _QuizQuestion(
            outcomeCode: code,
            question: '$a − $b = ?',
            speech: '$a eksi $b kaç eder?',
            options: _numericFour(a - b, min: 5, max: 100),
            correctAnswer: '${a - b}',
          );
        }
    }
  }

  Future<void> _onSelectOption(String option) async {
    if (_isCorrect == true) return;

    if (option == _q.correctAnswer) {
      DeviceService.instance.feedbackCorrect();
      if (!_mistakeOnCurrent) {
        _firstTryCorrect++;
        _scorePoints += 10;
      }
      setState(() {
        _isCorrect = true;
        _feedback = 'Doğru! Cevap ${_q.correctAnswer}';
      });
      DeviceService.instance.speak('Doğru cevap!');

      await Future<void>.delayed(const Duration(milliseconds: 1050));
      if (!mounted) return;

      if (_index + 1 < _questions.length) {
        setState(() {
          _index++;
          _mistakeOnCurrent = false;
          _wrongOptions.clear();
          _isCorrect = null;
          _feedback = '';
        });
        DeviceService.instance.speak(_q.speech);
      } else {
        await _finishQuiz();
      }
    } else {
      _mistakeOnCurrent = true;
      DeviceService.instance.feedbackWrong();
      setState(() {
        _wrongOptions.add(option);
        _isCorrect = false;
        _feedback = 'Bir daha düşünüp diğer seçeneği deneyelim!';
      });
      DeviceService.instance.speak('Tekrar deneyelim!');
    }
  }

  Future<void> _finishQuiz() async {
    final total = _questions.length;
    final ratio = _firstTryCorrect / total;
    final stars = ratio >= 0.8 ? 3 : (ratio >= 0.5 ? 2 : 1);
    final practicedCodes =
        _questions.map((q) => q.outcomeCode).toSet().toList();

    final updated = await DatabaseHelper.instance.recordGameResult(
      gameId: widget.game.id,
      correct: _firstTryCorrect,
      total: total,
      earnedStars: stars,
      outcomeCodes: practicedCodes,
      isQuiz: true,
    );
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          profile: updated ?? widget.profile,
          gameTitle: _quizTitle,
          correctCount: _firstTryCorrect,
          totalCount: total,
          earnedStars: stars,
          outcomeCodes: practicedCodes,
          onReplay: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => MiniQuizScreen(
                  profile: updated ?? widget.profile,
                  game: widget.game,
                  focusOutcomeCode: widget.focusOutcomeCode,
                  themeId: widget.themeId,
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
    final q = _q;

    return Scaffold(
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Column(
            children: [
              // Üst Bar (Tasarım görseli 9. ekran: Ev/Geri + "6 / 10" + "⭐ 40" + Ses)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: Row(
                  children: [
                    RoundWoodButton(
                      icon: Icons.arrow_back_rounded,
                      label: 'Geri',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(240),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: Text(
                        '${_index + 1} / ${_questions.length}',
                        style: AppTheme.font(size: 16, weight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(240),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.star,
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_scorePoints',
                            style: AppTheme.font(
                              size: 16,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundWoodButton(
                      icon: Icons.volume_up_rounded,
                      label: 'Sesli Oku',
                      onTap: () => DeviceService.instance.speak(q.speech),
                    ),
                  ],
                ),
              ),

              // Alt başlık etiketi (Kazanım Testi / Tema Değerlendirmesi)
              Text(
                _quizTitle,
                style: AppTheme.font(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: AppColors.textSoft,
                ),
              ),
              const SizedBox(height: 8),

              // Ana Soru Kartı + 2x2 Renkli Seçenek Izgarası
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(242),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.white, width: 3.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x16384052),
                              offset: Offset(0, 5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.star,
                                  size: 28,
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.pastelOf(AppColors.orange),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    q.outcomeCode,
                                    style: AppTheme.font(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: AppColors.orangeDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (q.visualClue != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.cream,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  q.visualClue!,
                                  textAlign: TextAlign.center,
                                  style: AppTheme.font(
                                    size: 17,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Text(
                              q.question,
                              textAlign: TextAlign.center,
                              style: AppTheme.font(
                                size: q.question.length <= 12 ? 34 : 20,
                                weight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2x2 Pastel Seçenek Izgarası (Pembe, Yeşil, Mavi, Mor)
                      for (var row = 0; row < 2; row++) ...[
                        if (row > 0) const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var col = 0; col < 2; col++) ...[
                              if (col > 0) const SizedBox(width: 12),
                              Expanded(
                                child: _buildChoiceButton(
                                  q.options[row * 2 + col],
                                  _cardColors[row * 2 + col],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (_isCorrect != null)
                FeedbackBanner(isCorrect: _isCorrect!, text: _feedback),

              MascotHint(
                character: _character,
                cheer: _isCorrect == true,
                text: _isCorrect == true
                    ? 'Süpersin, doğru cevap!'
                    : 'Düşün, minik kaşif!',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceButton(String label, Color baseColor) {
    final isRightChoice = _isCorrect == true && label == _q.correctAnswer;
    final isWrongChoice = _wrongOptions.contains(label);

    final bg = isRightChoice
        ? AppColors.green
        : (isWrongChoice
            ? AppColors.pastelOf(AppColors.pink)
            : Color.lerp(baseColor, Colors.white, 0.25)!);
    final border = isRightChoice
        ? AppColors.greenDark
        : (isWrongChoice ? AppColors.pinkDark : Colors.white);

    return GestureDetector(
      onTap: () => _onSelectOption(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border, width: 3.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowOf(baseColor).withAlpha(110),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.font(
                size: label.length <= 4 ? 26 : 16.5,
                weight: FontWeight.w700,
                color: isRightChoice ? Colors.white : AppColors.text,
              ),
            ),
            if (isRightChoice || isWrongChoice)
              Positioned(
                top: 6,
                right: 4,
                child: Icon(
                  isRightChoice
                      ? Icons.check_circle_rounded
                      : Icons.close_rounded,
                  size: 19,
                  color: isRightChoice ? Colors.white : AppColors.pinkDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}