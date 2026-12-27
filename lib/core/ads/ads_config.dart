import '../remote/remote_config_service.dart';

/// Build-time ad settings. Which ads show, how often, and the live ad unit
/// IDs come from Firebase Remote Config (key `ads_config`, see
/// lib/core/remote/remote_values.dart). There are no ad switches in the
/// app's Settings any more.
///
/// To go live:
///  1. Put your AdMob App ID in android/app/src/main/AndroidManifest.xml
///     (com.google.android.gms.ads.APPLICATION_ID).
///  2. Put your ad unit IDs in the `ads_config` JSON in Firebase (or below)
///     and set [useTestAds] to false.
class AdsConfig {
  AdsConfig._();

  /// Build-time master switch. false = no ads anywhere and the SDK is never
  /// started, whatever Firebase says.
  static const bool enabled = true;

  /// true = Google's official test ads (safe while developing). Ad unit IDs
  /// from Firebase are only used when this is false.
  static const bool useTestAds = true;

  // Google's official Android test ad unit IDs.
  static const _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  // Fallback live ad unit IDs, used when Firebase gives none.
  static const _liveAppOpen = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const _liveBanner = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const _liveInterstitial = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  static String _pick(String test, String remote, String live) {
    if (useTestAds) return test;
    return remote.isNotEmpty ? remote : live;
  }

  static String get appOpenId => _pick(
    _testAppOpen,
    RemoteConfigService.maybe?.ads.value.appOpenId ?? '',
    _liveAppOpen,
  );
  static String get bannerId => _pick(
    _testBanner,
    RemoteConfigService.maybe?.ads.value.bannerId ?? '',
    _liveBanner,
  );
  static String get interstitialId => _pick(
    _testInterstitial,
    RemoteConfigService.maybe?.ads.value.interstitialId ?? '',
    _liveInterstitial,
  );
}
