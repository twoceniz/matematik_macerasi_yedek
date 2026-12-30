import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/game_art.dart';
import '../widgets/ui_kit.dart';
import 'game_select_screen.dart';

/// 4. KONULARIM (MATEMATİK TEMALARI) – Müfredata göre Öğrenme Yolculuğunu sunar.
/// 1. sınıfta 7 tema, 2. sınıfta 6 tema kıvrımlı orman patikasında ayrı gösterilir.
class ThemesScreen extends StatefulWidget {
  const ThemesScreen({super.key, required this.profile});

  final UserProfile? profile;

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  Map<String, OutcomeProgress> _progressMap = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final map = await DatabaseHelper.instance.getOutcomeProgressMap();
    if (!mounted) return;
    setState(() => _progressMap = map);
  }

  Future<void> _openThemeJourney(MathThemeItem theme) async {
    HapticFeedback.selectionClick();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ThemeJourneyScreen(
          profile: widget.profile,
          theme: theme,
        ),
      ),
    );
    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final grade = widget.profile?.grade ?? 1;
    final character = widget.profile?.avatar ?? 'fox';
    final themes = themesForGrade(grade);

    return Scaffold(
      body: ForestBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.woodLight,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.woodDark, width: 2.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x28A86A2C),
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.woodText,
                          size: 26,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: WoodSign('Konularım', fontSize: 22),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: grade == 1 ? AppColors.pink : AppColors.green,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '$grade. Sınıf\nMEB',
                        textAlign: TextAlign.center,
                        style: AppTheme.font(
                          size: 11.5,
                          weight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const stepHeight = 160.0;
                    final mapHeight = themes.length * stepHeight + 135;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: mapHeight,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _ForestTrailPainter(
                                  count: themes.length,
                                  stepHeight: stepHeight,
                                ),
                              ),
                            ),
                            for (var i = 0; i < themes.length; i++)
                              Positioned(
                                top: 16 + i * stepHeight,
                                left: i.isEven ? 24 : null,
                                right: i.isEven ? null : 24,
                                child: _buildMedallion(themes[i]),
                              ),
                            Positioned(
                              bottom: 4,
                              right: themes.length.isEven ? 32 : null,
                              left: themes.length.isEven ? null : 32,
                              child: FoxMascot(
                                character: character,
                                size: 105,
                                pose: FoxPose.wave,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedallion(MathThemeItem theme) {
    final outcomes = outcomesForTheme(theme.id);
    final completedCount = outcomes
        .where((o) => _progressMap[o.code]?.isCompleted ?? false)
        .length;
    return _ThemeMedallion(
      theme: theme,
      completedCount: completedCount,
      outcomeCount: outcomes.length,
      onTap: () => _openThemeJourney(theme),
    );
  }
}

/// Seçilen MEB temasının 6 adımlı Öğrenme ve İlerleme Döngüsü ekranı:
/// 1. Temayı seçer → 2. Kazanımı öğrenir (konu & görsel örnek) →
/// 3. İlgili oyunu oynar → 4. Kazanım testini çözer →
/// 5. Kazanımı tamamlar → 6. Tema değerlendirmesine katılır.
/// (Zorunlu kilit yoktur; öğrenci önerilen adımlarla özgürce ilerler.)
class ThemeJourneyScreen extends StatefulWidget {
  const ThemeJourneyScreen({
    super.key,
    required this.profile,
    required this.theme,
  });

  final UserProfile? profile;
  final MathThemeItem theme;

  @override
  State<ThemeJourneyScreen> createState() => _ThemeJourneyScreenState();
}

class _ThemeJourneyScreenState extends State<ThemeJourneyScreen> {
  Map<String, OutcomeProgress> _progressMap = {};
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _reload();
  }

  Future<void> _reload() async {
    final p = await DatabaseHelper.instance.getActiveProfile();
    final map = await DatabaseHelper.instance.getOutcomeProgressMap();
    if (!mounted) return;
    setState(() {
      if (p != null) _profile = p;
      _progressMap = map;
    });
  }

  Future<void> _openOutcomeStudySheet(MebOutcome outcome) async {
    HapticFeedback.selectionClick();
    // 2. Adım: Konu anlatımı ve görsel örneği açtığında "incelendi" kaydedilir
    await DatabaseHelper.instance.markLessonStudied(outcome.code);
    await _reload();
    if (!mounted) return;

    DeviceService.instance.speak(
      '${outcome.kidSummary}. ${outcome.lessonRule}',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final recommendedGames = outcome.recommendedGameIds
            .where((id) => id != 'mini_quiz')
            .map(findGameById)
            .toList();
        final quizGame = findGameById('mini_quiz');

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.84,
          ),
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Üst satır: MEB kodu + Sesli oku + Kapat
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: widget.theme.color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        outcome.code,
                        style: AppTheme.font(
                          size: 13,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => DeviceService.instance.speak(
                        '${outcome.kidSummary}. ${outcome.lessonRule}',
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.volume_up_rounded,
                              size: 18,
                              color: AppColors.orangeDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Dinle',
                              style: AppTheme.font(
                                size: 13,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        DeviceService.instance.stopSpeaking();
                        Navigator.of(ctx).pop();
                      },
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSoft,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  outcome.kidSummary,
                  style: AppTheme.font(size: 20, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  outcome.title,
                  style: AppTheme.font(
                    size: 12.5,
                    color: AppColors.textSoft,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),

                // ADIM 2: Konu Anlatımı ve Görsel Örnek Kartı
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.pastelOf(widget.theme.color),
                      width: 2.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 19,
                            color: AppColors.greenDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '1. Kazanımı Öğren',
                            style: AppTheme.font(
                              size: 14.5,
                              weight: FontWeight.w700,
                              color: AppColors.greenDark,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: AppColors.greenDark,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'İncelendi',
                            style: AppTheme.font(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AppColors.greenDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        outcome.lessonRule,
                        style: AppTheme.font(
                          size: 15,
                          weight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pastelOf(widget.theme.color),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          outcome.lessonExample,
                          textAlign: TextAlign.center,
                          style: AppTheme.font(
                            size: 15,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ADIM 3: İlgili Oyunu Oyna (Önerilen)
                if (recommendedGames.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    '2. Önerilen İlgili Oyunu Oyna',
                    style: AppTheme.font(size: 15, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final g in recommendedGames) ...[
                    _RecommendedActivityTile(
                      game: g,
                      badgeText: 'Önerilen Oyun',
                      onTap: () async {
                        DeviceService.instance.stopSpeaking();
                        Navigator.of(ctx).pop();
                        await launchGameActivity(
                          context,
                          profile: _profile,
                          game: g,
                          focusOutcomeCode: outcome.code,
                          onCompleted: _reload,
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ],

                // ADIM 4: Kazanım Testini Çöz
                const SizedBox(height: 6),
                Text(
                  '3. Kazanım Testini Çöz',
                  style: AppTheme.font(size: 15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _RecommendedActivityTile(
                  game: quizGame,
                  titleOverride: '${outcome.code} Kazanım Testi',
                  badgeText: 'Pekiştirme',
                  onTap: () async {
                    DeviceService.instance.stopSpeaking();
                    Navigator.of(ctx).pop();
                    await launchGameActivity(
                      context,
                      profile: _profile,
                      game: quizGame,
                      focusOutcomeCode: outcome.code,
                      onCompleted: _reload,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    DeviceService.instance.stopSpeaking();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final outcomes = outcomesForTheme(theme.id);
    final completedCount = outcomes
        .where((o) => _progressMap[o.code]?.isCompleted ?? false)
        .length;

    // Sıradaki önerilen kazanım (henüz tamamlanmamış ilk kazanım)
    String? nextRecommendedCode;
    for (final o in outcomes) {
      if (!(_progressMap[o.code]?.isCompleted ?? false)) {
        nextRecommendedCode = o.code;
        break;
      }
    }

    return Scaffold(
      body: ForestBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Üst Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.woodLight,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.woodDark, width: 2.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x28A86A2C),
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.woodText,
                          size: 26,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: WoodSign(
                          '${theme.order}. Tema Yolculuğu',
                          fontSize: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Tema özet ve ilerleme kartı
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(240),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: theme.color,
                              shape: BoxShape.circle,
                            ),
                            child:
                                Icon(theme.icon, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  theme.officialName,
                                  style: AppTheme.font(
                                    size: 15.5,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Tamamlanan Kazanım: $completedCount / ${outcomes.length}  •  İstediğinden başla!',
                                  style: AppTheme.font(
                                    size: 12.5,
                                    color: AppColors.textSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: outcomes.isEmpty
                              ? 0
                              : completedCount / outcomes.length,
                          minHeight: 9,
                          backgroundColor: AppColors.pastelOf(theme.color),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(theme.color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Kazanım Kartları + En Altta Tema Değerlendirmesi (Adım 6)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  children: [
                    for (final outcome in outcomes) ...[
                      _OutcomeJourneyCard(
                        outcome: outcome,
                        themeColor: theme.color,
                        progress: _progressMap[outcome.code],
                        isSuggestedNext: outcome.code == nextRecommendedCode,
                        onTap: () => _openOutcomeStudySheet(outcome),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // ADIM 6: Tema Sonu Genel Değerlendirme Mini Testi
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => launchGameActivity(
                        context,
                        profile: _profile,
                        game: findGameById('mini_quiz'),
                        onCompleted: _reload,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.pastelOf(AppColors.orange),
                              Colors.white,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.orangeDark.withAlpha(70),
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const GameArt(kind: GameKind.miniQuiz, size: 64),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tema Değerlendirmesi',
                                    style: AppTheme.font(
                                      size: 18,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Bu temadaki tüm kazanımları genel mini testle değerlendir!',
                                    style: AppTheme.font(
                                      size: 13,
                                      color: AppColors.textSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.emoji_events_rounded,
                              color: AppColors.orangeDark,
                              size: 30,
                            ),
                          ],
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
    );
  }
}

class _OutcomeJourneyCard extends StatelessWidget {
  const _OutcomeJourneyCard({
    required this.outcome,
    required this.themeColor,
    required this.progress,
    required this.isSuggestedNext,
    required this.onTap,
  });

  final MebOutcome outcome;
  final Color themeColor;
  final OutcomeProgress? progress;
  final bool isSuggestedNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completed = progress?.isCompleted ?? false;
    final lessonDone = progress?.lessonDone ?? false;
    final gameDone = progress?.gameDone ?? false;
    final quizDone = progress?.quizDone ?? false;

    final primaryGame = findGameById(outcome.recommendedGameIds.first);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(244),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: completed
                ? AppColors.green
                : (isSuggestedNext ? AppColors.orange : Colors.white),
            width: 3,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x14384052), offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pastelOf(themeColor),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    outcome.code,
                    style: AppTheme.font(size: 12, weight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                if (completed)
                  _StatusBadge(
                    icon: Icons.check_circle_rounded,
                    label: 'Tamamlandı',
                    bg: AppColors.pastelOf(AppColors.green),
                    fg: AppColors.greenDark,
                  )
                else if (isSuggestedNext)
                  _StatusBadge(
                    icon: Icons.star_rounded,
                    label: 'Önerilen Adım',
                    bg: AppColors.pastelOf(AppColors.orange),
                    fg: AppColors.orangeDark,
                  ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSoft,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              outcome.kidSummary,
              style: AppTheme.font(size: 16.5, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _MiniStepChip(label: 'Konu', done: lessonDone),
                _MiniStepChip(
                  label: primaryGame.title,
                  done: gameDone,
                ),
                _MiniStepChip(label: 'Kazanım Testi', done: quizDone),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.font(
              size: 11.5,
              weight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepChip extends StatelessWidget {
  const _MiniStepChip({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: done
            ? AppColors.pastelOf(AppColors.green)
            : const Color(0xFFF3F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 13,
            color: done ? AppColors.greenDark : AppColors.textSoft,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.font(
              size: 11.5,
              weight: FontWeight.w700,
              color: done ? AppColors.greenDark : AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedActivityTile extends StatelessWidget {
  const _RecommendedActivityTile({
    required this.game,
    required this.badgeText,
    required this.onTap,
    this.titleOverride,
  });

  final GameInfo game;
  final String badgeText;
  final VoidCallback onTap;
  final String? titleOverride;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.pastelOf(game.color), width: 2.5),
        ),
        child: Row(
          children: [
            GameArt(kind: game.kind, size: 54),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleOverride ?? game.title,
                    style: AppTheme.font(size: 16, weight: FontWeight.w700),
                  ),
                  Text(
                    badgeText,
                    style: AppTheme.font(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.shadowOf(game.color),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: game.color,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeMedallion extends StatelessWidget {
  const _ThemeMedallion({
    required this.theme,
    required this.completedCount,
    required this.outcomeCount,
    required this.onTap,
  });

  final MathThemeItem theme;
  final int completedCount;
  final int outcomeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pastel = AppColors.pastelOf(theme.color);
    const diameter = 152.0;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: diameter,
        height: diameter + 16,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: diameter,
              height: diameter,
              padding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(pastel, Colors.white, 0.35)!,
                    Color.lerp(theme.color, Colors.white, 0.25)!,
                  ],
                ),
                border: Border.all(color: Colors.white, width: 4.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowOf(theme.color).withAlpha(125),
                    offset: const Offset(0, 6),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${theme.order}. Tema',
                    style: AppTheme.font(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: AppColors.textSoft,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    theme.mapTitle,
                    textAlign: TextAlign.center,
                    style: AppTheme.font(
                      size: 15,
                      weight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(225),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          completedCount == outcomeCount && outcomeCount > 0
                              ? Icons.check_circle_rounded
                              : Icons.menu_book_rounded,
                          size: 12,
                          color:
                              completedCount == outcomeCount && outcomeCount > 0
                                  ? AppColors.greenDark
                                  : AppColors.textSoft,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '$completedCount/$outcomeCount kazanım',
                          style: AppTheme.font(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AppColors.textSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                      Icon(Icons.star_rounded, color: AppColors.star, size: 19),
                      Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: -2,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.shadowOf(theme.color),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: Icon(theme.icon, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForestTrailPainter extends CustomPainter {
  _ForestTrailPainter({required this.count, required this.stepHeight});

  final int count;
  final double stepHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;

    Offset centerOf(int i) => Offset(
          i.isEven ? 24 + 76 : size.width - 24 - 76,
          16 + i * stepHeight + 76,
        );

    final path = Path()..moveTo(centerOf(0).dx, centerOf(0).dy);
    for (var i = 1; i < count; i++) {
      final a = centerOf(i - 1);
      final b = centerOf(i);
      path.cubicTo(
        a.dx,
        a.dy + stepHeight * 0.62,
        b.dx,
        b.dy - stepHeight * 0.62,
        b.dx,
        b.dy,
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.wood.withAlpha(130)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 38
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF5E5C4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
        ..strokeCap = StrokeCap.round,
    );

    final stonePaint = Paint()..color = Colors.white.withAlpha(210);
    for (final metric in path.computeMetrics()) {
      for (var d = 16.0; d < metric.length; d += 32) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) {
          canvas.drawOval(
            Rect.fromCenter(center: tangent.position, width: 12, height: 8),
            stonePaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ForestTrailPainter old) =>
      old.count != count || old.stepHeight != stepHeight;
}