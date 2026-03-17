import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

class ABTestingService {
  // Private constructor as we want to implement a singleton pattern
  ABTestingService._();
  static final ABTestingService instance = ABTestingService._();

  // protepty to hold the firebase remote config instance and analytics instance
  final _remoteConfig = FirebaseRemoteConfig.instance;
  final _analytics = FirebaseAnalytics.instance;

  // Key Remote Config key for controlling the A/B test from the Firebase console
  static const String kButtonColor = 'button_color';
  static const String kCTAText = 'cta_button_text';
  static const String kShowBanner = 'show_promo_banner';

  // Default values (Variant A = Control group)
  static const Map<String, dynamic> _defaultValues = {
    kButtonColor: 'blue', // Variant A (Control)
    kCTAText: 'Buy Now', // Variant A (Control)
    kShowBanner: false, // Variant A (Control)
  };

  // Method to initialize Remote Config and fetch values
  Future<void> initialize() async {
    // set Config settings (optional, but can be useful for development)
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10), // how long to wait for a response
      // how often to fetch new values, useful for testing to set to 0,
      // but in production you might want to set it to a higher value like 12 or 24 hours
      minimumFetchInterval: const Duration(minutes: 0),
    ));

    // Set default values for Remote Config parameters
    await _remoteConfig.setDefaults(_defaultValues);

    // Fetch and activate the Remote Config values
    await _remoteConfig.fetchAndActivate();
  }

  // Getter untuk setiap parameter
  String get buttonColor => _remoteConfig.getString(kButtonColor);
  String get ctaText     => _remoteConfig.getString(kCTAText);
  bool   get showBanner  => _remoteConfig.getBool(kShowBanner);

  // ─── Analytics Events ───────────────────────────────────────────────────

  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  /// Wajib dicatat agar Firebase bisa menghitung conversion rate A/B
  Future<void> logCtaButtonPressed() async {
    await _analytics.logEvent(
      name: 'cta_button_pressed',
      parameters: {
        'variant': buttonColor, // Catat variant mana yang diklik user
        'cta_text': ctaText,
      },
    );
  }

  Future<void> logBannerShown() async {
    await _analytics.logEvent(name: 'promo_banner_shown');
  }

  Future<void> logPurchase({
    required double value,
    required String currency,
  }) async {
    await _analytics.logPurchase(
      currency: currency,
      value: value,
    );
  }
}