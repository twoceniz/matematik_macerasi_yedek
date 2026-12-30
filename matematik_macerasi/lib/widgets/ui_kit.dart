import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Ahşap tabela görünümlü başlık.
class WoodSign extends StatelessWidget {
  const WoodSign(this.text, {super.key, this.fontSize = 22});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.woodLight, AppColors.wood],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.woodDark, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38A86A2C),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTheme.font(
          size: fontSize,
          weight: FontWeight.w700,
          color: AppColors.woodText,
          height: 1.15,
        ),
      ),
    );
  }
}

/// Büyük, renkli, gölgeli 3B çocuk butonu (dokunma alanı >= 64px).
class BigButton extends StatefulWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.orange,
    this.icon,
    this.height = 68,
    this.fontSize = 24,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final double height;
  final double fontSize;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shadow = AppColors.shadowOf(widget.color);
    const depth = 6.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.lightImpact();
        widget.onTap?.call();
      },
      child: SizedBox(
        height: widget.height + depth,
        child: Stack(
          children: [
            Positioned.fill(
              top: depth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: shadow,
                  borderRadius: BorderRadius.circular(widget.height / 2),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              left: 0,
              right: 0,
              top: _pressed ? depth : 0,
              height: widget.height,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  border: Border.all(color: Colors.white.withAlpha(170), width: 2),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(widget.color, Colors.white, 0.2)!,
                      widget.color,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: widget.fontSize + 8),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      widget.label,
                      style: AppTheme.font(
                        size: widget.fontSize,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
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

/// Yuvarlak köşeli, beyaz çerçeveli pastel menü kartı.
class PastelMenuCard extends StatefulWidget {
  const PastelMenuCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.iconColor,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color? iconColor;
  final VoidCallback onTap;

  @override
  State<PastelMenuCard> createState() => _PastelMenuCardState();
}

class _PastelMenuCardState extends State<PastelMenuCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pastel = AppColors.pastelOf(widget.color);
    final accent = widget.iconColor ?? AppColors.shadowOf(widget.color);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(pastel, Colors.white, 0.35)!,
              Color.lerp(widget.color, Colors.white, 0.35)!,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowOf(widget.color).withAlpha(110),
              offset: Offset(0, _pressed ? 1 : 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, size: 38, color: accent),
            const SizedBox(height: 6),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: AppTheme.font(
                size: 18,
                weight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sağ üstteki yıldız sayacı rozeti.
class StarChip extends StatelessWidget {
  const StarChip({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.star, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x1F384052), offset: Offset(0, 3), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.star, size: 28),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: AppTheme.font(size: 20, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}