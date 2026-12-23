import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Tappable surface with press feedback, pointer cursor, keyboard activation
/// and a visible highlight focus ring.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final Duration duration;
  final BorderRadius? focusRadius;
  final String? semanticLabel;
  final bool? selected;
  final bool semanticButton;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.98,
    this.duration = AppMotion.fast,
    this.focusRadius,
    this.semanticLabel,
    this.selected,
    this.semanticButton = true,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _activate() {
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null || widget.onLongPress != null;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget surface = AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1,
      duration: reduceMotion ? Duration.zero : widget.duration,
      curve: Curves.easeOutCubic,
      child: widget.child,
    );

    if (_focused) {
      surface = Stack(
        children: [
          surface,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius:
                      widget.focusRadius ??
                      BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.highlight, width: 2),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final focused = FocusableActionDetector(
      enabled: interactive,
      mouseCursor: interactive
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onShowFocusHighlight: (value) {
        if (_focused != value) setState(() => _focused = value);
      },
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _activate();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: interactive ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: surface,
      ),
    );

    if (!widget.semanticButton &&
        widget.semanticLabel == null &&
        widget.selected == null) {
      return focused;
    }

    return Semantics(
      button: widget.semanticButton && interactive,
      enabled: interactive,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: focused,
    );
  }
}
