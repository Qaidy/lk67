import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_theme.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = AppRadii.md,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return placeholder;
    }
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceElevated,
      highlightColor: AppColors.surfaceRaised,
      period: const Duration(milliseconds: 1400),
      child: placeholder,
    );
  }
}

/// Skeleton that mirrors the Home layout: top bar, artwork band, featured
/// card and programme rows.
class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final gutter = size.width >= 1200
        ? AppSpacing.gutterWide
        : AppSpacing.gutter;
    final bandHeight = size.height < 700 ? 140.0 : 180.0;
    final tileWidth = bandHeight * 2 / 3;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: MediaQuery.paddingOf(context).top + AppSizes.topBarHeight,
            child: Center(
              child: const ShimmerBox(width: 64, height: 22, radius: 6),
            ),
          ),
          SizedBox(
            height: bandHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, _) =>
                  ShimmerBox(width: tileWidth, height: bandHeight),
            ),
          ),
          const SizedBox(height: 24),
          const ShimmerBox(width: 240, height: 42, radius: 6),
          const SizedBox(height: 10),
          const ShimmerBox(width: 180, height: 18, radius: 6),
          const SizedBox(height: 16),
          const ShimmerBox(width: 140, height: 44, radius: 8),
          const SizedBox(height: 24),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: const ShimmerBox(
              width: double.infinity,
              height: 280,
              radius: 8,
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              children: [
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        const ShimmerBox(width: 22, height: 16, radius: 6),
                        const SizedBox(width: 8),
                        const ShimmerBox(width: 52, height: 78, radius: 8),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(width: 180, height: 15, radius: 6),
                              SizedBox(height: 8),
                              ShimmerBox(width: 110, height: 12, radius: 6),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sliver version of a poster grid placeholder.
class MovieGridShimmerSliver extends StatelessWidget {
  final EdgeInsets padding;

  const MovieGridShimmerSliver({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 172,
          childAspectRatio: 0.58,
          crossAxisSpacing: 12,
          mainAxisSpacing: 20,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, _) => const ShimmerBox(
            width: double.infinity,
            height: double.infinity,
            radius: 8,
          ),
          childCount: 12,
        ),
      ),
    );
  }
}

class DetailShimmer extends StatelessWidget {
  const DetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: w, height: 300, radius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ShimmerBox(width: 108, height: 162, radius: 8),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(width: 140, height: 12, radius: 6),
                          SizedBox(height: 12),
                          ShimmerBox(width: 200, height: 28, radius: 6),
                          SizedBox(height: 12),
                          ShimmerBox(width: 110, height: 12, radius: 6),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    ShimmerBox(width: 144, height: 44, radius: 8),
                    SizedBox(width: 10),
                    ShimmerBox(width: 44, height: 44, radius: 8),
                  ],
                ),
                SizedBox(height: 28),
                ShimmerBox(width: double.infinity, height: 132, radius: 8),
                SizedBox(height: 28),
                ShimmerBox(width: 120, height: 24, radius: 6),
                SizedBox(height: 12),
                ShimmerBox(width: double.infinity, height: 14, radius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: double.infinity, height: 14, radius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 240, height: 14, radius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PersonDetailShimmer extends StatelessWidget {
  const PersonDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 72, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 116, height: 156, radius: 8),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(width: 180, height: 26, radius: 6),
                              SizedBox(height: 12),
                              ShimmerBox(width: 90, height: 13, radius: 6),
                              SizedBox(height: 12),
                              ShimmerBox(width: 140, height: 13, radius: 6),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    ShimmerBox(width: 110, height: 24, radius: 6),
                    SizedBox(height: 12),
                    ShimmerBox(width: double.infinity, height: 14, radius: 6),
                    SizedBox(height: 8),
                    ShimmerBox(width: double.infinity, height: 14, radius: 6),
                    SizedBox(height: 8),
                    ShimmerBox(width: 220, height: 14, radius: 6),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
