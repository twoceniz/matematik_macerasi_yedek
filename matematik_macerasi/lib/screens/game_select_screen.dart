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

/// 5. OYUN SEÇİMİ – Tam ekran olarak (Temalar haritasından tıklanınca) açılır.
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

  Future<void> _onGameTapped(BuildContext context, GameInfo game) async {
    HapticFeedback.lightImpact();

    if (game.kind == GameKind.appleAdd || game.kind == GameKind.appleSub) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => AppleTreeGameScreen(
            profile: widget.profile,
            game: game,
            isSubtraction: game.kind == GameKind.appleSub,
          ),
        ),
      );
      widget.onGameCompleted?.call();
      return;
    }

    final grade = widget.profile?.grade ?? 1;
    final codes = game.outcomeCodesFor(grade);

    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final character = widget.profile?.avatar ?? 'fox';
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
                label: 'Sıradaki Adımda Oynayacağız!',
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

  @override
  Widget build(BuildContext context) {
    final grade = widget.profile?.grade ?? 1;
    final character = widget.profile?.avatar ?? 'fox';
    final filteredGames = gamesForTheme(_activeThemeId);
    final activeTheme = findThemeById(_activeThemeId);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
                  child: WoodSign('Oyun Seç', fontSize: 22),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

        if (activeTheme != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(235),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    activeTheme.icon,
                    size: 18,
                    color: AppColors.shadowOf(activeTheme.color),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      activeTheme.officialName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(size: 13.5, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _activeThemeId = null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pastelOf(AppColors.orange),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tüm Oyunlar',
                        style: AppTheme.font(
                          size: 12,
                          weight: FontWeight.w700,
                          color: AppColors.orangeDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            children: [
              for (final game in filteredGames) ...[
                _GameActivityCard(
                  game: game,
                  grade: grade,
                  onTap: () => _onGameTapped(context, game),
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
                      size: 92,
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
                Icons.chevron_right_rounded,
                color: AppColors.shadowOf(g.color),
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}