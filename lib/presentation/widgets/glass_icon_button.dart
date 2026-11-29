import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// Circular translucent button used on top of artwork.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final Color? background;
  final bool active;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 42,
    this.iconSize = 20,
    this.iconColor,
    this.background,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onTap: onPressed,
      pressedScale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color:
              background ??
              AppColors.background.withValues(alpha: active ? 0.28 : 0.55),
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? AppColors.accent.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.14),
            width: 0.8,
          ),
        ),
        child: Icon(
          icon,
          size: iconSize,
          color:
              iconColor ??
              (active ? AppColors.accentBright : AppColors.textPrimary),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
