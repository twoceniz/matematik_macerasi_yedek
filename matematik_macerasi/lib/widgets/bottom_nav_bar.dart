import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Sabit alt navigasyon: Ana Sayfa · Oyunlar · İlerlemem · Veli
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (label: 'Ana Sayfa', icon: Icons.home_rounded, color: AppColors.orangeDark),
    (label: 'Oyunlar', icon: Icons.sports_esports_rounded, color: AppColors.greenDark),
    (label: 'İlerlemem', icon: Icons.bar_chart_rounded, color: AppColors.blueDark),
    (label: 'Veli', icon: Icons.people_alt_rounded, color: AppColors.purpleDark),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: Colors.white, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Color(0x22384052),
            blurRadius: 14,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final selected = i == currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: selected
                              ? item.color.withAlpha(35)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          item.icon,
                          size: 30,
                          color: selected ? item.color : AppColors.textSoft,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: AppTheme.font(
                          size: 13,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected ? item.color : AppColors.textSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}