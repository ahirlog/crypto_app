import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:flutter/material.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({required this.result, required this.query, required this.onTap, this.trailing, super.key});
  final SearchResult result;
  final String query;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CoinAvatar(imageUrl: result.image, symbol: result.symbol, size: 36),
      title: _Highlighted(text: result.name, query: query, style: context.text.titleSmall!),
      subtitle: Text(result.symbol.toUpperCase()),
      trailing:
          trailing ??
          (result.rank == null
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('#${result.rank}', style: context.text.labelSmall),
                )),
    );
  }
}

/// Bolds the matched substring.
class _Highlighted extends StatelessWidget {
  const _Highlighted({required this.text, required this.query, required this.style});
  final String text;
  final String query;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final i = q.isEmpty ? -1 : text.toLowerCase().indexOf(q);
    if (i < 0) return Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    final hl = style.copyWith(color: context.colors.primary, fontWeight: FontWeight.w800);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(text: text.substring(i, i + q.length), style: hl),
          TextSpan(text: text.substring(i + q.length)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
