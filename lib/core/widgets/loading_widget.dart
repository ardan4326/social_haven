import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SportShimmerLoading extends StatelessWidget {
  final double height;
  final double width;
  final double borderRadius;

  const SportShimmerLoading({
    super.key,
    this.height = 20,
    this.width = double.infinity,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  final double height;

  const ShimmerCard({super.key, this.height = 180});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SportShimmerLoading(
                  height: 48,
                  width: 48,
                  borderRadius: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SportShimmerLoading(height: 14, width: 140),
                      SizedBox(height: 8),
                      SportShimmerLoading(height: 12, width: 100),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SportShimmerLoading(height: 12),
            const SizedBox(height: 8),
            const SportShimmerLoading(height: 12, width: 200),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                SportShimmerLoading(height: 32, width: 80, borderRadius: 16),
                SportShimmerLoading(height: 32, width: 80, borderRadius: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ShimmerList extends StatelessWidget {
  final int itemCount;

  const ShimmerList({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) => const ShimmerCard(),
    );
  }
}

class ShimmerCircle extends StatelessWidget {
  final double size;
  final double? width;

  const ShimmerCircle({super.key, this.size = 48, this.width});

  @override
  Widget build(BuildContext context) {
    return SportShimmerLoading(
      height: size,
      width: width ?? size,
      borderRadius: size / 2,
    );
  }
}

class ShimmerGrid extends StatelessWidget {
  final int crossAxisCount;
  final double childAspectRatio;

  const ShimmerGrid({
    super.key,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.85,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: crossAxisCount * 4,
      itemBuilder: (context, index) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const SportShimmerLoading(
                      height: double.infinity,
                      borderRadius: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const SportShimmerLoading(height: 14),
                const SizedBox(height: 6),
                const SportShimmerLoading(height: 12, width: 100),
              ],
            ),
          ),
        );
      },
    );
  }
}
