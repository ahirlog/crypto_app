import 'package:crypto_app/core/utils/json.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';

/// Defensive mappers from CoinGecko JSON to domain entities. CoinGecko
/// returns `null` for many numeric fields on small caps; mappers never throw
/// on missing optionals, only on a malformed envelope.
abstract final class MarketMappers {
  static Coin coin(Map<String, Object?> j) {
    final sparkline = asList(asMap(j['sparkline_in_7d'])['price']).map(asDouble).whereType<double>().toList();
    return Coin(
      id: j['id']! as String,
      symbol: asString(j['symbol']),
      name: asString(j['name']),
      image: asString(j['image']),
      price: asDouble(j['current_price']) ?? 0,
      marketCap: asDouble(j['market_cap']),
      rank: asInt(j['market_cap_rank']),
      volume24h: asDouble(j['total_volume']),
      high24h: asDouble(j['high_24h']),
      low24h: asDouble(j['low_24h']),
      change1h: asDouble(j['price_change_percentage_1h_in_currency']),
      change24h: asDouble(j['price_change_percentage_24h_in_currency']) ?? asDouble(j['price_change_percentage_24h']),
      change7d: asDouble(j['price_change_percentage_7d_in_currency']),
      circulatingSupply: asDouble(j['circulating_supply']),
      totalSupply: asDouble(j['total_supply']),
      maxSupply: asDouble(j['max_supply']),
      ath: asDouble(j['ath']),
      athChangePercent: asDouble(j['ath_change_percentage']),
      fdv: asDouble(j['fully_diluted_valuation']),
      sparkline: sparkline,
      lastUpdated: asDate(j['last_updated']),
    );
  }

  static List<Coin> coins(Object? json) =>
      (json! as List).cast<Map<String, Object?>>().map(coin).toList(growable: false);

  static GlobalStats global(Object? json, String currency) {
    final d = asMap(asMap(json)['data']);
    if (d.isEmpty) throw const FormatException('global: missing data');
    final pct = asMap(d['market_cap_percentage']);
    final fg = asMap(d['fear_and_greed_index']);
    return GlobalStats(
      totalMarketCap: asDouble(asMap(d['total_market_cap'])[currency]) ?? 0,
      totalVolume: asDouble(asMap(d['total_volume'])[currency]) ?? 0,
      marketCapChange24h: asDouble(d['market_cap_change_percentage_24h_usd']) ?? 0,
      btcDominance: asDouble(pct['btc']) ?? 0,
      ethDominance: asDouble(pct['eth']) ?? 0,
      activeCoins: asInt(d['active_cryptocurrencies']) ?? 0,
      markets: asInt(d['markets']) ?? 0,
      fearGreedValue: asInt(fg['value']),
      fearGreedLabel: fg['sentiment'] as String?,
    );
  }

  static List<TrendingCoin> trending(Object? json) {
    return asList(asMap(json)['coins'])
        .map((e) {
          final item = asMap(asMap(e)['item']);
          final data = asMap(item['data']);
          return TrendingCoin(
            id: item['id']! as String,
            name: asString(item['name']),
            symbol: asString(item['symbol']),
            image: asString(item['large'], asString(item['small'], asString(item['thumb']))),
            rank: asInt(item['market_cap_rank']),
            priceUsd: asDouble(data['price']),
            change24h: asDouble(asMap(data['price_change_percentage_24h'])['usd']),
          );
        })
        .toList(growable: false);
  }

  static List<SearchResult> search(Object? json) {
    return asList(asMap(json)['coins'])
        .map((e) {
          final c = asMap(e);
          return SearchResult(
            id: c['id']! as String,
            name: asString(c['name']),
            symbol: asString(c['symbol']),
            image: asString(c['large'], asString(c['thumb'])),
            rank: asInt(c['market_cap_rank']),
          );
        })
        .toList(growable: false);
  }
}
