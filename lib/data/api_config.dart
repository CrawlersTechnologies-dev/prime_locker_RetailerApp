/// Switch between mock data and the real backend.
///
/// The app talks to the real backend by default. Demo data without a server:
///   flutter run --dart-define=USE_MOCK=true
///   (API_BASE_URL defaults to the live server; override it for a local backend:
///    --dart-define=API_BASE_URL=http://10.0.2.2:8000/api)
class ApiConfig {
  static const useMock = bool.fromEnvironment('USE_MOCK', defaultValue: false);
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.primelocker.pro/api');

  /// Server origin without the trailing /api, e.g. https://api.primelocker.pro
  static String get origin => baseUrl.replaceAll(RegExp(r'/api/?$'), '');

  /// Public URL of the running-device DPC the phone scans-to-install (#8).
  /// Hosted at MEDIA_ROOT/apk/running-dpc.apk on the server.
  static String get runningDpcApkUrl => '$origin/media/apk/running-dpc.apk';
}

/// "Now" for the app. Mock data is built around 27 Sep 2026 (the date in the designs),
/// so mock mode pins the clock there to keep overdue days matching the designs.
class AppClock {
  static DateTime now() => ApiConfig.useMock ? DateTime(2026, 9, 27, 14, 30) : DateTime.now();
}
