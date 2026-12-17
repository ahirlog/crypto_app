import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Crypto Tracker'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Markets, live.'**
  String get splashTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMarkets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get navMarkets;

  /// No description provided for @navPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get navPortfolio;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @liveStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveStatusLive;

  /// No description provided for @liveStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get liveStatusConnecting;

  /// No description provided for @liveStatusDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get liveStatusDelayed;

  /// No description provided for @liveStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get liveStatusPaused;

  /// No description provided for @liveStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get liveStatusOff;

  /// No description provided for @updatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String updatedAgo(String time);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline · showing saved data'**
  String get offlineBanner;

  /// No description provided for @staleBanner.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh · showing saved data'**
  String get staleBanner;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. {reason}'**
  String refreshFailed(String reason);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond.'**
  String get errorTimeout;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests to the data provider. Give it a few seconds.'**
  String get errorRateLimited;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The data provider is having trouble ({code}).'**
  String errorServer(int code);

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that.'**
  String get errorNotFound;

  /// No description provided for @errorParse.
  ///
  /// In en, this message translates to:
  /// **'We received data we didn\'t understand.'**
  String get errorParse;

  /// No description provided for @errorCacheMiss.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Connect to load data.'**
  String get errorCacheMiss;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnknown;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search coins'**
  String get homeSearchHint;

  /// No description provided for @homeGlobalMarketCap.
  ///
  /// In en, this message translates to:
  /// **'Global market cap'**
  String get homeGlobalMarketCap;

  /// No description provided for @homeVolume24h.
  ///
  /// In en, this message translates to:
  /// **'24h volume'**
  String get homeVolume24h;

  /// No description provided for @homeDominance.
  ///
  /// In en, this message translates to:
  /// **'Dominance'**
  String get homeDominance;

  /// No description provided for @homeFearGreed.
  ///
  /// In en, this message translates to:
  /// **'Fear & Greed'**
  String get homeFearGreed;

  /// No description provided for @homeTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get homeTrending;

  /// No description provided for @homeTopGainers.
  ///
  /// In en, this message translates to:
  /// **'Top gainers'**
  String get homeTopGainers;

  /// No description provided for @homeTopLosers.
  ///
  /// In en, this message translates to:
  /// **'Top losers'**
  String get homeTopLosers;

  /// No description provided for @homeYourWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist'**
  String get homeYourWatchlist;

  /// No description provided for @homeWatchlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on any coin to keep an eye on it here.'**
  String get homeWatchlistEmpty;

  /// No description provided for @homeActiveCoins.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String homeActiveCoins(String count);

  /// No description provided for @fearGreedExtremeFear.
  ///
  /// In en, this message translates to:
  /// **'Extreme fear'**
  String get fearGreedExtremeFear;

  /// No description provided for @fearGreedFear.
  ///
  /// In en, this message translates to:
  /// **'Fear'**
  String get fearGreedFear;

  /// No description provided for @fearGreedNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get fearGreedNeutral;

  /// No description provided for @fearGreedGreed.
  ///
  /// In en, this message translates to:
  /// **'Greed'**
  String get fearGreedGreed;

  /// No description provided for @fearGreedExtremeGreed.
  ///
  /// In en, this message translates to:
  /// **'Extreme greed'**
  String get fearGreedExtremeGreed;

  /// No description provided for @marketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get marketsTitle;

  /// No description provided for @marketsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get marketsTabAll;

  /// No description provided for @marketsTabWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get marketsTabWatchlist;

  /// No description provided for @marketsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get marketsFilterAll;

  /// No description provided for @marketsFilterGainers.
  ///
  /// In en, this message translates to:
  /// **'Gainers'**
  String get marketsFilterGainers;

  /// No description provided for @marketsFilterLosers.
  ///
  /// In en, this message translates to:
  /// **'Losers'**
  String get marketsFilterLosers;

  /// No description provided for @sortRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get sortRank;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sortPrice;

  /// No description provided for @sort24h.
  ///
  /// In en, this message translates to:
  /// **'24h'**
  String get sort24h;

  /// No description provided for @sort7d.
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get sort7d;

  /// No description provided for @sortMarketCap.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get sortMarketCap;

  /// No description provided for @sortVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get sortVolume;

  /// No description provided for @marketsColumnCoin.
  ///
  /// In en, this message translates to:
  /// **'Coin'**
  String get marketsColumnCoin;

  /// No description provided for @marketsColumnPrice.
  ///
  /// In en, this message translates to:
  /// **'Price / 24h'**
  String get marketsColumnPrice;

  /// No description provided for @marketsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No coins match this filter.'**
  String get marketsEmpty;

  /// No description provided for @marketsLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more coins.'**
  String get marketsLoadMoreFailed;

  /// No description provided for @marketsEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the top {count}.'**
  String marketsEndOfList(int count);

  /// No description provided for @watchlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty'**
  String get watchlistEmptyTitle;

  /// No description provided for @watchlistEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Star coins to track them here. Long-press and drag to reorder.'**
  String get watchlistEmptyMessage;

  /// No description provided for @watchlistAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to watchlist'**
  String watchlistAdded(String name);

  /// No description provided for @watchlistRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from watchlist'**
  String watchlistRemoved(String name);

  /// No description provided for @actionAddToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get actionAddToWatchlist;

  /// No description provided for @actionRemoveFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from watchlist'**
  String get actionRemoveFromWatchlist;

  /// No description provided for @actionCreateAlert.
  ///
  /// In en, this message translates to:
  /// **'Create price alert'**
  String get actionCreateAlert;

  /// No description provided for @actionAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get actionAddTransaction;

  /// No description provided for @actionViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get actionViewDetails;

  /// No description provided for @detailOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get detailOverview;

  /// No description provided for @detailMarketCap.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get detailMarketCap;

  /// No description provided for @detailFdv.
  ///
  /// In en, this message translates to:
  /// **'Fully diluted'**
  String get detailFdv;

  /// No description provided for @detailVolume.
  ///
  /// In en, this message translates to:
  /// **'24h volume'**
  String get detailVolume;

  /// No description provided for @detailCirculating.
  ///
  /// In en, this message translates to:
  /// **'Circulating supply'**
  String get detailCirculating;

  /// No description provided for @detailMaxSupply.
  ///
  /// In en, this message translates to:
  /// **'Max supply'**
  String get detailMaxSupply;

  /// No description provided for @detailTotalSupply.
  ///
  /// In en, this message translates to:
  /// **'Total supply'**
  String get detailTotalSupply;

  /// No description provided for @detailRange24h.
  ///
  /// In en, this message translates to:
  /// **'24h range'**
  String get detailRange24h;

  /// No description provided for @detailLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get detailLow;

  /// No description provided for @detailHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get detailHigh;

  /// No description provided for @detailAth.
  ///
  /// In en, this message translates to:
  /// **'All-time high'**
  String get detailAth;

  /// No description provided for @detailAtl.
  ///
  /// In en, this message translates to:
  /// **'All-time low'**
  String get detailAtl;

  /// No description provided for @detailFromAth.
  ///
  /// In en, this message translates to:
  /// **'{percent} from ATH'**
  String detailFromAth(String percent);

  /// No description provided for @detailPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get detailPerformance;

  /// No description provided for @detailAbout.
  ///
  /// In en, this message translates to:
  /// **'About {name}'**
  String detailAbout(String name);

  /// No description provided for @detailReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get detailReadMore;

  /// No description provided for @detailReadLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get detailReadLess;

  /// No description provided for @detailLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get detailLinks;

  /// No description provided for @detailWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get detailWebsite;

  /// No description provided for @detailWhitepaper.
  ///
  /// In en, this message translates to:
  /// **'Whitepaper'**
  String get detailWhitepaper;

  /// No description provided for @detailExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get detailExplorer;

  /// No description provided for @detailCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get detailCommunity;

  /// No description provided for @detailSentiment.
  ///
  /// In en, this message translates to:
  /// **'Community sentiment'**
  String get detailSentiment;

  /// No description provided for @detailBullish.
  ///
  /// In en, this message translates to:
  /// **'{percent} bullish'**
  String detailBullish(String percent);

  /// No description provided for @detailYourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your position'**
  String get detailYourPosition;

  /// No description provided for @detailHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get detailHoldings;

  /// No description provided for @detailValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get detailValue;

  /// No description provided for @detailProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit / loss'**
  String get detailProfitLoss;

  /// No description provided for @detailChartError.
  ///
  /// In en, this message translates to:
  /// **'Chart unavailable'**
  String get detailChartError;

  /// No description provided for @detailChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chart data for this range'**
  String get detailChartEmpty;

  /// No description provided for @detailLineChart.
  ///
  /// In en, this message translates to:
  /// **'Line chart'**
  String get detailLineChart;

  /// No description provided for @detailCandleChart.
  ///
  /// In en, this message translates to:
  /// **'Candlestick chart'**
  String get detailCandleChart;

  /// No description provided for @detailRank.
  ///
  /// In en, this message translates to:
  /// **'Rank #{rank}'**
  String detailRank(int rank);

  /// No description provided for @detailNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get detailNoDescription;

  /// No description provided for @detailGenesis.
  ///
  /// In en, this message translates to:
  /// **'Launched'**
  String get detailGenesis;

  /// No description provided for @detailAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get detailAlgorithm;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or symbol'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchResults;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or ticker symbol.'**
  String get searchNoResultsMessage;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Find any of 15,000+ coins'**
  String get searchPrompt;

  /// No description provided for @portfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolioTitle;

  /// No description provided for @portfolioTotalValue.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get portfolioTotalValue;

  /// No description provided for @portfolioAllTimePnl.
  ///
  /// In en, this message translates to:
  /// **'All-time P/L'**
  String get portfolioAllTimePnl;

  /// No description provided for @portfolio24h.
  ///
  /// In en, this message translates to:
  /// **'24h'**
  String get portfolio24h;

  /// No description provided for @portfolioAllocation.
  ///
  /// In en, this message translates to:
  /// **'Allocation'**
  String get portfolioAllocation;

  /// No description provided for @portfolioHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get portfolioHoldings;

  /// No description provided for @portfolioEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your portfolio'**
  String get portfolioEmptyTitle;

  /// No description provided for @portfolioEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Log a buy or sell to track value, profit and allocation in real time.'**
  String get portfolioEmptyMessage;

  /// No description provided for @portfolioRealized.
  ///
  /// In en, this message translates to:
  /// **'Realized P/L'**
  String get portfolioRealized;

  /// No description provided for @portfolioCostBasis.
  ///
  /// In en, this message translates to:
  /// **'Cost basis'**
  String get portfolioCostBasis;

  /// No description provided for @portfolioAvgCost.
  ///
  /// In en, this message translates to:
  /// **'Avg. buy price'**
  String get portfolioAvgCost;

  /// No description provided for @portfolioTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get portfolioTransactions;

  /// No description provided for @portfolioHoldingRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from portfolio'**
  String portfolioHoldingRemoved(String name);

  /// No description provided for @portfolioTransactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get portfolioTransactionDeleted;

  /// No description provided for @portfolioOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get portfolioOthers;

  /// No description provided for @txAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get txAddTitle;

  /// No description provided for @txEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEditTitle;

  /// No description provided for @txBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get txBuy;

  /// No description provided for @txSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get txSell;

  /// No description provided for @txCoin.
  ///
  /// In en, this message translates to:
  /// **'Coin'**
  String get txCoin;

  /// No description provided for @txSelectCoin.
  ///
  /// In en, this message translates to:
  /// **'Select a coin'**
  String get txSelectCoin;

  /// No description provided for @txAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get txAmount;

  /// No description provided for @txPricePerCoin.
  ///
  /// In en, this message translates to:
  /// **'Price per coin'**
  String get txPricePerCoin;

  /// No description provided for @txUseMarketPrice.
  ///
  /// In en, this message translates to:
  /// **'Use market price'**
  String get txUseMarketPrice;

  /// No description provided for @txFee.
  ///
  /// In en, this message translates to:
  /// **'Fee (optional)'**
  String get txFee;

  /// No description provided for @txDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDate;

  /// No description provided for @txNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get txNote;

  /// No description provided for @txTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get txTotal;

  /// No description provided for @txErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get txErrorRequired;

  /// No description provided for @txErrorPositive.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0'**
  String get txErrorPositive;

  /// No description provided for @txErrorExceedsHoldings.
  ///
  /// In en, this message translates to:
  /// **'You only hold {amount}'**
  String txErrorExceedsHoldings(String amount);

  /// No description provided for @txErrorNoCoin.
  ///
  /// In en, this message translates to:
  /// **'Choose a coin first'**
  String get txErrorNoCoin;

  /// No description provided for @txSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get txSaved;

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Price alerts'**
  String get alertsTitle;

  /// No description provided for @alertsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get alertsActive;

  /// No description provided for @alertsTriggered.
  ///
  /// In en, this message translates to:
  /// **'Triggered'**
  String get alertsTriggered;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Get notified the moment a coin crosses your target price.'**
  String get alertsEmptyMessage;

  /// No description provided for @alertsForegroundNote.
  ///
  /// In en, this message translates to:
  /// **'Alerts are checked while the app is open or in recent apps.'**
  String get alertsForegroundNote;

  /// No description provided for @alertNew.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get alertNew;

  /// No description provided for @alertAbove.
  ///
  /// In en, this message translates to:
  /// **'Rises above'**
  String get alertAbove;

  /// No description provided for @alertBelow.
  ///
  /// In en, this message translates to:
  /// **'Falls below'**
  String get alertBelow;

  /// No description provided for @alertTargetPrice.
  ///
  /// In en, this message translates to:
  /// **'Target price'**
  String get alertTargetPrice;

  /// No description provided for @alertCurrentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price: {price}'**
  String alertCurrentPrice(String price);

  /// No description provided for @alertRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat every time'**
  String get alertRepeat;

  /// No description provided for @alertRepeatHint.
  ///
  /// In en, this message translates to:
  /// **'Re-arms after price moves back 1% past the target.'**
  String get alertRepeatHint;

  /// No description provided for @alertCreated.
  ///
  /// In en, this message translates to:
  /// **'Alert created'**
  String get alertCreated;

  /// No description provided for @alertDeleted.
  ///
  /// In en, this message translates to:
  /// **'Alert deleted'**
  String get alertDeleted;

  /// No description provided for @alertTargetEqualsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Pick a target different from the current price'**
  String get alertTargetEqualsCurrent;

  /// No description provided for @alertDistance.
  ///
  /// In en, this message translates to:
  /// **'{percent} away'**
  String alertDistance(String percent);

  /// No description provided for @alertTriggeredAt.
  ///
  /// In en, this message translates to:
  /// **'Triggered {time}'**
  String alertTriggeredAt(String time);

  /// No description provided for @alertFired.
  ///
  /// In en, this message translates to:
  /// **'{symbol} hit {price}'**
  String alertFired(String symbol, String price);

  /// No description provided for @alertNotificationTitleAbove.
  ///
  /// In en, this message translates to:
  /// **'{symbol} rose above {price}'**
  String alertNotificationTitleAbove(String symbol, String price);

  /// No description provided for @alertNotificationTitleBelow.
  ///
  /// In en, this message translates to:
  /// **'{symbol} fell below {price}'**
  String alertNotificationTitleBelow(String symbol, String price);

  /// No description provided for @alertNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is now trading at {price}.'**
  String alertNotificationBody(String name, String price);

  /// No description provided for @alertPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get alertPermissionTitle;

  /// No description provided for @alertPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ll only notify you when one of your price alerts triggers.'**
  String get alertPermissionMessage;

  /// No description provided for @alertPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get alertPermissionAllow;

  /// No description provided for @alertPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Alerts will still show inside the app.'**
  String get alertPermissionDenied;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get settingsHaptics;

  /// No description provided for @settingsLiveUpdates.
  ///
  /// In en, this message translates to:
  /// **'Live prices'**
  String get settingsLiveUpdates;

  /// No description provided for @settingsLiveUpdatesHint.
  ///
  /// In en, this message translates to:
  /// **'Stream real-time prices. Turn off to save data.'**
  String get settingsLiveUpdatesHint;

  /// No description provided for @settingsDefaultRange.
  ///
  /// In en, this message translates to:
  /// **'Default chart range'**
  String get settingsDefaultRange;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Not allowed · tap to enable'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cached market data'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cached prices and charts will be re-downloaded. Your watchlist, portfolio and alerts are kept.'**
  String get settingsClearCacheConfirm;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsAttribution.
  ///
  /// In en, this message translates to:
  /// **'Market data by CoinGecko · Live prices by Binance'**
  String get settingsAttribution;

  /// No description provided for @settingsSearchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Search currency'**
  String get settingsSearchCurrency;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
