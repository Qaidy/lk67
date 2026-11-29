import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'tmdb_image.dart';

/// Displays a TMDB backdrop in full, without cropping it.
///
/// Backdrops are 16:9 while banners are often taller (or wider), so
/// [BoxFit.cover] cuts a large part of the photo. This widget keeps the
/// whole photo visible with [BoxFit.contain] and fills the leftover space
/// with a dimmed, blurred copy of the same photo so the banner still looks
/// full-bleed.
class BannerBackdrop extends StatelessWidget {
  final String imageUrl;
  final Alignment alignment;
  final IconData fallbackIcon;

  const BannerBackdrop({
    super.key,
    required this.imageUrl,
    this.alignment = Alignment.center,
    this.fallbackIcon = Icons.movie_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isEmpty)
            const ColoredBox(color: AppColors.surfaceRaised)
          else ...[
            // Ambient background: the same photo, cropped but blurred and
            // heavily dimmed so the uncropped photo below stands out.
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: TmdbImage(imageUrl: imageUrl, fit: BoxFit.cover),
            ),
            ColoredBox(color: AppColors.background.withValues(alpha: 0.72)),
          ],
          // The actual, uncropped photo.
          TmdbImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            alignment: alignment,
            fallbackIcon: fallbackIcon,
          ),
        ],
      ),
    );
  }
}
