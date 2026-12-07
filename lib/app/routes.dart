/// Paths of the app's screens.
abstract final class AppRoutes {
  static const home = '/home';
  static const discover = '/discover';
  static const map = '/map';
  static const saved = '/saved';
  static const account = '/account';

  /// Place detail: /place/12. Opens above the tabs (no bottom bar).
  static const place = '/place/:id';
  static String placePath(int id) => '/place/$id';
}
