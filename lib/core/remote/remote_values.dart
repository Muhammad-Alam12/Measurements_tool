import 'dart:convert';

import '../constants/tools.dart';

/// Ads settings read from the Firebase Remote Config key `ads_config`.
///
/// One small JSON object. Switches use 1 = on, 0 = off (true/false and
/// "1"/"0" work too). A key left out keeps its default, and broken JSON
/// falls back to the defaults.
///
/// ```json
/// {
///   "ads": 1,
///   "app_open": 1,
///   "banner": 1,
///   "interstitial": 1,
///   "home_tap": 1,
///   "save": 1,
///   "camera_capture": 1,
///   "tools": {"ruler": 1, "compass": 1, "...": 1},
///   "interstitial_cooldown_sec": 0,
///   "interstitial_every": 1,
///   "app_open_cooldown_sec": 30,
///   "app_open_id": "",
///   "banner_id": "",
///   "interstitial_id": ""
/// }
/// ```
///  * `ads`: master switch, 0 hides every ad.
///  * `app_open`, `banner`, `interstitial`: each ad type.
///  * `home_tap`: full-screen ad on every tool tap on Home.
///  * `save`, `camera_capture`: full-screen ad on saving / taking a photo.
///  * `tools`: the Home-tap ad for each tool, by id (a missing tool = on).
///  * `interstitial_cooldown_sec`: shortest gap between full-screen ads
///    (0 = every tap). `interstitial_every`: show on every Nth tap.
///  * `*_id`: AdMob ad unit IDs; empty keeps the IDs built into the app.
class AdsRemote {
  const AdsRemote({
    this.allAds = true,
    this.appOpen = true,
    this.banner = true,
    this.interstitial = true,
    this.homeTap = true,
    this.save = true,
    this.cameraCapture = true,
    this.tools = const {},
    this.interstitialCooldownSeconds = 0,
    this.actionsPerInterstitial = 1,
    this.appOpenCooldownSeconds = 30,
    this.appOpenId = '',
    this.bannerId = '',
    this.interstitialId = '',
  });

  final bool allAds;
  final bool appOpen;
  final bool banner;
  final bool interstitial;

  /// Full-screen ad on every tool tap on Home.
  final bool homeTap;

  /// Full-screen ad after saving a measurement.
  final bool save;

  /// Full-screen ad after freezing a camera photo.
  final bool cameraCapture;

  /// Per-tool switch for the Home-tap ad, by tool id. Missing = on.
  final Map<String, bool> tools;

  bool toolOn(String? id) => id == null || (tools[id] ?? true);

  final int interstitialCooldownSeconds;
  final int actionsPerInterstitial;
  final int appOpenCooldownSeconds;
  final String appOpenId;
  final String bannerId;
  final String interstitialId;

  static const defaults = AdsRemote();

  /// The JSON published as the in-app default for `ads_config`.
  static String get defaultJson => jsonEncode(defaults.toJson());

  Map<String, Object> toJson() => {
    'ads': allAds ? 1 : 0,
    'app_open': appOpen ? 1 : 0,
    'banner': banner ? 1 : 0,
    'interstitial': interstitial ? 1 : 0,
    'home_tap': homeTap ? 1 : 0,
    'save': save ? 1 : 0,
    'camera_capture': cameraCapture ? 1 : 0,
    'tools': {for (final t in Tools.all) t.id: toolOn(t.id) ? 1 : 0},
    'interstitial_cooldown_sec': interstitialCooldownSeconds,
    'interstitial_every': actionsPerInterstitial,
    'app_open_cooldown_sec': appOpenCooldownSeconds,
    'app_open_id': appOpenId,
    'banner_id': bannerId,
    'interstitial_id': interstitialId,
  };

  /// Parses the Remote Config JSON. Never throws.
  static AdsRemote parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return defaults;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return defaults;
      const d = defaults;
      return AdsRemote(
        allAds: _flag(m['ads'], d.allAds),
        appOpen: _flag(m['app_open'], d.appOpen),
        banner: _flag(m['banner'], d.banner),
        interstitial: _flag(m['interstitial'], d.interstitial),
        homeTap: _flag(m['home_tap'], d.homeTap),
        save: _flag(m['save'], d.save),
        cameraCapture: _flag(m['camera_capture'], d.cameraCapture),
        tools: _tools(m['tools']),
        interstitialCooldownSeconds: _int(
          m['interstitial_cooldown_sec'],
          d.interstitialCooldownSeconds,
          min: 0,
        ),
        actionsPerInterstitial: _int(
          m['interstitial_every'],
          d.actionsPerInterstitial,
          min: 1,
        ),
        appOpenCooldownSeconds: _int(
          m['app_open_cooldown_sec'],
          d.appOpenCooldownSeconds,
          min: 0,
        ),
        appOpenId: _str(m['app_open_id']),
        bannerId: _str(m['banner_id']),
        interstitialId: _str(m['interstitial_id']),
      );
    } catch (_) {
      return defaults;
    }
  }

  static bool _flag(Object? v, bool fallback) {
    if (v == null) return fallback;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == '1' || s == 'true' || s == 'on' || s == 'yes') return true;
    if (s == '0' || s == 'false' || s == 'off' || s == 'no') return false;
    return fallback;
  }

  static Map<String, bool> _tools(Object? v) {
    if (v is! Map) return const {};
    return {for (final e in v.entries) e.key.toString(): _flag(e.value, true)};
  }

  static int _int(Object? v, int fallback, {int min = 0}) {
    int? n;
    if (v is num) n = v.toInt();
    if (v is String) n = int.tryParse(v.trim());
    if (n == null || n < min) return fallback;
    return n;
  }

  static String _str(Object? v) {
    final s = v?.toString().trim() ?? '';
    return s.startsWith('ca-app-pub-') ? s : '';
  }
}

/// Remote Config keys used by the app.
class RemoteKeys {
  RemoteKeys._();

  static const adsConfig = 'ads_config';
  static const privacyPolicyUrl = 'privacy_policy_url';
  static const termsUrl = 'terms_conditions_url';
}

/// Accepts only full http(s) links; anything else counts as "not set".
String cleanUrl(String? raw) {
  final s = raw?.trim() ?? '';
  final u = Uri.tryParse(s);
  if (u == null || !u.hasScheme || u.host.isEmpty) return '';
  if (u.scheme != 'https' && u.scheme != 'http') return '';
  return s;
}
