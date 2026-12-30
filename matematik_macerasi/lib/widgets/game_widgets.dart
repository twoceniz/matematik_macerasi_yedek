import 'package:flutter/material.dart';

import '../data/math_content.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'fox_mascot.dart';
import 'game_art.dart';
import 'ui_kit.dart';

/// Tüm oyun ekranlarında ortak kullanılan parçalar
/// (Tren, Elma Ağacı ve sonraki oyunlar aynı görünümü paylaşır).

/// Üst bar: Geri butonu + Ahşap tabela başlık + Sesli Oku (TTS) butonu
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.title,
    required this.onSpeak,
  });

  final String title;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          RoundWoodButton(
            icon: Icons.arrow_back_rounded,
            label: 'Geri',
            onTap: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Center(child: WoodSign(title, fontSize: 20)),
          ),
          RoundWoodButton(
            icon: Icons.volume_up_rounded,
            label: 'Sesli Oku',
            onTap: onSpeak,
          ),
        ],
      ),
    );
  }
}

/// Tur ilerleme çubuğu + canlı ivmeölçer sensör rozeti
class RoundProgressRow extends StatelessWidget {
  const RoundProgressRow({
    super.key,
    required this.round,
    required this.totalRounds,
    required this.color,
    required this.sensorActive,
    required this.sensorIdleLabel,
    required this.sensorActiveLabel,
  });

  final int round;
  final int totalRounds;
  final Color color;
  final bool sensorActive;
  final String sensorIdleLabel;
  final String sensorActiveLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: round / totalRounds,
                minHeight: 11,
                backgroundColor: Colors.white.withAlpha(190),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$round / $totalRounds',
            style: AppTheme.font(size: 14, weight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color:
                  sensorActive ? AppColors.green : Colors.white.withAlpha(225),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  sensorActive
                      ? Icons.check_circle_rounded
                      : Icons.screen_rotation_rounded,
                  size: 15,
                  color: sensorActive ? Colors.white : AppColors.orangeDark,
                ),
                const SizedBox(width: 4),
                Text(
                  sensorActive ? sensorActiveLabel : sensorIdleLabel,
                  style: AppTheme.font(
                    size: 11.5,
                    weight: FontWeight.w700,
                    color: sensorActive ? Colors.white : AppColors.textSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kısa soru / yönerge kartı
class PromptCard extends StatelessWidget {
  const PromptCard({super.key, required this.text, this.subText});

  final String text;
  final String? subText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(242),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x16384052),
              offset: Offset(0, 4),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTheme.font(
                size: 16.5,
                weight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            if (subText != null) ...[
              const SizedBox(height: 4),
              Text(
                subText!,
                textAlign: TextAlign.center,
                style: AppTheme.font(size: 12, color: AppColors.textSoft),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Doğru / Yanlış geri bildirim bandı (Kural: renk + ikon + yazı birlikte!)
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.isCorrect,
    required this.text,
  });

  final bool isCorrect;
  final String text;

  @override
  Widget build(BuildContext context) {
    final dark = isCorrect ? AppColors.greenDark : AppColors.pinkDark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              AppColors.pastelOf(isCorrect ? AppColors.green : AppColors.pink),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dark, width: 2.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : Icons.refresh_rounded,
              color: dark,
              size: 24,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: AppTheme.font(size: 15.5, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seçenek kartının durumu (renk tek başına kullanılmaz; her durumun ikonu vardır)
enum OptionState { locked, idle, wrong, correct }

/// Büyük sayı cevap kartı (dokununca doğrudan kontrol edilir)
class AnswerOptionCard extends StatelessWidget {
  const AnswerOptionCard({
    super.key,
    required this.number,
    required this.state,
    required this.onTap,
  });

  final int number;
  final OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final IconData? icon;
    switch (state) {
      case OptionState.locked:
        bg = Colors.white.withAlpha(150);
        border = Colors.white;
        icon = Icons.lock_rounded;
      case OptionState.idle:
        bg = Colors.white;
        border = Colors.white;
        icon = null;
      case OptionState.wrong:
        bg = AppColors.pastelOf(AppColors.pink);
        border = AppColors.pinkDark;
        icon = Icons.close_rounded;
      case OptionState.correct:
        bg = AppColors.green;
        border = AppColors.greenDark;
        icon = Icons.check_circle_rounded;
    }

    return Semantics(
      button: true,
      label: 'Cevap $number',
      child: GestureDetector(
        onTap: state == OptionState.locked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 68,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 3.5),
            boxShadow: const [
              BoxShadow(color: Color(0x1F384052), offset: Offset(0, 4)),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$number',
                style: AppTheme.font(
                  size: 30,
                  weight: FontWeight.w700,
                  color: state == OptionState.correct
                      ? Colors.white
                      : (state == OptionState.locked
                          ? AppColors.textSoft.withAlpha(140)
                          : AppColors.text),
                ),
              ),
              if (icon != null)
                Positioned(
                  top: 5,
                  right: 7,
                  child: Icon(
                    icon,
                    size: 18,
                    color: state == OptionState.correct
                        ? Colors.white
                        : (state == OptionState.wrong
                            ? AppColors.pinkDark
                            : AppColors.textSoft),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Oyun başındaki tek cümlelik görsel yönerge (uzun konu anlatımı yerine)
class GameIntroOverlay extends StatelessWidget {
  const GameIntroOverlay({
    super.key,
    required this.kind,
    required this.character,
    required this.color,
    required this.sensorText,
    required this.instruction,
    required this.onStart,
  });

  final GameKind kind;
  final String character;
  final Color color;
  final String sensorText;
  final String instruction;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.text.withAlpha(115),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GameArt(kind: kind, size: 88),
                    const SizedBox(width: 12),
                    FoxMascot(
                      character: character,
                      size: 88,
                      pose: FoxPose.point,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.pastelOf(AppColors.orange),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.screen_rotation_rounded,
                        color: AppColors.orangeDark,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          sensorText,
                          style: AppTheme.font(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: AppColors.orangeDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  instruction,
                  textAlign: TextAlign.center,
                  style: AppTheme.font(size: 19, weight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                BigButton(
                  label: 'Oyuna Başla!',
                  icon: Icons.play_arrow_rounded,
                  color: color,
                  height: 62,
                  fontSize: 22,
                  onTap: onStart,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ahşap yuvarlak buton (oyun üst barı)
class RoundWoodButton extends StatelessWidget {
  const RoundWoodButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () {
          DeviceService.instance.vibrateTap();
          onTap();
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.woodLight,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.woodDark, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Color(0x28A86A2C), offset: Offset(0, 3)),
            ],
          ),
          child: Icon(icon, color: AppColors.woodText, size: 25),
        ),
      ),
    );
  }
}

/// Sınıf düzeyine uygun 3 seçenek üretir (doğru cevap + 2 yakın çeldirici).
List<int> buildAnswerOptions(int answer, int grade, int Function(int) randInt) {
  final maxValue = grade == 1 ? 20 : 100;
  final set = <int>{answer};
  final step = grade == 1 ? 1 : (randInt(2) == 0 ? 1 : 10);
  var offset = 1;
  while (set.length < 3) {
    final candidate =
        randInt(2) == 0 ? answer + offset * step : answer - offset * step;
    if (candidate >= 0 && candidate <= maxValue) set.add(candidate);
    offset++;
  }
  return set.toList()..sort();
}

/// Mascot + kısa ipucu balonu (oyun ekranı altı)
class MascotHint extends StatelessWidget {
  const MascotHint({
    super.key,
    required this.character,
    required this.text,
    this.cheer = false,
  });

  final String character;
  final String text;
  final bool cheer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: [
          FoxMascot(
            character: character,
            size: 62,
            pose: cheer ? FoxPose.cheer : FoxPose.think,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(240),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                text,
                style: AppTheme.font(size: 14.5, weight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}