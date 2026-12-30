import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'fox_mascot.dart';

const avatarIds = ['fox', 'panda', 'rabbit', 'bear'];

const avatarLabels = {
  'fox': 'Tilki',
  'panda': 'Panda',
  'rabbit': 'Tavşan',
  'bear': 'Ayı',
};

const avatarBackgrounds = {
  'fox': Color(0xFFFFE5C4),
  'panda': Color(0xFFE3F1FC),
  'rabbit': Color(0xFFFDE4EB),
  'bear': Color(0xFFF3E4D2),
};

/// Profil karakteri rozeti – büyük maskotla birebir aynı yüz ve yeşil atkıyı kullanır.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.avatar,
    this.size = 64,
    this.selected = false,
    this.isSquareCard = false,
  });

  final String avatar;
  final double size;
  final bool selected;
  final bool isSquareCard;

  @override
  Widget build(BuildContext context) {
    final bg = avatarBackgrounds[avatar] ?? const Color(0xFFFFE5C4);
    final borderColor = selected ? AppColors.orange : Colors.white;

    return Semantics(
      label: '${avatarLabels[avatar] ?? 'Tilki'} karakteri',
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.06),
        decoration: BoxDecoration(
          color: bg,
          shape: isSquareCard ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: isSquareCard ? BorderRadius.circular(size * 0.28) : null,
          border: Border.all(
            color: borderColor,
            width: selected ? 4 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.orangeDark.withAlpha(110)
                  : const Color(0x22384052),
              offset: const Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: FoxMascot(
          character: avatar,
          size: size * 0.86,
          headOnly: true,
          animate: false,
        ),
      ),
    );
  }
}
