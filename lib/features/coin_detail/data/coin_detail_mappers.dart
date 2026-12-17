import 'package:crypto_app/core/utils/html_text.dart';
import 'package:crypto_app/core/utils/json.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';

abstract final class CoinDetailMappers {
  static CoinDetail detail(Object? json, String currency) {
    final j = asMap(json);
    final md = asMap(j['market_data']);
    double? cur(String key) => asDouble(asMap(md[key])[currency]);
    DateTime? curDate(String key) => asDate(asMap(md[key])[currency]);
    final links = asMap(j['links']);
    String? firstUrl(Object? list) =>
        asList(list).whereType<String>().firstWhere((s) => s.trim().isNotEmpty, orElse: () => '').trim().nullIfEmpty;
    final twitter = asString(links['twitter_screen_name']).trim();
    final repos = asList(asMap(links['repos_url'])['github']);

    return CoinDetail(
      id: j['id']! as String,
      symbol: asString(j['symbol']),
      name: asString(j['name']),
      image: asString(asMap(j['image'])['large']),
      price: cur('current_price') ?? 0,
      rank: asInt(j['market_cap_rank']),
      description: htmlToPlainText(asString(asMap(j['description'])['en'])),
      categories: asList(j['categories']).whereType<String>().where((c) => c.isNotEmpty).toList(),
      links: CoinLinks(
        homepage: firstUrl(links['homepage']),
        whitepaper: asString(links['whitepaper']).trim().nullIfEmpty,
        explorer: firstUrl(links['blockchain_site']),
        twitter: twitter.isEmpty ? null : 'https://x.com/$twitter',
        reddit: asString(links['subreddit_url']).trim().nullIfEmpty,
        github: firstUrl(repos),
      ),
      genesisDate: asDate(j['genesis_date']),
      hashingAlgorithm: (j['hashing_algorithm'] as String?)?.nullIfEmpty,
      marketCap: cur('market_cap'),
      fdv: cur('fully_diluted_valuation'),
      volume24h: cur('total_volume'),
      high24h: cur('high_24h'),
      low24h: cur('low_24h'),
      change1h: cur('price_change_percentage_1h_in_currency'),
      change24h: cur('price_change_percentage_24h_in_currency') ?? asDouble(md['price_change_percentage_24h']),
      change7d: cur('price_change_percentage_7d_in_currency') ?? asDouble(md['price_change_percentage_7d']),
      change30d: cur('price_change_percentage_30d_in_currency') ?? asDouble(md['price_change_percentage_30d']),
      change1y: cur('price_change_percentage_1y_in_currency') ?? asDouble(md['price_change_percentage_1y']),
      circulatingSupply: asDouble(md['circulating_supply']),
      totalSupply: asDouble(md['total_supply']),
      maxSupply: asDouble(md['max_supply']),
      ath: cur('ath'),
      athDate: curDate('ath_date'),
      athChangePercent: cur('ath_change_percentage'),
      atl: cur('atl'),
      atlDate: curDate('atl_date'),
      atlChangePercent: cur('atl_change_percentage'),
      sentimentUp: asDouble(j['sentiment_votes_up_percentage']),
      lastUpdated: asDate(j['last_updated']),
    );
  }

  static List<PricePoint> priceChart(Object? json) {
    final prices = asList(asMap(json)['prices']);
    if (prices.isEmpty && asMap(json).isEmpty) throw const FormatException('market_chart: bad payload');
    return [
      for (final p in prices)
        if (asList(p) case [final t, final v] when asDouble(v) != null && asInt(t) != null)
          PricePoint(DateTime.fromMillisecondsSinceEpoch(asInt(t)!), asDouble(v)!),
    ];
  }

  static List<Candle> candles(Object? json) {
    if (json is! List) throw const FormatException('ohlc: expected list');
    return [
      for (final row in json)
        if (asList(row) case [final t, final o, final h, final l, final c])
          Candle(
            time: DateTime.fromMillisecondsSinceEpoch(asInt(t) ?? 0),
            open: asDouble(o) ?? 0,
            high: asDouble(h) ?? 0,
            low: asDouble(l) ?? 0,
            close: asDouble(c) ?? 0,
          ),
    ];
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
