import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/game_art.dart';
import '../widgets/ui_kit.dart';
import 'apple_tree_game_screen.dart';
import 'train_game_screen.dart';

/// Bir oyunu (veya henüz yapım aşamasındaki oyunun önizlemesini) açan ortak yardımcı.
/// Hem "Oyunlar" sekmesinden serbest tekrarda hem de "Konularım" Öğrenme Yolculuğunda
/// ilgili MEB kazanımına bağlı (`focusOutcomeCode`) olarak çağrılır.
Future<void> launchGameActivity(
  BuildContext context, {
  required UserProfile? profile,
  required GameInfo game,
  String? focusOutcomeCode,
  VoidCallback? onCompleted,
}) async {
  HapticFeedback.lightImpact();

  if (game.kind == GameKind.trainAdd || game.kind == GameKind.appleSub) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => game.kind == GameKind.trainAdd
            ? TrainGameScreen(
                profile: profile,
                game: game,
                focusOutcomeCode: focusOutcomeCode,
              )
            : AppleTreeGameScreen(
                profile: profile,
                game: game,
                focusOutcomeCode: focusOutcomeCode,
              ),
      ),
    );
    onCompleted?.call();
    return;
  }

  final grade = profile?.grade ?? 1;
  final codes = game.outcomeCodesFor(grade);

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final character = profile?.avatar ?? 'fox';
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GameArt(kind: game.kind, size: 84),
                const SizedBox(width: 14),
                FoxMascot(
                  character: character,
                  size: 86,
                  pose: FoxPose.point,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              game.title,
              style: AppTheme.font(size: 23, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              game.shortInstruction,
              textAlign: TextAlign.center,
              style: AppTheme.font(size: 17, color: AppColors.textSoft),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final code in codes)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      code,
                      style: AppTheme.font(
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColors.textSoft,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            BigButton(
              label: 'Sıradaki Adımda Eklenecek!',
              icon: Icons.play_arrow_rounded,
              color: game.color,
              height: 60,
              fontSize: 18,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    },
  );
}

/// 5. OYUN SEÇİMİ – Tam ekran olarak da açılabilir.
class GameSelectScreen extends StatelessWidget {
  const GameSelectScreen({
    super.key,
    required this.profile,
    this.initialThemeId,
    this.onGameCompleted,
  });

  final UserProfile? profile;
  final String? initialThemeId;
  final VoidCallback? onGameCompleted;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ForestBackground(
        child: SafeArea(
          child: GameSelectView(
            profile: profile,
            initialThemeId: initialThemeId,
            showBackButton: true,
            onGameCompleted: onGameCompleted,
          ),
        ),
      ),
    );
  }
}

/// "Oyunlar" sekmesi: Tema ve sınıfa göre oyunları sunar, serbest tekrar sağlar.
/// Hiçbir oyun kilitli değildir; öğrenci istediği oyunu özgürce tekrar oynayabilir.
class GameSelectView extends StatefulWidget {
  const GameSelectView({
    super.key,
    required this.profile,
    this.initialThemeId,
    this.showBackButton = false,
    this.onGameCompleted,
  });

  final UserProfile? profile;
  final String? initialThemeId;
  final bool showBackButton;
  final VoidCallback? onGameCompleted;

  @override
  State<GameSelectView> createState() => _GameSelectViewState();
}

class _GameSelectViewState extends State<GameSelectView> {
  late String? _activeThemeId = widget.initialThemeId;

  @override
  void didUpdateWidget(covariant GameSelectView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile?.grade != widget.profile?.grade) {
      _activeThemeId = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grade = widget.profile?.grade ?? 1;
    final character = widget.profile?.avatar ?? 'fox';
    final themes = themesForGrade(grade);
    final filteredGames = gamesForTheme(_activeThemeId);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              if (widget.showBackButton)
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.woodLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.woodDark, width: 2.5),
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
                )
              else
                const SizedBox(width: 48),
              const Expanded(
                child: Center(
                  child: WoodSign('Oyunlar', fontSize: 22),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: grade == 1 ? AppColors.pink : AppColors.green,
                    width: 2,
                  ),
                ),
                child: Text(
                  '$grade. Sınıf',
                  style: AppTheme.font(size: 13, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),

        // Tema filtre çipleri (Tema ve sınıfa göre serbest tekrar!)
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            children: [
              _ThemeFilterChip(
                label: 'Tümü',
                selected: _activeThemeId == null,
                color: AppColors.orange,
                onTap: () => setState(() => _activeThemeId = null),
              ),
              for (final t in themes) ...[
                const SizedBox(width: 8),
                _ThemeFilterChip(
                  label: '${t.order}. Tema',
                  selected: _activeThemeId == t.id,
                  color: t.color,
                  onTap: () => setState(() => _activeThemeId = t.id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
            children: [
              for (final game in filteredGames) ...[
                _GameActivityCard(
                  game: game,
                  grade: grade,
                  onTap: () => launchGameActivity(
                    context,
                    profile: widget.profile,
                    game: game,
                    onCompleted: widget.onGameCompleted,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 4),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FoxMascot(
                      character: character,
                      size: 90,
                      pose: FoxPose.cheer,
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.pinkDark,
                      size: 26,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeFilterChip extends StatelessWidget {
  const _ThemeFilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withAlpha(230),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Colors.white : Colors.white.withAlpha(180),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 16, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTheme.font(
                size: 13.5,
                weight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameActivityCard extends StatefulWidget {
  const _GameActivityCard({
    required this.game,
    required this.grade,
    required this.onTap,
  });

  final GameInfo game;
  final int grade;
  final VoidCallback onTap;

  @override
  State<_GameActivityCard> createState() => _GameActivityCardState();
}

class _GameActivityCardState extends State<_GameActivityCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final tint = AppColors.pastelOf(g.color);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.white,
              Color.lerp(tint, Colors.white, 0.35)!,
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white, width: 3.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowOf(g.color).withAlpha(95),
              offset: Offset(0, _pressed ? 1 : 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            GameArt(kind: g.kind, size: 74),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.title,
                    style: AppTheme.font(size: 20, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    g.subtitleFor(widget.grade),
                    style: AppTheme.font(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AppColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: AppColors.shadowOf(g.color),
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}