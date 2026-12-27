import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../ads/ads_service.dart';
import '../services/storage_service.dart';
import 'remote_values.dart';

/// Reads the ads JSON and the legal links from Firebase Remote Config.
///
/// The last values fetched are kept on the device, so the app starts with
/// them even offline. Without Firebase (no google-services.json, or in
/// tests) the built-in defaults are used and nothing fails.
class RemoteConfigService extends GetxService {
  RemoteConfigService(this._storage, {this.useFirebase = true});

  final StorageService _storage;

  /// false in tests: Firebase is never touched.
  final bool useFirebase;

  static const _kAds = 'remote_ads_config';
  static const _kPrivacy = 'remote_privacy_url';
  static const _kTerms = 'remote_terms_url';

  final ads = AdsRemote.defaults.obs;
  final privacyUrl = ''.obs;
  final termsUrl = ''.obs;

  /// True once Firebase started and Remote Config answered.
  final firebaseReady = false.obs;

  FirebaseRemoteConfig? _rc;
  StreamSubscription<RemoteConfigUpdate>? _updates;

  static RemoteConfigService? get maybe =>
      Get.isRegistered<RemoteConfigService>()
      ? Get.find<RemoteConfigService>()
      : null;

  Future<RemoteConfigService> init() async {
    // 1. Last values seen on this device.
    apply(
      adsJson: _storage.read<String>(_kAds),
      privacy: _storage.read<String>(_kPrivacy),
      terms: _storage.read<String>(_kTerms),
      save: false,
    );
    // 2. Firebase, without ever holding up the app for long.
    if (useFirebase && !kIsWeb) {
      try {
        await _startFirebase().timeout(const Duration(seconds: 4));
      } catch (e) {
        debugPrint('RemoteConfig: not available ($e)');
      }
    }
    return this;
  }

  Future<void> _startFirebase() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    final rc = FirebaseRemoteConfig.instance;
    _rc = rc;
    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: kReleaseMode
            ? const Duration(minutes: 30)
            : Duration.zero,
      ),
    );
    await rc.setDefaults({
      RemoteKeys.adsConfig: AdsRemote.defaultJson,
      RemoteKeys.privacyPolicyUrl: '',
      RemoteKeys.termsUrl: '',
    });
    await rc.activate();
    firebaseReady.value = true;
    _readFromFirebase();
    // Fresh values in the background, then live updates while open.
    unawaited(refresh());
    _updates = rc.onConfigUpdated.listen((_) async {
      try {
        await rc.activate();
        _readFromFirebase();
      } catch (_) {}
    }, onError: (Object _) {});
  }

  /// Fetches the newest values from Firebase and applies them.
  Future<void> refresh() async {
    final rc = _rc;
    if (rc == null) return;
    try {
      await rc.fetchAndActivate();
      _readFromFirebase();
    } catch (e) {
      debugPrint('RemoteConfig: fetch failed ($e)');
    }
  }

  void _readFromFirebase() {
    final rc = _rc;
    if (rc == null) return;
    final source = rc.getValue(RemoteKeys.adsConfig).source;
    apply(
      // A value only from in-app defaults must not wipe a cached remote one.
      adsJson: source == ValueSource.valueRemote
          ? rc.getString(RemoteKeys.adsConfig)
          : _storage.read<String>(_kAds),
      privacy: rc.getString(RemoteKeys.privacyPolicyUrl).isNotEmpty
          ? rc.getString(RemoteKeys.privacyPolicyUrl)
          : _storage.read<String>(_kPrivacy),
      terms: rc.getString(RemoteKeys.termsUrl).isNotEmpty
          ? rc.getString(RemoteKeys.termsUrl)
          : _storage.read<String>(_kTerms),
    );
  }

  /// Applies remote values (also used by tests).
  void apply({
    String? adsJson,
    String? privacy,
    String? terms,
    bool save = true,
  }) {
    ads.value = AdsRemote.parse(adsJson);
    // Applied at once, so a change in Firebase shows while the app is open.
    AdsService.maybe?.applyRemote(ads.value);
    privacyUrl.value = cleanUrl(privacy);
    termsUrl.value = cleanUrl(terms);
    if (save) {
      if (adsJson != null && adsJson.trim().isNotEmpty) {
        _storage.write(_kAds, adsJson);
      }
      if (privacyUrl.value.isNotEmpty) {
        _storage.write(_kPrivacy, privacyUrl.value);
      }
      if (termsUrl.value.isNotEmpty) _storage.write(_kTerms, termsUrl.value);
    }
  }

  @override
  void onClose() {
    _updates?.cancel();
    super.onClose();
  }
}
