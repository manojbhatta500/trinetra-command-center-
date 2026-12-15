import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Loading placeholder shaped like a list of [UserTile]s.
class AllUsersShimmer extends StatelessWidget {
  const AllUsersShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE0ECF2),
      highlightColor: Colors.white,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => Container(
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
