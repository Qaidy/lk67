import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Rating pill — ★ 8.4. Two sizes: compact (on posters) and large (detail).
class RatingBadge extends StatelessWidget {
  final double rating;
  final bool compact;
  final bool large;

  const RatingBadge({
    super.key,
    required this.rating,
    this.compact = true,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasRating = rating > 0;
    final label = hasRating ? rating.toStringAsFixed(1) : 'NR';
    final isLarge = large;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : (compact ? 7 : 10),
        vertical: isLarge ? 6 : (compact ? 3.5 : 5),
      ),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(isLarge ? 10 : 7),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.6,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: hasRating ? AppColors.gold : AppColors.textDisabled,
            size: isLarge ? 17 : (compact ? 12 : 15),
          ),
          SizedBox(width: isLarge ? 4 : 3),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isLarge ? 14 : (compact ? 11.5 : 13),
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}
