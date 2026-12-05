/// Build-time configuration.
///
/// Only public values belong here: everything in this file ships inside the
/// app. Secret keys stay in the developer's `.env`.
abstract final class AppConfig {
  static const appName = 'Sakina Swipe';
  static const tagline = 'Daily Duas & Adhkar';

  /// Public base URL of the R2 bucket that hosts recitation MP3s (never the
  /// private S3 endpoint). This is the rate-limited r2.dev development address;
  /// replace it with a custom domain before release.
  ///
  /// Override per build with `--dart-define=AUDIO_BASE_URL=...`.
  static const audioBaseUrl = String.fromEnvironment(
    'AUDIO_BASE_URL',
    defaultValue: 'https://pub-56bb1b358be341eeb3578c2fb0ee665b.r2.dev',
  );

  /// RevenueCat's public SDK keys, which are meant to ship inside the app (its
  /// secret `sk_` keys never are). Supply them with
  /// `--dart-define-from-file=config/revenuecat.json`.
  static const revenueCatTestKey = String.fromEnvironment(
    'REVENUECAT_TEST_KEY',
  );
  static const revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
  );
  static const revenueCatIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

  /// The RevenueCat entitlement that unlocks Sakina Pro.
  static const proEntitlement = String.fromEnvironment(
    'REVENUECAT_ENTITLEMENT',
    defaultValue: 'pro',
  );
}
