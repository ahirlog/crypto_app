abstract final class AppRoutes {
  static const splash = '/splash';
  static const home = '/';
  static const markets = '/markets';
  static const portfolio = '/portfolio';
  static const alerts = '/alerts';
  static const search = '/search';
  static const settings = '/settings';
  static const coinPattern = '/coin/:id';

  static String coin(String id) => '/coin/$id';
}
