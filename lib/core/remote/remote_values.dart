import 'dart:convert';

/// Ads settings read from the Firebase Remote Config key `ads_config`.
///
/// The value is one small JSON object. Switches use 1 = on, 0 = off
/// (true/false and "1"/"0" work too). Any key left out keeps its default,
/// and a broken JSON falls back to the defaults, so ads stay as built.
///
/// ```json
/// {
///   "ads": 1,
///   "app_open": 1,
///   "banner": 1,
///   "interstitial": 1,
///   "interstitial_cooldown_sec": 60,
///   "interstitial_every": 1,
///   "app_open_cooldown_sec": 30,
///   "app_open_id": "",
///   "banner_id": "",
///   "interstitial_id": ""
/// }
/// ```
///  * `ads`: master switch, 0 hides every ad.
///  * `app_open`, `banner`, `interstitial`: one ad type each.
///  * `*_id`: your AdMob ad unit IDs; empty keeps the IDs built into the app.
class AdsRemote {
  const AdsRemote({
    this.allAds = true,
    this.appOpen = true,
    this.banner = true,
    this.interstitial = true,
    this.interstitialCooldownSeconds = 60,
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
