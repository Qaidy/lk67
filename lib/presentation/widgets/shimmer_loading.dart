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
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceRaised,
      highlightColor: AppColors.surfaceHighest,
      period: const Duration(milliseconds: 1400),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroH = (size.height * 0.72).clamp(520.0, 700.0);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ShimmerBox(width: size.width, height: heroH, radius: 0),
              Positioned(
                left: 20,
                right: 20,
                bottom: 34,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBox(width: 92, height: 20, radius: 7),
                    SizedBox(height: 16),
                    ShimmerBox(width: 260, height: 34, radius: 8),
                    SizedBox(height: 10),
                    ShimmerBox(width: 210, height: 14, radius: 6),
                    SizedBox(height: 22),
                    Row(
                      children: [
                        ShimmerBox(width: 132, height: 46, radius: 99),
                        SizedBox(width: 10),
                        ShimmerBox(width: 104, height: 46, radius: 99),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ShimmerBox(width: 150, height: 18, radius: 6),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 248,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) =>
                  const ShimmerBox(width: 134, height: 226, radius: 14),
            ),
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ShimmerBox(width: 120, height: 18, radius: 6),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 248,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) =>
                  const ShimmerBox(width: 134, height: 226, radius: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sliver version of a poster grid placeholder.
class MovieGridShimmerSliver extends StatelessWidget {
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsets padding;

  const MovieGridShimmerSliver({
    super.key,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.54,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 32),
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 12,
          mainAxisSpacing: 18,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, _) => const ShimmerBox(
            width: double.infinity,
            height: double.infinity,
            radius: 14,
          ),
          childCount: crossAxisCount * 4,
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
          ShimmerBox(width: w, height: 340, radius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ShimmerBox(width: 104, height: 156, radius: 14),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(width: 200, height: 26, radius: 7),
                          SizedBox(height: 12),
                          ShimmerBox(width: 140, height: 14, radius: 6),
                          SizedBox(height: 12),
                          ShimmerBox(width: 110, height: 14, radius: 6),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 28),
                Row(
                  children: [
                    ShimmerBox(width: 150, height: 46, radius: 99),
                    SizedBox(width: 10),
                    ShimmerBox(width: 120, height: 46, radius: 99),
                  ],
                ),
                SizedBox(height: 30),
                ShimmerBox(width: double.infinity, height: 78, radius: 16),
                SizedBox(height: 26),
                ShimmerBox(width: 120, height: 18, radius: 6),
                SizedBox(height: 12),
                ShimmerBox(width: double.infinity, height: 14, radius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: double.infinity, height: 14, radius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 240, height: 14, radius: 6),
                SizedBox(height: 30),
                ShimmerBox(width: 160, height: 18, radius: 6),
                SizedBox(height: 14),
                ShimmerBox(width: double.infinity, height: 120, radius: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
