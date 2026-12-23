import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'icon_action.dart';
import 'lk67_wordmark.dart';

/// 64px top navigation with a centered wordmark and a right-aligned action.
class AppTopBar extends StatelessWidget {
  final Widget? trailing;
  final bool showWordmark;

  const AppTopBar({super.key, this.trailing, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    final gutter = MediaQuery.sizeOf(context).width >= 1200
        ? AppSpacing.gutterWide
        : AppSpacing.gutter;

    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: AppSizes.topBarHeight,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (showWordmark) const Lk67Wordmark(size: 24),
                  if (trailing != null)
                    Align(alignment: Alignment.centerRight, child: trailing!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Default search control for the top bar.
class TopBarSearchAction extends StatelessWidget {
  final VoidCallback? onPressed;

  const TopBarSearchAction({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconAction(
      icon: Icons.search_rounded,
      tooltip: 'Search movies',
      background: Colors.transparent,
      borderColor: Colors.transparent,
      onPressed: onPressed,
    );
  }
}
