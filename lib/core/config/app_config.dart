/// Build-time configuration.
///
/// Only public values belong here: everything in this file ships inside the
/// app. Secret keys stay in the developer's `.env`.
abstract final class AppConfig {
  static const appName = 'Sakina Swipe';
  static const tagline = 'Daily Duas & Adhkar';

  /// The pages the stores require the app to link to. Their source is
  /// `store/website/`, published on the Fynux website.
  static const privacyPolicyUrl =
      'https://fynux-web.vercel.app/sakina-swipe/privacy.html';
  static const termsUrl =
      'https://fynux-web.vercel.app/sakina-swipe/terms.html';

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
  /// secret `sk_` keys never are). Any of them can be replaced for one build
  /// with `--dart-define-from-file=config/revenuecat.json`.
  ///
  /// The Android key is built in, so every build, debug ones included, takes
  /// payments through Google Play. Passing an empty `REVENUECAT_ANDROID_KEY`
  /// switches that off, which gives debug builds the pretend checkout.
  static const revenueCatTestKey = String.fromEnvironment(
    'REVENUECAT_TEST_KEY',
  );
  static const revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
    defaultValue: 'goog_RMgpLBolDFtzDKCPWnhnukcBwsk',
  );
  static const revenueCatIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

  /// The Supabase project that holds the accounts. Both values are public: the
  /// publishable key only allows what the project's rules allow. The secret
  /// and `service_role` keys never belong here.
  ///
  /// Override per build with `--dart-define-from-file=config/supabase.json`.
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://wzmpunfqmycleriwgogl.supabase.co',
  );
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_oq1TcHnD5QO78sxwZ7LuXA_g7NAz_Ig',
  );
  static const hasSupabase = supabaseUrl != '' && supabasePublishableKey != '';

  /// The RevenueCat entitlement that unlocks Sakina Pro.
  static const proEntitlement = String.fromEnvironment(
    'REVENUECAT_ENTITLEMENT',
    defaultValue: 'sakina_swipe_pro',
  );
}
