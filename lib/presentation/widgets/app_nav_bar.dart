import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

class NavDestination {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavDestination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Flat bottom navigation: canvas ground, hairline top edge, ink active label
/// marked by a 2px rule. No blur, no floating pill, no glow.
class AppNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final int watchlistCount;

  static const destinations = <NavDestination>[
    NavDestination(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    NavDestination(
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
      label: 'Discover',
    ),
    NavDestination(
      icon: Icons.search_rounded,
      activeIcon: Icons.search_rounded,
      label: 'Search',
    ),
    NavDestination(
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'Watchlist',
    ),
  ];

  const AppNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    this.watchlistCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(
          top: BorderSide(color: AppColors.hairlineSoft, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.navMaxWidth),
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Expanded(
                      child: _NavItem(
                        destination: destinations[i],
                        selected: index == i,
                        badgeCount: i == 3 ? watchlistCount : 0,
                        onTap: () => onChanged(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final NavDestination destination;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.selected,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final semanticLabel = badgeCount > 0
        ? '${destination.label}, $badgeCount saved'
        : destination.label;

    return Tooltip(
      message: destination.label,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.96,
        selected: selected,
        semanticLabel: semanticLabel,
        focusRadius: BorderRadius.circular(AppRadii.md),
        child: Column(
          children: [
            AnimatedContainer(
              duration: reduceMotion ? Duration.zero : AppMotion.base,
              curve: Curves.easeOutCubic,
              height: 2,
              width: 28,
              color: selected ? AppColors.ink : Colors.transparent,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected
                            ? destination.activeIcon
                            : destination.icon,
                        size: 22,
                        color: selected
                            ? AppColors.ink
                            : AppColors.inkMuted,
                      ),
                      if (badgeCount > 0)
                        Positioned(
                          top: -5,
                          right: -14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.ink,
                              borderRadius: BorderRadius.circular(
                                AppRadii.control,
                              ),
                            ),
                            child: Text(
                              badgeCount > 99 ? '99+' : '$badgeCount',
                              style: const TextStyle(
                                color: AppColors.canvas,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: AppType.meta.copyWith(
                      fontSize: 12,
                      color: selected
                          ? AppColors.ink
                          : AppColors.inkMuted,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
