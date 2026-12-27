import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/routes/app_routes.dart';
import '../remote/remote_config_service.dart';
import '../remote/remote_values.dart';
import '../services/storage_service.dart';
import 'ads_config.dart';

/// Loads and shows every ad in the app.
///
/// Which ads show is decided in Firebase Remote Config (key `ads_config`),
/// not by the user: [allOn] is the master switch and [appOpenOn],
/// [bannerOn], [interstitialOn] one ad type each. Changes from Firebase
/// apply while the app is open. [AdsConfig] holds a hard build-time switch.
class AdsService extends GetxService with WidgetsBindingObserver {
  AdsService(this._storage, {this.startSdk = true});

  // Kept for the constructor signature used across the app and tests.
  // ignore: unused_field
  final StorageService _storage;

  /// false in tests: the Google Mobile Ads SDK is never touched.
  final bool startSdk;

  final allOn = AdsRemote.defaults.allAds.obs;
  final appOpenOn = AdsRemote.defaults.appOpen.obs;
  final bannerOn = AdsRemote.defaults.banner.obs;
  final interstitialOn = AdsRemote.defaults.interstitial.obs;

  AdsRemote _remote = AdsRemote.defaults;
  Worker? _remoteWorker;

  /// The ads settings in effect (from Firebase, or the defaults).
  AdsRemote get remote => _remote;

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
    final rc = RemoteConfigService.maybe;
    if (rc != null) {
      applyRemote(rc.ads.value);
      _remoteWorker = ever<AdsRemote>(rc.ads, applyRemote);
    } else {
      applyRemote(AdsRemote.defaults);
    }
    return this;
  }

  /// Applies the ads settings from Firebase Remote Config.
  void applyRemote(AdsRemote r) {
    _remote = r;
    allOn.value = r.allAds;
    appOpenOn.value = r.appOpen;
    bannerOn.value = r.banner;
    interstitialOn.value = r.interstitial;
    if (!appOpenEffective) {
      _appOpen?.dispose();
      _appOpen = null;
    } else {
      _loadAppOpen();
    }
    if (!interstitialEffective) {
      _interstitial?.dispose();
      _interstitial = null;
    } else {
      _loadInterstitial();
    }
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
            _remote.appOpenCooldownSeconds) {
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
    if (_actions % _remote.actionsPerInterstitial != 0) return;
    final last = _lastFullScreen;
    if (last != null &&
        DateTime.now().difference(last).inSeconds <
            _remote.interstitialCooldownSeconds) {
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
    _remoteWorker?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _appOpen?.dispose();
    _interstitial?.dispose();
    super.onClose();
  }
}
