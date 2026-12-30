import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../data/math_content.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/ui_kit.dart';
import 'game_select_screen.dart';

/// 4. MATEMATİK TEMALARI – Resmî MEB Türkiye Yüzyılı Maarif Modeli Temaları.
/// 1. sınıfta 7 tema, 2. sınıfta 6 tema kıvrımlı orman patikasında ayrı gösterilir.
class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key, required this.profile});

  final UserProfile? profile;

  void _showOutcomesSheet(BuildContext context, MathThemeItem theme) {
    HapticFeedback.selectionClick();
    final outcomes = outcomesForTheme(theme.id);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                theme.officialName,
                textAlign: TextAlign.center,
                style: AppTheme.font(size: 19, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'MEB Öğrenme Çıktıları (${outcomes.length} Kazanım)',
                style: AppTheme.font(size: 14, color: AppColors.textSoft),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: outcomes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final o = outcomes[idx];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pastelOf(theme.color),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              o.code,
                              style: AppTheme.font(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              o.title,
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              BigButton(
                label: 'Bu Temanın Oyunlarına Git',
                icon: Icons.sports_esports_rounded,
                color: theme.color,
                height: 58,
                fontSize: 18,
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameSelectScreen(
                        profile: profile,
                        initialThemeId: theme.id,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final grade = profile?.grade ?? 1;
    final character = profile?.avatar ?? 'fox';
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
                        child: WoodSign('Matematik\nTemaları', fontSize: 20),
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
                    const stepHeight = 158.0;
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
                                child: _ThemeMedallion(
                                  theme: themes[i],
                                  outcomeCount:
                                      outcomesForTheme(themes[i].id).length,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => GameSelectScreen(
                                          profile: profile,
                                          initialThemeId: themes[i].id,
                                        ),
                                      ),
                                    );
                                  },
                                  onInfoTap: () =>
                                      _showOutcomesSheet(context, themes[i]),
                                ),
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
}

class _ThemeMedallion extends StatelessWidget {
  const _ThemeMedallion({
    required this.theme,
    required this.outcomeCount,
    required this.onTap,
    required this.onInfoTap,
  });

  final MathThemeItem theme;
  final int outcomeCount;
  final VoidCallback onTap;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    final pastel = AppColors.pastelOf(theme.color);
    const diameter = 150.0;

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
                      size: 15.5,
                      weight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: onInfoTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(220),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 12,
                            color: AppColors.textSoft,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '$outcomeCount kazanım',
                            style: AppTheme.font(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AppColors.textSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: AppColors.star, size: 18),
                      Icon(Icons.star_rounded, color: AppColors.star, size: 20),
                      Icon(Icons.star_rounded, color: AppColors.star, size: 18),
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
          i.isEven ? 24 + 75 : size.width - 24 - 75,
          16 + i * stepHeight + 75,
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