import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'tmdb_image.dart';

/// Displays a TMDB backdrop in full 16:9 without cropping it.
///
/// Uses pure gradient edge fades directly to [AppColors.background] instead of
/// `ShaderMask`/`ImageFiltered` offscreen layers, ensuring deterministic
/// rendering across all Flutter backends without seams or clipping.
class BannerBackdrop extends StatelessWidget {
  final String imageUrl;
  final String? fallbackUrl;
  final Alignment portraitAlignment;
  final Alignment landscapeAlignment;
  final EdgeInsets portraitPadding;
  final IconData fallbackIcon;
  final int? memCacheWidth;
  final bool featherEdges;

  const BannerBackdrop({
    super.key,
    required this.imageUrl,
    this.fallbackUrl,
    this.portraitAlignment = Alignment.topCenter,
    this.landscapeAlignment = Alignment.center,
    this.portraitPadding = EdgeInsets.zero,
    this.fallbackIcon = Icons.movie_outlined,
    this.memCacheWidth,
    this.featherEdges = true,
  });

  @override
  Widget build(BuildContext context) {
    final primary = imageUrl.trim();
    final fallback = fallbackUrl?.trim() ?? '';
    final hasPrimary = primary.isNotEmpty;
    final hasAnyImage = hasPrimary || fallback.isNotEmpty;

    return ColoredBox(
      color: AppColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedHeight = constraints.maxHeight.isFinite &&
              constraints.maxHeight > 0;
          final aspect = hasBoundedHeight
              ? constraints.maxWidth / constraints.maxHeight
              : 1.0;
          final isTallerThanBackdrop = !hasBoundedHeight || aspect < 1.65;
          final effectiveAlignment = isTallerThanBackdrop
              ? portraitAlignment
              : landscapeAlignment;

          final imageChild = hasPrimary
              ? TmdbImage(
                  imageUrl: primary,
                  fallbackUrl: fallback,
                  fit: BoxFit.cover,
                  fallbackIcon: fallbackIcon,
                  memCacheWidth: memCacheWidth,
                )
              : TmdbImage(
                  imageUrl: fallback,
                  fit: BoxFit.contain,
                  fallbackIcon: fallbackIcon,
                  memCacheWidth: memCacheWidth,
                );

          final framedImage = AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!hasAnyImage)
                  const ColoredBox(color: AppColors.surfaceRaised)
                else ...[
                  imageChild,
                  if (featherEdges) ...[
                    // Vertical fade to background (melts top & bottom cleanly).
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.background.withValues(alpha: 0.72),
                            Colors.transparent,
                            Colors.transparent,
                            AppColors.background.withValues(alpha: 0.82),
                            AppColors.background,
                          ],
                          stops: const [0.0, 0.14, 0.56, 0.88, 1.0],
                        ),
                      ),
                    ),
                    // Subtle side vignette; stronger on left when right-aligned.
                    if (!isTallerThanBackdrop)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              AppColors.background,
                              Colors.transparent,
                              Colors.transparent,
                              AppColors.background,
                            ],
                            stops: effectiveAlignment.x > 0.1
                                ? const [0.0, 0.24, 0.86, 1.0]
                                : const [0.0, 0.12, 0.88, 1.0],
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            ),
          );

          Widget positioned = Align(
            alignment: effectiveAlignment,
            child: framedImage,
          );

          if (isTallerThanBackdrop && portraitPadding != EdgeInsets.zero) {
            positioned = Padding(
              padding: portraitPadding,
              child: positioned,
            );
          }

          return Stack(
            fit: isTallerThanBackdrop && !hasBoundedHeight
                ? StackFit.loose
                : StackFit.expand,
            children: [
              // Ambient cinema glow behind the uncropped frame.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: isTallerThanBackdrop
                          ? const Alignment(0, -0.5)
                          : const Alignment(0.35, 0),
                      radius: 1.05,
                      colors: [
                        AppColors.accent.withValues(alpha: 0.12),
                        AppColors.background,
                      ],
                    ),
                  ),
                ),
              ),
              positioned,
            ],
          );
        },
      ),
    );
  }
}
