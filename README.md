# Crypto Tracker

A Flutter app for following the crypto market. It shows live prices, interactive charts, a portfolio with profit and loss, and price alerts. It works offline from a local cache.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.9+-0175C2?logo=dart)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-lightgrey)
![State](https://img.shields.io/badge/state-Riverpod%203-6A7CFF)
![Tests](https://img.shields.io/badge/tests-75%20passing-2EA44F)

<a id="demo"></a>
<p align="center">
  <img src="docs/media/demo.gif" alt="Demo: splash, home overview, markets with live prices, sorting and filters, swipe to watch, coin detail charts and crosshair, watchlist, alerts and settings" width="320">
  <br>
  <sub>80-second tour on an Android emulator, shown at 1.6× speed · <a href="docs/media/demo.mp4">full-quality MP4</a></sub>
</p>

**Contents:**
[Demo](#demo) ·
[Features](#features) ·
[Quick start](#quick-start) ·
[Configuration](#configuration) ·
[Tech stack](#tech-stack) ·
[Architecture](#architecture) ·
[Project structure](#project-structure) ·
[Testing](#testing) ·
[Troubleshooting](#troubleshooting) ·
[Contributing](#contributing) ·
[Limitations](#limitations) ·
[Attribution](#attribution)

---

## Features

| Area | What it does |
|---|---|
| **Home** | Total market cap, 24h volume, BTC/ETH dominance, the Fear & Greed gauge, trending coins, top gainers and losers, and a preview of your watchlist. |
| **Markets** | The top 500 coins with infinite scroll. Sort by rank, name, price, 24h, 7d, market cap or volume, and filter to gainers or losers. Swipe a row to add it to your watchlist, or long-press it for quick actions. You can drag to reorder the watchlist. |
| **Live prices** | Prices stream from Binance and are converted to your currency. Digits that change flash and roll. |
| **Coin detail** | Line and candle charts for 1D, 1W, 1M, 3M, 1Y and ALL. Drag a crosshair across the chart to read past prices. The page also shows market stats, supply, the 24h range, ATH/ATL, performance, a description, links and your position. |
| **Portfolio** | Record buys and sells. The app computes weighted-average cost, realized and unrealized P&L and 24h change, and draws an allocation donut. |
| **Price alerts** | Get a notification when a coin goes above or below a target, once or every time. An alert does not fire again while the price hovers near the target: the price has to move 1% back first. |
| **Search** | Matches from cached coins appear immediately, then CoinGecko results load. Recent searches are kept. |
| **Settings** | Display currency (13 fiat currencies), theme, haptics, live updates on or off, default chart range and style, clearing the cache, and an about page. |
| **Offline** | Cached data appears immediately and refreshes in the background. With no network, the app keeps showing cached data and labels it as stale. |
| **Motion** | Page transitions, hero avatars, staggered list entrances, chart draw-in and skeleton loading. Animations are reduced when the system's "reduce motion" setting is on. |

---

## Quick start

**Requirements:**

- Flutter stable (Dart 3.9 or newer)
- Xcode, to build for iOS (iOS 15 or later)
- JDK 17 and Android SDK platform 37, to build for Android

```bash
git clone <repo-url> && cd crypto_app
flutter pub get
dart run build_runner build   # generates *.g.dart and *.freezed.dart
flutter run
```

> Generated files are not committed. After you change a `@freezed`, `@riverpod` or `@JsonSerializable` class, run `dart run build_runner build` again. During development, `dart run build_runner watch` regenerates them as you save.

---

## Configuration

Configuration is passed at build time with `--dart-define`. Both values are optional.

| Define | Default | Purpose |
|---|---|---|
| `COINGECKO_API_KEY` | *(none)* | A free [CoinGecko demo key](https://www.coingecko.com/en/api). It raises the rate limit and is sent as the `x-cg-demo-api-key` header. |
| `BINANCE_WS_URL` | `wss://data-stream.binance.vision/ws` | The WebSocket endpoint for live prices. |

```bash
flutter run --dart-define=COINGECKO_API_KEY=your_key

# or keep the values in a file (git-ignored if named *.env.json)
flutter run --dart-define-from-file=dev.env.json
```

> **Never commit API keys.** `.env` and `*.env.json` files are git-ignored.

---

## Tech stack

| Concern | Packages |
|---|---|
| State management | `flutter_riverpod` 3, `riverpod_annotation`, `riverpod_generator` |
| Models | `freezed`, `json_serializable` |
| Networking | `dio` (rate limiting, retry and logging interceptors), `web_socket_channel` |
| Storage | `hive_ce` (JSON in boxes; no type adapters to maintain) |
| Navigation | `go_router` (`StatefulShellRoute` for the tabs, deep links from notifications) |
| UI and motion | `fl_chart`, `flutter_animate`, `animations`, `skeletonizer`, `cached_network_image`, Inter font |
| Platform | `flutter_local_notifications`, `connectivity_plus`, `url_launcher`, `package_info_plus` |
| Localization | `flutter_localizations` and ARB files in `lib/l10n/` (all user-facing strings) |
| Testing | `flutter_test`, a temporary Hive directory, fixtures saved from real API responses |

---

## Architecture

The code is organized by feature. Each feature has three layers:

- **domain**: entities and pure logic, with no Flutter imports.
- **data**: talks to APIs and storage.
- **presentation**: Riverpod providers and widgets.

```mermaid
flowchart LR
  CG[CoinGecko REST] --> DIO["Dio<br/>rate limit · retry"]
  DIO --> REPO[Repositories]
  REPO <--> CACHE[("CacheStore<br/>Hive + TTL")]
  REPO --> PROV[Riverpod providers]
  BN[Binance WebSocket] --> SOCK[BinanceTickerSocket]
  SOCK --> LIVE["LivePrices<br/>250 ms batches"]
  LIVE --> PROV
  PROV --> UI[Screens & widgets]
  PROV --> ALERT[AlertEngine] --> NOTIF[Local notifications]
```

### How data flows

1. **Stale-while-revalidate.** A screen shows cached data first and then fetches fresh data. If the request fails, the cached copy stays on screen marked as stale, and an error is shown only when nothing is cached.
2. **Rate limiting.** CoinGecko requests wait in a token bucket instead of failing with HTTP 429. The app honors `Retry-After` and retries idempotent requests with exponential backoff and jitter.
3. **Live prices.** One WebSocket subscribes to exactly the coins in use: the top 60 visible coins plus your watchlist, holdings and alert coins. Subscriptions update as these change. The socket pauses when the app goes to the background and reconnects with backoff.
4. **Symbol mismatch guard.** CoinGecko and Binance sometimes use the same ticker for different coins. A live tick more than 5% away from CoinGecko's price is ignored, and stablecoins are skipped.
5. **Cheap rebuilds.** Ticks are applied in batches every 250 ms. Each row watches only its own `livePrice(symbol)` provider, so one tick redraws one row, not the whole list.

### Cache lifetimes

| Data | TTL |
|---|---|
| Markets list, coin detail, 1D chart | 2 min |
| Global stats | 5 min |
| Longer charts, trending coins, FX rate | 10 min |

Values live in `lib/core/config/app_config.dart`.

### Error model

Every failure is converted to a sealed `AppException`:

- `NetworkException`
- `TimeoutException`
- `RateLimitException`
- `ServerException`
- `NotFoundException`
- `ParseException`
- `CacheMissException`
- `UnknownException`

The UI turns each one into a localized message and icon, so widgets never deal with Dio or socket errors.

---

## Project structure

```
lib/
├─ main.dart, bootstrap.dart  # error handlers, Hive, migrations, notifications, ProviderScope
├─ app/                       # MaterialApp.router, routes, animated tab shell
├─ core/
│  ├─ config/                 # Env (--dart-define), AppConfig (limits, TTLs, currencies)
│  ├─ error/                  # AppException + ErrorMapper
│  ├─ network/                # Dio, CoinGecko client, token bucket, interceptors
│  ├─ realtime/               # BinanceTickerSocket, MiniTicker
│  ├─ storage/                # Hive boxes, CacheStore, schema migrations
│  ├─ notifications/          # local notification wrapper
│  ├─ theme/ motion/          # design tokens, colors, typography, durations and curves
│  ├─ widgets/                # shared animated widgets (prices, sparklines, badges...)
│  └─ utils/                  # formatters and helpers
├─ features/
│  ├─ market/  coin_detail/  overview/  search/  watchlist/
│  ├─ portfolio/  alerts/  settings/  splash/
│  └─ <feature>/{domain,data,presentation}/
└─ l10n/                      # app_en.arb + generated localizations
test/
├─ core/  features/  widgets/ # unit, provider and widget tests
├─ fixtures/                  # saved CoinGecko and Binance JSON responses
└─ helpers/                   # fakes, temp Hive storage, test app wrapper
tool/                         # generates the brand assets
docs/media/                   # demo video and GIF used in this README
```

---

## Testing

```bash
flutter test                          # all tests
flutter test test/features/portfolio  # one folder
flutter test --coverage               # writes coverage/lcov.info
```

| Kind | Covers |
|---|---|
| **Unit** | Formatters, error mapping, token bucket, retry backoff, CacheStore, MiniTicker parsing, socket subscribe/unsubscribe changes, API mappers, market sort and filter, `PortfolioCalculator`, `AlertEvaluator` |
| **Provider** | Markets pagination, refresh and errors, currency switching, sort and filter, watchlist (including migration of old favorites) |
| **Widget** | `CoinTile` (rendering, swipe to watch), `AnimatedPriceText` (including reduced motion), tab switching in the shell, transaction editor validation |

The tests use real Hive boxes in a temporary directory and a fake repository, so they need no network.

### CI

`.github/workflows/ci.yml` runs on every push to `main` and on every pull request:

1. `flutter pub get` and `build_runner build`
2. `dart format --set-exit-if-changed`
3. `flutter analyze --fatal-infos`
4. `flutter test --coverage` (coverage is uploaded as an artifact)
5. `flutter build apk --debug` (the APK is uploaded as an artifact)

Run the same checks locally before you push:

```bash
dart format lib test && flutter analyze --fatal-infos && flutter test
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `Target of URI hasn't been generated` or a missing `*.g.dart` file | Run `dart run build_runner build`. |
| `Failed to find target with hash string 'android-37'` | Install Android SDK platform 37 in the SDK Manager, or run `flutter build apk` again (Gradle may finish installing it on the first try). |
| Prices never go "Live" | Binance may be blocked on your network. The app falls back to polling CoinGecko every 60 seconds. Try another network, or set `BINANCE_WS_URL`. |
| Frequent "rate limited" messages | Add a CoinGecko demo key with `--dart-define=COINGECKO_API_KEY=...`. |
| Alert notifications don't appear | Allow notifications for the app in system settings. On Android 13 or later, the app asks for permission when you create your first alert. |
| Old data after an update | Settings → Clear cache. |

---

## Contributing

To add a feature:

1. Create `lib/features/<name>/{domain,data,presentation}`.
2. Put entities and pure logic in `domain/`. Use `@freezed` classes, with no Flutter imports.
3. Put API and storage access in `data/`. Throw `AppException` subtypes only.
4. Write providers with `@riverpod`, and use `@Riverpod(keepAlive: true)` only for app-wide state. For per-item providers, use `ref.cacheFor(...)` to keep them briefly after use.
5. Put user-facing strings in `lib/l10n/app_en.arb`, never in widgets.
6. Take durations and curves from `core/motion` (`AppDurations`, `AppCurves`, `Motion`) so "reduce motion" keeps working.
7. Add tests next to the matching folder under `test/`.

Code style is enforced by `analysis_options.yaml` (strict casts, page width 120).

### Regenerating brand assets

The app icon and splash screen are drawn by the same painter as the in-app logo:

```bash
flutter test tool/render_brand_assets_test.dart   # renders PNGs into assets/images/
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

---

## Limitations

- **Alerts are checked only while the app is running.** There is no background service, so an alert can't fire while the app is closed.
- **Live prices need a Binance `<SYMBOL>USDT` pair.** Coins without one update by polling.
- **CoinGecko's free tier is rate-limited.** The app queues and caches requests, but a demo key is recommended for heavy use.
- **Portfolio values are stored in USD.** They are converted to your display currency at the current rate, so past amounts in other currencies are approximate.

---

## Attribution

- Market data: [CoinGecko](https://www.coingecko.com/).
- Live prices: [Binance](https://www.binance.com/) public market data streams.
- Font: [Inter](https://rsms.me/inter/), under the SIL Open Font License (`assets/fonts/Inter-LICENSE.txt`).

This project has no license yet. Add a `LICENSE` file before you distribute it.
