import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// Circular translucent button used on top of artwork.
///
/// Guarantees at least a 44x44dp touch target even when [size] is smaller.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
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
    this.semanticLabel,
    this.size = AppSizes.minTouchTarget,
    this.iconSize = 20,
    this.iconColor,
    this.background,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final hitSize = size < AppSizes.minTouchTarget
        ? AppSizes.minTouchTarget
        : size;

    final button = Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? tooltip,
      child: Pressable(
        onTap: onPressed,
        pressedScale: 0.9,
        child: SizedBox(
          width: hitSize,
          height: hitSize,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color:
                    background ??
                    AppColors.background.withValues(alpha: active ? 0.34 : 0.62),
                shape: BoxShape.circle,
                border: Border.all(
                  color: active
                      ? AppColors.accent.withValues(alpha: 0.7)
                      : Colors.white.withValues(alpha: 0.16),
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
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
