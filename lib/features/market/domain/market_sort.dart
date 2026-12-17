enum MarketSortField { rank, name, price, change24h, change7d, marketCap, volume }

enum MarketFilter { all, gainers, losers }

class MarketSort {
  const MarketSort(this.field, {this.ascending = true});
  final MarketSortField field;
  final bool ascending;

  static const initial = MarketSort(MarketSortField.rank);

  MarketSort toggled(MarketSortField f) {
    if (f == field) return MarketSort(f, ascending: !ascending);
    // Natural default direction per field: rank/name ascend, numbers descend.
    final asc = f == MarketSortField.rank || f == MarketSortField.name;
    return MarketSort(f, ascending: asc);
  }

  @override
  bool operator ==(Object other) => other is MarketSort && other.field == field && other.ascending == ascending;
  @override
  int get hashCode => Object.hash(field, ascending);
}
