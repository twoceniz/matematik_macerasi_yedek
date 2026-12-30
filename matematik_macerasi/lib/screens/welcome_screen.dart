import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// 1. KARŞILAMA EKRANI – Logo, ahşap slogan tabelası, kütük üstünde tilki ve Başlayalım butonu.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _startAdventure(BuildContext context) async {
    final profile = await DatabaseHelper.instance.getActiveProfile();
    if (!context.mounted) return;

    final Widget destination = profile == null
        ? const ProfileScreen(isFirstSetup: true)
        : MainShell(initialProfile: profile);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _openSettingsPreview(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.text,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            'Ayarlar ekranı kendi adımında buraya bağlanacak!',
            style: AppTheme.font(size: 16, color: Colors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ForestBackground(
        child: Stack(
          children: [
            // Uzaktaki masal şatosu (arka tepenin üzerinde durur)
            const Positioned(
              right: 14,
              bottom: 150,
              child: IgnorePointer(child: _FairytaleCastle()),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => _openSettingsPreview(context),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(235),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22384052),
                                offset: Offset(0, 3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.settings_rounded,
                            color: AppColors.purpleDark,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                    const _TitleLogo(),
                    const SizedBox(height: 8),
                    const WoodSign('Oyna • Öğren • Başar!', fontSize: 19),
                    const Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _FoxOnTreeStump(),
                        ),
                      ),
                    ),
                    BigButton(
                      label: 'Başlayalım',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.orange,
                      height: 74,
                      fontSize: 28,
                      onTap: () => _startAdventure(context),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleLogo extends StatelessWidget {
  const _TitleLogo();

  Widget _outlinedWord(String text, Color color, double size) {
    return Stack(
      children: [
        Text(
          text,
          style: AppTheme.font(size: size, weight: FontWeight.w700).copyWith(
            height: 1.05,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 10
              ..strokeJoin = StrokeJoin.round
              ..color = Colors.white,
          ),
        ),
        Text(
          text,
          style: AppTheme.font(
            size: size,
            weight: FontWeight.w700,
            color: color,
            height: 1.05,
          ).copyWith(
            shadows: [
              Shadow(
                color: AppColors.shadowOf(color),
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Matematik Macerası',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _outlinedWord('Matematik', AppColors.orange, 48),
            Transform.translate(
              offset: const Offset(0, -6),
              child: _outlinedWord('Macerası', AppColors.purpleDark, 46),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoxOnTreeStump extends StatelessWidget {
  const _FoxOnTreeStump();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 310,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 4,
            child: Container(
              width: 196,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.wood, AppColors.woodDark],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.woodDark, width: 3.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33384052),
                    offset: Offset(0, 6),
                    blurRadius: 6,
                  ),
                ],
              ),
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 5),
              child: Container(
                width: 168,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.woodLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.wood.withAlpha(180),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 30,
            child: FoxMascot(size: 215, pose: FoxPose.wave),
          ),
        ],
      ),
    );
  }
}

class _FairytaleCastle extends StatelessWidget {
  const _FairytaleCastle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 120,
      child: CustomPaint(painter: _CastlePainter()),
    );
  }
}

class _CastlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wall = Paint()..color = const Color(0xFFDCC6F2).withAlpha(190);
    final tower = Paint()..color = const Color(0xFFCBB0EA).withAlpha(200);
    final roof = Paint()..color = AppColors.pinkDark.withAlpha(195);
    final win = Paint()..color = Colors.white.withAlpha(190);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(20, 58, 52, 56),
        const Radius.circular(6),
      ),
      wall,
    );
    canvas.drawRect(const Rect.fromLTWH(10, 44, 18, 70), tower);
    canvas.drawRect(const Rect.fromLTWH(35, 26, 22, 88), tower);
    canvas.drawRect(const Rect.fromLTWH(64, 48, 18, 66), tower);

    void cone(double cx, double baseY, double halfW, double h) {
      canvas.drawPath(
        Path()
          ..moveTo(cx - halfW, baseY)
          ..lineTo(cx + halfW, baseY)
          ..lineTo(cx, baseY - h)
          ..close(),
        roof,
      );
    }

    cone(19, 44, 12, 22);
    cone(46, 26, 14, 24);
    cone(73, 48, 12, 20);

    for (final o in const [Offset(19, 64), Offset(46, 46), Offset(73, 66)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: o, width: 6, height: 11),
          const Radius.circular(4),
        ),
        win,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}