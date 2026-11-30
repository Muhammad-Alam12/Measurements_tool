import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/storage_service.dart';
import 'ads_config.dart';

/// Loads and shows every ad in the app. Each ad type has a switch that can be
/// turned off and on at runtime (saved locally); [AdsConfig] holds the
/// build-time defaults and a master switch.
class AdsService extends GetxService with WidgetsBindingObserver {
  AdsService(this._storage, {this.startSdk = true});

  final StorageService _storage;

  /// false in tests: the Google Mobile Ads SDK is never touched.
  final bool startSdk;

  static const _kAppOpen = 'ads_app_open';
  static const _kBanner = 'ads_banner';
  static const _kInterstitial = 'ads_interstitial';

  final appOpenOn = AdsConfig.appOpen.obs;
  final bannerOn = AdsConfig.banner.obs;
  final interstitialOn = AdsConfig.interstitial.obs;

  /// Becomes true once the SDK has started.
  final sdkStarted = false.obs;

  /// True while a full-screen ad is on screen.
  final showingFullScreen = false.obs;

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

  bool get bannerActive => _sdkReady && AdsConfig.enabled && bannerOn.value;

  // ---- switches -------------------------------------------------------

  void setAppOpen(bool v) {
    appOpenOn.value = v;
    _storage.write(_kAppOpen, v);
    if (v) _loadAppOpen();
  }

  void setBanner(bool v) {
    bannerOn.value = v;
    _storage.write(_kBanner, v);
  }

  void setInterstitial(bool v) {
    interstitialOn.value = v;
    _storage.write(_kInterstitial, v);
    if (v) _loadInterstitial();
  }

  // ---- app open -------------------------------------------------------

  void _loadAppOpen() {
    if (!_sdkReady || !appOpenOn.value || _appOpen != null || _loadingAppOpen) {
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
          if (_showFirstAppOpen) {
            _showFirstAppOpen = false;
            _showAppOpen();
          }
        },
        onAdFailedToLoad: (_) {
          _loadingAppOpen = false;
          _showFirstAppOpen = false;
        },
      ),
    );
  }

  void _showAppOpen() {
    final ad = _appOpen;
    if (ad == null || !appOpenOn.value || showingFullScreen.value) return;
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_appOpen != null) {
        _showAppOpen();
      } else {
        _loadAppOpen();
      }
    }
  }

  // ---- interstitial ---------------------------------------------------

  void _loadInterstitial() {
    if (!_sdkReady ||
        !interstitialOn.value ||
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
    if (!_sdkReady || !AdsConfig.enabled || !interstitialOn.value) return;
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
