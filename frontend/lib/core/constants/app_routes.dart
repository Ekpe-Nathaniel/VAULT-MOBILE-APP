/// Application Route Constants
/// All named routes used for navigation throughout the VAULT application
class AppRoutes {
  // Private constructor to prevent instantiation
  AppRoutes._();

  // Route names
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String upload = '/upload';
  static const String download = '/download';
  static const String settings = '/settings';

  // Nested routes (for tab navigation, etc.)
  static const String homeTab = '/home-tab';
  static const String exploreTab = '/explore-tab';
}
