import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// TMDB vote average printed as a number, not a star icon.
class RatingMark extends StatelessWidget {
  final double rating;
  final bool overlay;

  const RatingMark({super.key, required this.rating, this.overlay = true});

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) {
      if (overlay) return const SizedBox.shrink();
      return Text('Not rated yet', style: AppType.meta);
    }

    if (!overlay) {
      return Text(
        '${rating.toStringAsFixed(1)} / 10',
        style: AppType.meta.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.canvas.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Text(
        rating.toStringAsFixed(1),
        style: AppType.meta.copyWith(
          color: AppColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
  }
}
