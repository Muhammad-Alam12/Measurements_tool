/// One place to switch every ad on or off and set the AdMob IDs.
///
/// To go live:
///  1. Put your AdMob App ID in android/app/src/main/AndroidManifest.xml
///     (com.google.android.gms.ads.APPLICATION_ID).
///  2. Paste your ad unit IDs below and set [useTestAds] to false.
class AdsConfig {
  AdsConfig._();

  /// Build-time master switch. false = no ads anywhere and the SDK is never
  /// started (the Ads section also disappears from Settings).
  static const bool enabled = true;

  /// Default for the in-app "All ads" switch on a fresh install. Users (or
  /// you, while testing) can flip it in Settings > Ads at any time.
  static const bool allOnByDefault = true;

  /// Full-screen ad when the app opens and when it comes back from the
  /// background.
  static const bool appOpen = true;

  /// Banner at the bottom of every screen.
  static const bool banner = true;

  /// Full-screen ad on actions (opening a tool, saving a measurement).
  static const bool interstitial = true;

  /// Shortest gap between two full-screen ads. AdMob may limit or suspend
  /// accounts that show full-screen ads too often, so keep this above 0.
  static const int interstitialCooldownSeconds = 60;

  /// Show a full-screen ad every N actions (1 = every action, subject to the
  /// cooldown above).
  static const int actionsPerInterstitial = 1;

  /// Shortest gap before an app-open ad shows again after coming back.
  static const int appOpenCooldownSeconds = 30;

  /// When true, Settings shows an "Ads" section with a switch for each ad
  /// type, so ads can be turned off and on inside the app.
  static const bool showAdSwitchesInSettings = true;

  /// true = Google's official test ads (safe while developing).
  static const bool useTestAds = true;

  // Google's official Android test ad unit IDs.
  static const _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  // Your real ad unit IDs from AdMob.
  static const _liveAppOpen = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const _liveBanner = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const _liveInterstitial = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  static String get appOpenId => useTestAds ? _testAppOpen : _liveAppOpen;
  static String get bannerId => useTestAds ? _testBanner : _liveBanner;
  static String get interstitialId =>
      useTestAds ? _testInterstitial : _liveInterstitial;
}
