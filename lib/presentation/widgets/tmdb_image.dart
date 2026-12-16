import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class TmdbImage extends StatelessWidget {
  final String imageUrl;
  final String? fallbackUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final bool showFade;
  final int? memCacheWidth;

  const TmdbImage({
    super.key,
    required this.imageUrl,
    this.fallbackUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.fallbackIcon = Icons.movie_outlined,
    this.showFade = true,
    this.memCacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    final primary = imageUrl.trim();
    final fallback = fallbackUrl?.trim() ?? '';
    final fallbackAvailable = fallback.isNotEmpty && fallback != primary;

    Widget child;
    if (primary.isEmpty && !fallbackAvailable) {
      child = _fallback();
    } else {
      child = _networkImage(
        primary.isEmpty ? fallback : primary,
        allowFallback: fallbackAvailable && primary.isNotEmpty,
        fallbackUrl: fallback,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _networkImage(
    String url, {
    required bool allowFallback,
    required String fallbackUrl,
  }) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      memCacheWidth: memCacheWidth,
      fadeInDuration: showFade
          ? const Duration(milliseconds: 260)
          : Duration.zero,
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholder: (context, url) => _placeholder(),
      errorWidget: (context, url, error) {
        if (allowFallback) {
          return _networkImage(
            fallbackUrl,
            allowFallback: false,
            fallbackUrl: fallbackUrl,
          );
        }
        return _fallback();
      },
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceRaised, AppColors.surfaceHighest],
        ),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceRaised, AppColors.surfaceHighest],
        ),
      ),
      child: Center(
        child: Icon(fallbackIcon, color: AppColors.textDisabled, size: 26),
      ),
    );
  }
}
