// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Crypto Tracker';

  @override
  String get splashTagline => 'Markets, live.';

  @override
  String get navHome => 'Home';

  @override
  String get navMarkets => 'Markets';

  @override
  String get navPortfolio => 'Portfolio';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonEdit => 'Edit';

  @override
  String get liveStatusLive => 'Live';

  @override
  String get liveStatusConnecting => 'Connecting';

  @override
  String get liveStatusDelayed => 'Delayed';

  @override
  String get liveStatusPaused => 'Paused';

  @override
  String get liveStatusOff => 'Off';

  @override
  String updatedAgo(String time) {
    return 'Updated $time';
  }

  @override
  String get offlineBanner => 'You\'re offline · showing saved data';

  @override
  String get staleBanner => 'Couldn\'t refresh · showing saved data';

  @override
  String refreshFailed(String reason) {
    return 'Couldn\'t refresh. $reason';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork => 'Check your internet connection and try again.';

  @override
  String get errorTimeout => 'The server took too long to respond.';

  @override
  String get errorRateLimited => 'Too many requests to the data provider. Give it a few seconds.';

  @override
  String errorServer(int code) {
    return 'The data provider is having trouble ($code).';
  }

  @override
  String get errorNotFound => 'We couldn\'t find that.';

  @override
  String get errorParse => 'We received data we didn\'t understand.';

  @override
  String get errorCacheMiss => 'Nothing saved yet. Connect to load data.';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeSearchHint => 'Search coins';

  @override
  String get homeGlobalMarketCap => 'Global market cap';

  @override
  String get homeVolume24h => '24h volume';

  @override
  String get homeDominance => 'Dominance';

  @override
  String get homeFearGreed => 'Fear & Greed';

  @override
  String get homeTrending => 'Trending';

  @override
  String get homeTopGainers => 'Top gainers';

  @override
  String get homeTopLosers => 'Top losers';

  @override
  String get homeYourWatchlist => 'Your watchlist';

  @override
  String get homeWatchlistEmpty => 'Tap the star on any coin to keep an eye on it here.';

  @override
  String homeActiveCoins(String count) {
    return '$count coins';
  }

  @override
  String get fearGreedExtremeFear => 'Extreme fear';

  @override
  String get fearGreedFear => 'Fear';

  @override
  String get fearGreedNeutral => 'Neutral';

  @override
  String get fearGreedGreed => 'Greed';

  @override
  String get fearGreedExtremeGreed => 'Extreme greed';

  @override
  String get marketsTitle => 'Markets';

  @override
  String get marketsTabAll => 'All';

  @override
  String get marketsTabWatchlist => 'Watchlist';

  @override
  String get marketsFilterAll => 'All';

  @override
  String get marketsFilterGainers => 'Gainers';

  @override
  String get marketsFilterLosers => 'Losers';

  @override
  String get sortRank => 'Rank';

  @override
  String get sortName => 'Name';

  @override
  String get sortPrice => 'Price';

  @override
  String get sort24h => '24h';

  @override
  String get sort7d => '7d';

  @override
  String get sortMarketCap => 'Market cap';

  @override
  String get sortVolume => 'Volume';

  @override
  String get marketsColumnCoin => 'Coin';

  @override
  String get marketsColumnPrice => 'Price / 24h';

  @override
  String get marketsEmpty => 'No coins match this filter.';

  @override
  String get marketsLoadMoreFailed => 'Couldn\'t load more coins.';

  @override
  String marketsEndOfList(int count) {
    return 'You\'ve reached the top $count.';
  }

  @override
  String get watchlistEmptyTitle => 'Your watchlist is empty';

  @override
  String get watchlistEmptyMessage => 'Star coins to track them here. Long-press and drag to reorder.';

  @override
  String watchlistAdded(String name) {
    return '$name added to watchlist';
  }

  @override
  String watchlistRemoved(String name) {
    return '$name removed from watchlist';
  }

  @override
  String get actionAddToWatchlist => 'Add to watchlist';

  @override
  String get actionRemoveFromWatchlist => 'Remove from watchlist';

  @override
  String get actionCreateAlert => 'Create price alert';

  @override
  String get actionAddTransaction => 'Add transaction';

  @override
  String get actionViewDetails => 'View details';

  @override
  String get detailOverview => 'Overview';

  @override
  String get detailMarketCap => 'Market cap';

  @override
  String get detailFdv => 'Fully diluted';

  @override
  String get detailVolume => '24h volume';

  @override
  String get detailCirculating => 'Circulating supply';

  @override
  String get detailMaxSupply => 'Max supply';

  @override
  String get detailTotalSupply => 'Total supply';

  @override
  String get detailRange24h => '24h range';

  @override
  String get detailLow => 'Low';

  @override
  String get detailHigh => 'High';

  @override
  String get detailAth => 'All-time high';

  @override
  String get detailAtl => 'All-time low';

  @override
  String detailFromAth(String percent) {
    return '$percent from ATH';
  }

  @override
  String get detailPerformance => 'Performance';

  @override
  String detailAbout(String name) {
    return 'About $name';
  }

  @override
  String get detailReadMore => 'Read more';

  @override
  String get detailReadLess => 'Show less';

  @override
  String get detailLinks => 'Links';

  @override
  String get detailWebsite => 'Website';

  @override
  String get detailWhitepaper => 'Whitepaper';

  @override
  String get detailExplorer => 'Explorer';

  @override
  String get detailCommunity => 'Community';

  @override
  String get detailSentiment => 'Community sentiment';

  @override
  String detailBullish(String percent) {
    return '$percent bullish';
  }

  @override
  String get detailYourPosition => 'Your position';

  @override
  String get detailHoldings => 'Holdings';

  @override
  String get detailValue => 'Value';

  @override
  String get detailProfitLoss => 'Profit / loss';

  @override
  String get detailChartError => 'Chart unavailable';

  @override
  String get detailChartEmpty => 'No chart data for this range';

  @override
  String get detailLineChart => 'Line chart';

  @override
  String get detailCandleChart => 'Candlestick chart';

  @override
  String detailRank(int rank) {
    return 'Rank #$rank';
  }

  @override
  String get detailNoDescription => 'No description available.';

  @override
  String get detailGenesis => 'Launched';

  @override
  String get detailAlgorithm => 'Algorithm';

  @override
  String get searchHint => 'Search by name or symbol';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchResults => 'Results';

  @override
  String get searchNoResultsTitle => 'No matches';

  @override
  String get searchNoResultsMessage => 'Try a different name or ticker symbol.';

  @override
  String get searchPrompt => 'Find any of 15,000+ coins';

  @override
  String get portfolioTitle => 'Portfolio';

  @override
  String get portfolioTotalValue => 'Total balance';

  @override
  String get portfolioAllTimePnl => 'All-time P/L';

  @override
  String get portfolio24h => '24h';

  @override
  String get portfolioAllocation => 'Allocation';

  @override
  String get portfolioHoldings => 'Holdings';

  @override
  String get portfolioEmptyTitle => 'Start your portfolio';

  @override
  String get portfolioEmptyMessage => 'Log a buy or sell to track value, profit and allocation in real time.';

  @override
  String get portfolioRealized => 'Realized P/L';

  @override
  String get portfolioCostBasis => 'Cost basis';

  @override
  String get portfolioAvgCost => 'Avg. buy price';

  @override
  String get portfolioTransactions => 'Transactions';

  @override
  String portfolioHoldingRemoved(String name) {
    return '$name removed from portfolio';
  }

  @override
  String get portfolioTransactionDeleted => 'Transaction deleted';

  @override
  String get portfolioOthers => 'Others';

  @override
  String get txAddTitle => 'Add transaction';

  @override
  String get txEditTitle => 'Edit transaction';

  @override
  String get txBuy => 'Buy';

  @override
  String get txSell => 'Sell';

  @override
  String get txCoin => 'Coin';

  @override
  String get txSelectCoin => 'Select a coin';

  @override
  String get txAmount => 'Amount';

  @override
  String get txPricePerCoin => 'Price per coin';

  @override
  String get txUseMarketPrice => 'Use market price';

  @override
  String get txFee => 'Fee (optional)';

  @override
  String get txDate => 'Date';

  @override
  String get txNote => 'Note (optional)';

  @override
  String get txTotal => 'Total';

  @override
  String get txErrorRequired => 'Required';

  @override
  String get txErrorPositive => 'Must be greater than 0';

  @override
  String txErrorExceedsHoldings(String amount) {
    return 'You only hold $amount';
  }

  @override
  String get txErrorNoCoin => 'Choose a coin first';

  @override
  String get txSaved => 'Transaction saved';

  @override
  String get alertsTitle => 'Price alerts';

  @override
  String get alertsActive => 'Active';

  @override
  String get alertsTriggered => 'Triggered';

  @override
  String get alertsEmptyTitle => 'No alerts yet';

  @override
  String get alertsEmptyMessage => 'Get notified the moment a coin crosses your target price.';

  @override
  String get alertsForegroundNote => 'Alerts are checked while the app is open or in recent apps.';

  @override
  String get alertNew => 'New alert';

  @override
  String get alertAbove => 'Rises above';

  @override
  String get alertBelow => 'Falls below';

  @override
  String get alertTargetPrice => 'Target price';

  @override
  String alertCurrentPrice(String price) {
    return 'Current price: $price';
  }

  @override
  String get alertRepeat => 'Repeat every time';

  @override
  String get alertRepeatHint => 'Re-arms after price moves back 1% past the target.';

  @override
  String get alertCreated => 'Alert created';

  @override
  String get alertDeleted => 'Alert deleted';

  @override
  String get alertTargetEqualsCurrent => 'Pick a target different from the current price';

  @override
  String alertDistance(String percent) {
    return '$percent away';
  }

  @override
  String alertTriggeredAt(String time) {
    return 'Triggered $time';
  }

  @override
  String alertFired(String symbol, String price) {
    return '$symbol hit $price';
  }

  @override
  String alertNotificationTitleAbove(String symbol, String price) {
    return '$symbol rose above $price';
  }

  @override
  String alertNotificationTitleBelow(String symbol, String price) {
    return '$symbol fell below $price';
  }

  @override
  String alertNotificationBody(String name, String price) {
    return '$name is now trading at $price.';
  }

  @override
  String get alertPermissionTitle => 'Allow notifications?';

  @override
  String get alertPermissionMessage => 'We\'ll only notify you when one of your price alerts triggers.';

  @override
  String get alertPermissionAllow => 'Allow';

  @override
  String get alertPermissionDenied => 'Notifications are off. Alerts will still show inside the app.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsLiveUpdates => 'Live prices';

  @override
  String get settingsLiveUpdatesHint => 'Stream real-time prices. Turn off to save data.';

  @override
  String get settingsDefaultRange => 'Default chart range';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOn => 'Allowed';

  @override
  String get settingsNotificationsOff => 'Not allowed · tap to enable';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsClearCache => 'Clear cached market data';

  @override
  String get settingsClearCacheConfirm =>
      'Cached prices and charts will be re-downloaded. Your watchlist, portfolio and alerts are kept.';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsAttribution => 'Market data by CoinGecko · Live prices by Binance';

  @override
  String get settingsSearchCurrency => 'Search currency';
}
