import 'package:cached_network_image/cached_network_image.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Circular coin logo with cached network image, monogram fallback and an
/// optional Hero for list → detail transitions.
class CoinAvatar extends StatelessWidget {
  const CoinAvatar({required this.imageUrl, required this.symbol, this.size = 40, this.heroTag, super.key});

  final String imageUrl;
  final String symbol;
  final double size;
  final Object? heroTag;

  static String heroTagFor(String coinId, [String scope = '']) => 'coin-avatar-$scope-$coinId';

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final fallback = _Monogram(symbol: symbol, size: size);
    Widget child = SizedBox.square(
      dimension: size,
      child: imageUrl.isEmpty
          ? fallback
          : ClipOval(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: size,
                height: size,
                memCacheWidth: (size * dpr).round(),
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              ),
            ),
    );
    if (heroTag != null) child = Hero(tag: heroTag!, child: child);
    return child;
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.symbol, required this.size});
  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppPalette.series[symbol.hashCode.abs() % AppPalette.series.length];
    return DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18)),
      child: Center(
        child: Text(
          symbol.isEmpty ? '?' : symbol.substring(0, symbol.length.clamp(0, 1)).toUpperCase(),
          style: TextStyle(fontSize: size * 0.42, fontWeight: FontWeight.w700, color: color),
        ),
      ),
    );
  }
}
