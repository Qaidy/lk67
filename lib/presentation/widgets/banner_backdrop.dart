import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'tmdb_image.dart';

/// Displays a TMDB backdrop. Wide frames get a full-bleed cover crop; narrow
/// frames keep the 16:9 image uncropped and align it to the top. Scrims only;
/// no glow, no accent tint.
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
          final hasBoundedHeight =
              constraints.maxHeight.isFinite && constraints.maxHeight > 0;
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
                  alignment: effectiveAlignment,
                  fallbackIcon: fallbackIcon,
                  memCacheWidth: memCacheWidth,
                )
              : TmdbImage(
                  imageUrl: fallback,
                  fit: BoxFit.cover,
                  alignment: effectiveAlignment,
                  fallbackIcon: fallbackIcon,
                  memCacheWidth: memCacheWidth,
                );

          if (!isTallerThanBackdrop) {
            return SizedBox.expand(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasAnyImage)
                    const ColoredBox(color: AppColors.surfaceRaised)
                  else
                    imageChild,
                  if (featherEdges) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.background.withValues(alpha: 0.55),
                            Colors.transparent,
                            Colors.transparent,
                            AppColors.background.withValues(alpha: 0.85),
                            AppColors.background,
                          ],
                          stops: const [0.0, 0.16, 0.58, 0.9, 1.0],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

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

          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.background),
                positioned,
              ],
            ),
          );
        },
      ),
    );
  }
}
