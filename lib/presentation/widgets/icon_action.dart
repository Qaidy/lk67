import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// Square 44px icon control for search, filters, back, save and remove.
///
/// Set [onArtwork] when the button sits over a photo so it keeps a legible
/// ground; [active] marks a real state such as saved or filters applied.
class IconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
  final double size;
  final double iconSize;
  final bool active;
  final bool onArtwork;
  final Color? iconColor;
  final Color? background;
  final Color? borderColor;

  const IconAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.size = AppSizes.minTouchTarget,
    this.iconSize = 20,
    this.active = false,
    this.onArtwork = false,
    this.iconColor,
    this.background,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final hitSize = size < AppSizes.minTouchTarget
        ? AppSizes.minTouchTarget
        : size;

    final bg =
        background ??
        (active
            ? AppColors.ink
            : onArtwork
            ? AppColors.canvas.withValues(alpha: 0.78)
            : Colors.transparent);
    final edge =
        borderColor ??
        (active
            ? AppColors.ink
            : onArtwork
            ? AppColors.ink.withValues(alpha: 0.28)
            : AppColors.hairlineMid);
    final fg = active
        ? AppColors.canvas
        : iconColor ?? AppColors.ink;

    final button = Pressable(
      onTap: onPressed,
      pressedScale: 0.94,
      semanticLabel: semanticLabel ?? tooltip,
      focusRadius: BorderRadius.circular(AppRadii.md),
      child: SizedBox(
        width: hitSize,
        height: hitSize,
        child: Center(
          child: Container(
            width: hitSize,
            height: hitSize,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: edge, width: 1),
            ),
            child: Icon(icon, size: iconSize, color: fg),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
