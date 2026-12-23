import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

enum ActionTone {
  /// Electric-blue gradient CTA, the primary action on a screen.
  primary,

  /// Transparent secondary action with a hairline border.
  outline,
}

/// 44px action control with 8px radius. The primary tone carries the only
/// brand gradient in the interface.
class PrimaryAction extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expanded;
  final double height;
  final ActionTone tone;
  final EdgeInsetsGeometry padding;

  const PrimaryAction({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height = AppSizes.primaryControlHeight,
    this.tone = ActionTone.primary,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  @override
  State<PrimaryAction> createState() => _PrimaryActionState();
}

class _PrimaryActionState extends State<PrimaryAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final isOutline = widget.tone == ActionTone.outline;

    final Color foreground = isOutline
        ? (enabled ? AppColors.ink : AppColors.inkDisabled)
        : (enabled ? AppColors.ink : AppColors.inkDisabled);

    final Decoration decoration;
    if (isOutline) {
      decoration = BoxDecoration(
        color: _hovered && enabled
            ? AppColors.ink.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: enabled ? AppColors.hairlineMid : AppColors.hairlineSoft,
          width: 1,
        ),
      );
    } else if (enabled) {
      decoration = BoxDecoration(
        gradient: _hovered
            ? AppColors.ctaGradientHover
            : AppColors.ctaGradient,
        borderRadius: BorderRadius.circular(AppRadii.md),
      );
    } else {
      decoration = BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.hairlineSoft, width: 1),
      );
    }

    return MouseRegion(
      cursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: enabled ? (_) => setState(() => _hovered = false) : null,
      child: Pressable(
        onTap: widget.onPressed,
        semanticLabel: widget.label,
        focusRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          height: widget.height,
          padding: widget.padding,
          decoration: decoration,
          child: Row(
            mainAxisSize:
                widget.expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 20, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.button.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
