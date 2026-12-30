import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../services/device_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/forest_background.dart';
import '../widgets/fox_mascot.dart';
import '../widgets/ui_kit.dart';

/// 10. SONUÇ EKRANI – Yıldızlar, doğru sayısı, kazanılan MEB kodları ve teşvik.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.profile,
    required this.gameTitle,
    required this.correctCount,
    required this.totalCount,
    required this.earnedStars,
    required this.outcomeCodes,
    required this.onReplay,
  });

  final UserProfile? profile;
  final String gameTitle;
  final int correctCount;
  final int totalCount;
  final int earnedStars;
  final List<String> outcomeCodes;
  final VoidCallback onReplay;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    final msg = widget.earnedStars == 3
        ? 'Harika iş çıkardın! Üç yıldız kazandın!'
        : 'Tebrikler! ${widget.earnedStars} yıldız kazandın!';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeviceService.instance.speak(msg);
    });
  }

  @override
  void dispose() {
    DeviceService.instance.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.profile?.avatar ?? 'fox';
    final bannerTitle =
        widget.earnedStars >= 2 ? 'Harika İş Çıkardın!' : 'Çok İyi Denedin!';

    return Scaffold(
      body: ForestBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Column(
              children: [
                // Sol üst geri butonu
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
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
                ),
                const SizedBox(height: 6),

                // Ahşap kutlama tabelası
                WoodSign(bannerTitle, fontSize: 24),

                // Ortada sevinen seçili maskot + 3 büyük yıldız + skor
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FoxMascot(
                            character: character,
                            size: 155,
                            pose: FoxPose.cheer,
                          ),
                          const SizedBox(height: 10),

                          // Animasyonlu 3 büyük yıldız
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.4, end: 1.0),
                            duration: const Duration(milliseconds: 550),
                            curve: Curves.elasticOut,
                            builder: (_, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (i) {
                                final filled = i < widget.earnedStars;
                                final size = i == 1 ? 68.0 : 56.0;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: size,
                                    color: filled
                                        ? AppColors.star
                                        : AppColors.locked,
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Doğru sayısı ve kazanılan yıldız özeti
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(240),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${widget.correctCount} / ${widget.totalCount} doğru',
                                  style: AppTheme.font(
                                    size: 26,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.greenDark,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '+${widget.earnedStars} Yıldız Profiline Eklendi!',
                                      style: AppTheme.font(
                                        size: 15,
                                        weight: FontWeight.w700,
                                        color: AppColors.greenDark,
                                      ),
                                    ),
                                  ],
                                ),
                                if (widget.outcomeCodes.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      for (final code in widget.outcomeCodes)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.pastelOf(
                                              AppColors.blue,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            code,
                                            style: AppTheme.font(
                                              size: 11.5,
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Tekrar Oyna & Ana Sayfaya Dön butonları (Tasarım görseli 10. ekran)
                BigButton(
                  label: 'Tekrar Oyna',
                  icon: Icons.refresh_rounded,
                  color: AppColors.orange,
                  height: 64,
                  fontSize: 22,
                  onTap: widget.onReplay,
                ),
                const SizedBox(height: 12),
                BigButton(
                  label: 'Ana Sayfaya Dön',
                  icon: Icons.home_rounded,
                  color: AppColors.green,
                  height: 64,
                  fontSize: 22,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}