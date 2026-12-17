import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Shimmering placeholder that mirrors the real [CoinTile] layout.
class CoinListSkeleton extends StatelessWidget {
  const CoinListSkeleton({this.count = 10, this.sliver = false, super.key});
  final int count;
  final bool sliver;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (var i = 0; i < count; i++) CoinTile(coin: skeletonCoin, scope: 'skeleton-$i', swipeToWatch: false),
    ];
    if (sliver) {
      return SliverSkeletonizer(enabled: true, child: SliverList.list(children: tiles));
    }
    return Skeletonizer(
      enabled: true,
      child: ListView(physics: const NeverScrollableScrollPhysics(), children: tiles),
    );
  }
}
