/// Build-time configuration.
///
/// Values are injected with `--dart-define`, so no endpoint or key is ever
/// committed to the repository.
abstract final class AppConfig {
  static const appName = 'Sakina Swipe';

  /// Base URL of the CDN that hosts recitation MP3s (for example a Cloudflare
  /// R2 public bucket). Empty until the bucket is provisioned.
  static const audioBaseUrl = String.fromEnvironment('AUDIO_BASE_URL');
}
