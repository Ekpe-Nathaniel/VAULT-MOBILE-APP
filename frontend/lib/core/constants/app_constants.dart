/// Application Global Constants
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // Animation durations (in milliseconds)
  static const int splashDisplayDuration = 3000; // 3 seconds
  static const int fadeInDuration = 1500; // 1.5 seconds (default for fade-in)
  static const int fadeInDurationLogo = 1500; // Logo fade-in
  static const int fadeInDurationText = 1500; // Text fade-in
  static const int transitionDuration = 300; // Page transition

  // App metadata
  static const String appName = 'VAULT';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Secure Steganography Mobile Application';

  // API configuration
  static const String baseUrl = 'http://localhost:8000';
  static const String apiEmbedEndpoint = '/api/embed';
  static const String apiExtractEndpoint = '/api/extract';
}
