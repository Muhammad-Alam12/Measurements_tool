import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/routes/app_routes.dart';
import '../services/storage_service.dart';
import 'ads_config.dart';

/// Loads and shows every ad in the app.
///
/// Switches, all saved locally and changeable at runtime from Settings:
///  * [allOn]: every ad at once. Off means no ad of any kind shows, while
///    each type keeps its own setting for when ads come back on.
///  * [appOpenOn], [bannerOn], [interstitialOn]: one ad type each.
/// [AdsConfig] holds the build-time defaults and a hard master switch.
class AdsService extends GetxService with WidgetsBindingObserver {
  AdsService(this._storage, {this.startSdk = true});

  final StorageService _storage;

  /// false in tests: the Google Mobile Ads SDK is never touched.
  final bool startSdk;

  static const _kAll = 'ads_all';
  static const _kAppOpen = 'ads_app_open';
  static const _kBanner = 'ads_banner';
  static const _kInterstitial = 'ads_interstitial';

  final allOn = AdsConfig.allOnByDefault.obs;
  final appOpenOn = AdsConfig.appOpen.obs;
  final bannerOn = AdsConfig.banner.obs;
  final interstitialOn = AdsConfig.interstitial.obs;

  /// Becomes true once the SDK has started.
  final sdkStarted = false.obs;

  /// True while a full-screen ad is on screen.
  final showingFullScreen = false.obs;

  /// The route on screen, so banners stay off the splash.
  final currentRoute = ''.obs;

  /// Full-screen ads wait until the splash is done.
  bool _splashDone = false;

  /// True on the very first launch: no app-open ad over onboarding.
  bool _firstLaunch = false;

  bool _sdkReady = false;
  AppOpenAd? _appOpen;
  InterstitialAd? _interstitial;
  bool _loadingAppOpen = false;
  bool _loadingInterstitial = false;
  bool _showFirstAppOpen = true;
  DateTime? _lastFullScreen;
  DateTime? _lastAppOpen;
  int _actions = 0;

  static AdsService? get maybe =>
      Get.isRegistered<AdsService>() ? Get.find<AdsService>() : null;

  bool get sdkAllowed =>
      AdsConfig.enabled &&
      startSdk &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android;

  Future<AdsService> init() async {
    allOn.value = _storage.read<bool>(_kAll) ?? AdsConfig.allOnByDefault;
    appOpenOn.value = _storage.read<bool>(_kAppOpen) ?? AdsConfig.appOpen;
    bannerOn.value = _storage.read<bool>(_kBanner) ?? AdsConfig.banner;
    interstitialOn.value =
        _storage.read<bool>(_kInterstitial) ?? AdsConfig.interstitial;
    return this;
  }

  /// Starts the ads SDK. Called after the first frame so ads can never
  /// stop the app from opening; any failure just means no ads.
  Future<void> start() async {
    if (!sdkAllowed || _sdkReady) return;
    try {
      await MobileAds.instance.initialize().timeout(
        const Duration(seconds: 15),
      );
      _sdkReady = true;
      sdkStarted.value = true;
    } catch (_) {
      _sdkReady = false;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _loadAppOpen();
    _loadInterstitial();
  }

  bool get sdkReady => _sdkReady;

  /// Whether each ad type is in effect right now (its own switch AND the
  /// all-ads switch AND the build-time master switch).
  bool get appOpenEffective =>
      AdsConfig.enabled && allOn.value && appOpenOn.value;
  bool get bannerEffective =>
      AdsConfig.enabled && allOn.value && bannerOn.value;
  bool get interstitialEffective =>
      AdsConfig.enabled && allOn.value && interstitialOn.value;

  bool get bannerActive => _sdkReady && bannerEffective;

  // ---- switches -------------------------------------------------------

  /// Turns every ad off or on at once.
  void setAll(bool v) {
    allOn.value = v;
    _storage.write(_kAll, v);
    if (v) {
      _loadAppOpen();
      _loadInterstitial();
    } else {
      _dropLoaded();
    }
  }

  void _dropLoaded() {
    _appOpen?.dispose();
    _appOpen = null;
    _interstitial?.dispose();
    _interstitial = null;
  }

  /// Called by the splash once it hands over to the first real screen.
  /// The first app-open ad can show from here on, except on the very
  /// first launch (onboarding stays ad-free of full-screen ads).
  void onSplashFinished({required bool firstLaunch}) {
    _splashDone = true;
    _firstLaunch = firstLaunch;
    if (firstLaunch) {
      _showFirstAppOpen = false;
      return;
    }
    if (_showFirstAppOpen && _appOpen != null) {
      _showFirstAppOpen = false;
      _showAppOpen();
    }
  }

  bool get splashDone => _splashDone;

  void setAppOpen(bool v) {
    appOpenOn.value = v;
    _storage.write(_kAppOpen, v);
    if (v) {
      _loadAppOpen();
    } else {
      _appOpen?.dispose();
      _appOpen = null;
    }
  }

  void setBanner(bool v) {
    bannerOn.value = v;
    _storage.write(_kBanner, v);
  }

  void setInterstitial(bool v) {
    interstitialOn.value = v;
    _storage.write(_kInterstitial, v);
    if (v) {
      _loadInterstitial();
    } else {
      _interstitial?.dispose();
      _interstitial = null;
    }
  }

  // ---- app open -------------------------------------------------------

  void _loadAppOpen() {
    if (!_sdkReady ||
        !appOpenEffective ||
        _appOpen != null ||
        _loadingAppOpen) {
      return;
    }
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: AdsConfig.appOpenId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingAppOpen = false;
          _appOpen = ad;
          if (_showFirstAppOpen && _splashDone && !_firstLaunch) {
            _showFirstAppOpen = false;
            _showAppOpen();
          }
        },
        onAdFailedToLoad: (ad) {
          _loadingAppOpen = false;
          _showFirstAppOpen = false;
        },
      ),
    );
  }

  void _showAppOpen() {
    final ad = _appOpen;
    if (ad == null ||
        !appOpenEffective ||
        !_splashDone ||
        showingFullScreen.value) {
      return;
    }
    final last = _lastAppOpen;
    if (last != null &&
        DateTime.now().difference(last).inSeconds <
            AdsConfig.appOpenCooldownSeconds) {
      return;
    }
    _appOpen = null;
    ad.fullScreenContentCallback = _callback(
      onDone: () {
        _lastAppOpen = DateTime.now();
        _loadAppOpen();
      },
    );
    showingFullScreen.value = true;
    ad.show();
  }

  bool _wasInBackground = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only a real trip to the background counts. A permission dialog only
    // makes the app "inactive", so it never triggers an app-open ad.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasInBackground = true;
      return;
    }
    if (state != AppLifecycleState.resumed || !_wasInBackground) return;
    _wasInBackground = false;
    if (!_splashDone || currentRoute.value == Routes.onboarding) return;
    if (_appOpen != null) {
      _showAppOpen();
    } else {
      _loadAppOpen();
    }
  }

  // ---- interstitial ---------------------------------------------------

  void _loadInterstitial() {
    if (!_sdkReady ||
        !interstitialEffective ||
        _interstitial != null ||
        _loadingInterstitial) {
      return;
    }
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdsConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (_) => _loadingInterstitial = false,
      ),
    );
  }

  /// Call on any user action (opening a tool, saving, freezing a photo).
  /// Shows a full-screen ad when it is on, loaded, and past the cooldown.
  void onAction() {
    if (!_sdkReady || !interstitialEffective || !_splashDone) return;
    _actions++;
    if (_actions % AdsConfig.actionsPerInterstitial != 0) return;
    final last = _lastFullScreen;
    if (last != null &&
        DateTime.now().difference(last).inSeconds <
            AdsConfig.interstitialCooldownSeconds) {
      return;
    }
    final ad = _interstitial;
    if (ad == null || showingFullScreen.value) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    ad.fullScreenContentCallback = _callback(onDone: _loadInterstitial);
    showingFullScreen.value = true;
    ad.show();
  }

  FullScreenContentCallback<T> _callback<T extends Ad>({
    required VoidCallback onDone,
  }) {
    return FullScreenContentCallback<T>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        showingFullScreen.value = false;
        _lastFullScreen = DateTime.now();
        onDone();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        showingFullScreen.value = false;
        onDone();
      },
    );
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _appOpen?.dispose();
    _interstitial?.dispose();
    super.onClose();
  }
}
