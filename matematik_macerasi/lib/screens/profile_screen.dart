import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_badge.dart';
import '../widgets/forest_background.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';

/// 2. PROFİL EKRANI – Karakter seçimi, takma ad ve sınıf (1. / 2. Sınıf).
/// Kaydedildiğinde sqflite veritabanına yazar.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.existingProfile,
    this.isFirstSetup = true,
  });

  final UserProfile? existingProfile;
  final bool isFirstSetup;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late String _selectedAvatar;
  late int _selectedGrade;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingProfile?.nickname ?? 'Minik Kaşif',
    );
    _selectedAvatar = widget.existingProfile?.avatar ?? 'fox';
    _selectedGrade = widget.existingProfile?.grade ?? 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _cycleAvatar(int delta) {
    HapticFeedback.selectionClick();
    final idx = avatarIds.indexOf(_selectedAvatar);
    setState(() {
      _selectedAvatar = avatarIds[(idx + delta) % avatarIds.length];
    });
  }

  Future<void> _saveAndContinue() async {
    if (_saving) return;
    setState(() => _saving = true);

    final rawName = _nameController.text.trim();
    final nickname = rawName.isEmpty ? 'Minik Kaşif' : rawName;

    final saved = await DatabaseHelper.instance.saveProfile(
      nickname: nickname,
      avatar: _selectedAvatar,
      grade: _selectedGrade,
    );

    if (!mounted) return;
    if (widget.isFirstSetup) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainShell(initialProfile: saved)),
      );
    } else {
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: ForestBackground(
        showTrees: false,
        child: SafeArea(
          child: Column(
            children: [
              // Üst başlık: Geri butonu (düzenleme modundaysa) + Ahşap tabela
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    if (!widget.isFirstSetup)
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x22384052),
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.woodDark,
                            size: 26,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                    const Expanded(
                      child: Center(
                        child: WoodSign('Profilini Oluştur', fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                  child: Column(
                    children: [
                      // Büyük seçili karakter + sağ/sol ok butonları
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ArrowCircleButton(
                            icon: Icons.chevron_left_rounded,
                            label: 'Önceki karakter',
                            onTap: () => _cycleAvatar(-1),
                          ),
                          const SizedBox(width: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: AvatarBadge(
                              key: ValueKey(_selectedAvatar),
                              avatar: _selectedAvatar,
                              size: 124,
                              selected: true,
                            ),
                          ),
                          const SizedBox(width: 18),
                          _ArrowCircleButton(
                            icon: Icons.chevron_right_rounded,
                            label: 'Sonraki karakter',
                            onTap: () => _cycleAvatar(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Karakter seçici 4'lü sıra
                      Text(
                        'Karakterini seç',
                        style: AppTheme.font(size: 19, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (final id in avatarIds)
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedAvatar = id);
                              },
                              child: Column(
                                children: [
                                  AvatarBadge(
                                    avatar: id,
                                    size: 66,
                                    isSquareCard: true,
                                    selected: _selectedAvatar == id,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    avatarLabels[id]!,
                                    style: AppTheme.font(
                                      size: 13,
                                      weight: _selectedAvatar == id
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: _selectedAvatar == id
                                          ? AppColors.orangeDark
                                          : AppColors.textSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Takma ad girişi (cihaz / emülatör Türkçe klavyesiyle doğrudan yazılır)
                      Text(
                        'Adın ne olsun?',
                        style: AppTheme.font(size: 19, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18384052),
                              offset: Offset(0, 4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _nameController,
                          maxLength: 16,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.words,
                          style: AppTheme.font(size: 20, weight: FontWeight.w700),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'Minik Kaşif',
                            prefixIcon: const Icon(
                              Icons.star_rounded,
                              color: AppColors.star,
                              size: 30,
                            ),
                            suffixIcon: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.textSoft,
                              size: 22,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide:
                                  const BorderSide(color: Colors.white, width: 3),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.orange,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sınıf seçimi (1. ve 2. sınıf ayrı)
                      Text(
                        'Hangi sınıftasın?',
                        style: AppTheme.font(size: 19, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _GradeSelectCard(
                              grade: 1,
                              color: AppColors.pink,
                              selected: _selectedGrade == 1,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedGrade = 1);
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _GradeSelectCard(
                              grade: 2,
                              color: AppColors.green,
                              selected: _selectedGrade == 2,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedGrade = 2);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Maceraya Başla / Kaydet butonu
                      BigButton(
                        label: widget.isFirstSetup
                            ? 'Maceraya Başla!'
                            : 'Profilimi Kaydet',
                        icon: widget.isFirstSetup
                            ? Icons.rocket_launch_rounded
                            : Icons.check_rounded,
                        color: AppColors.orange,
                        height: 68,
                        fontSize: 23,
                        onTap: _saving ? null : _saveAndContinue,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArrowCircleButton extends StatelessWidget {
  const _ArrowCircleButton({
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
        onTap: onTap,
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
          child: Icon(icon, color: AppColors.woodText, size: 30),
        ),
      ),
    );
  }
}

class _GradeSelectCard extends StatelessWidget {
  const _GradeSelectCard({
    required this.grade,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final int grade;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? color : AppColors.pastelOf(color);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? Colors.white : Colors.white.withAlpha(210),
            width: selected ? 4 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowOf(color).withAlpha(selected ? 150 : 80),
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              '$grade.',
              style: AppTheme.font(
                size: 34,
                weight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.text,
                height: 1.0,
              ),
            ),
            Text(
              'Sınıf',
              style: AppTheme.font(
                size: 18,
                weight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.star_rounded,
                  color: selected ? Colors.white : AppColors.starDark,
                  size: 24,
                ),
                if (selected) ...[
                  const SizedBox(width: 4),
                  Text(
                    'Seçildi',
                    style: AppTheme.font(
                      size: 13,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
