import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:measurekit/core/ads/ads_config.dart';
import 'package:measurekit/core/ads/ads_service.dart';
import 'package:measurekit/core/ads/banner_ad_box.dart';
import 'package:measurekit/core/remote/remote_config_service.dart';
import 'package:measurekit/core/remote/remote_values.dart';
import 'package:measurekit/core/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => '.',
        );
    storage = await StorageService().init();
  });

  setUp(() async => storage.box.erase());

  tearDown(() {
    Get.delete<AdsService>(force: true);
    Get.delete<RemoteConfigService>(force: true);
  });

  Future<RemoteConfigService> remote() async =>
      Get.put(await RemoteConfigService(storage, useFirebase: false).init());

  test('config uses Google test ad units while developing', () {
    expect(AdsConfig.useTestAds, isTrue);
    expect(AdsConfig.bannerId, startsWith('ca-app-pub-3940256099942544/'));
    expect(
      AdsConfig.interstitialId,
      startsWith('ca-app-pub-3940256099942544/'),
    );
    expect(AdsConfig.appOpenId, startsWith('ca-app-pub-3940256099942544/'));
  });

  group('ads JSON', () {
    test('1 = on, 0 = off', () {
      final r = AdsRemote.parse(
        '{"ads":1,"app_open":0,"banner":1,"interstitial":0}',
      );
      expect(r.allAds, isTrue);
      expect(r.appOpen, isFalse);
      expect(r.banner, isTrue);
      expect(r.interstitial, isFalse);
    });

    test('true/false and "1"/"0" also work', () {
      final r = AdsRemote.parse('{"ads":"0","banner":false,"app_open":true}');
      expect(r.allAds, isFalse);
      expect(r.banner, isFalse);
      expect(r.appOpen, isTrue);
    });

    test('missing keys keep defaults; broken JSON gives defaults', () {
      final r = AdsRemote.parse('{"banner":0}');
      expect(r.banner, isFalse);
      expect(r.allAds, isTrue);
      expect(r.interstitialCooldownSeconds, 0);
      expect(r.homeTap, isTrue);
      expect(r.toolOn('ruler'), isTrue);
      expect(AdsRemote.parse('not json').allAds, isTrue);
      expect(AdsRemote.parse('').banner, isTrue);
      expect(AdsRemote.parse(null).interstitial, isTrue);
    });

    test('numbers and ad unit IDs are read', () {
      final r = AdsRemote.parse(
        '{"interstitial_cooldown_sec":120,"interstitial_every":3,'
        '"app_open_cooldown_sec":"45","banner_id":"ca-app-pub-1/2",'
        '"app_open_id":"bad"}',
      );
      expect(r.interstitialCooldownSeconds, 120);
      expect(r.actionsPerInterstitial, 3);
      expect(r.appOpenCooldownSeconds, 45);
      expect(r.bannerId, 'ca-app-pub-1/2');
      expect(r.appOpenId, isEmpty);
    });

    test('default JSON round-trips', () {
      final r = AdsRemote.parse(AdsRemote.defaultJson);
      expect(r.toJson(), AdsRemote.defaults.toJson());
    });
  });

  test('Home tap ad: on for every tool, each tool switchable', () async {
    final rc = await remote();
    final a = Get.put(await AdsService(storage, startSdk: false).init());
    a.onSplashFinished(firstLaunch: false);
    expect(
      a.canShowInterstitial(AdsService.placementHomeTap, toolId: 'ruler'),
      isTrue,
    );
    rc.apply(adsJson: '{"tools":{"ruler":0,"compass":1}}');
    expect(
      a.canShowInterstitial(AdsService.placementHomeTap, toolId: 'ruler'),
      isFalse,
    );
    expect(
      a.canShowInterstitial(AdsService.placementHomeTap, toolId: 'compass'),
      isTrue,
    );
    expect(
      a.canShowInterstitial(AdsService.placementHomeTap, toolId: 'lux'),
      isTrue,
    );
    rc.apply(adsJson: '{"home_tap":0,"save":1}');
    expect(
      a.canShowInterstitial(AdsService.placementHomeTap, toolId: 'lux'),
      isFalse,
    );
    expect(a.canShowInterstitial(AdsService.placementSave), isTrue);
    rc.apply(adsJson: '{"interstitial":0}');
    expect(a.canShowInterstitial(AdsService.placementSave), isFalse);
  });

  test('tap without a loaded ad still opens the tool', () async {
    final a = await AdsService(storage, startSdk: false).init();
    a.onSplashFinished(firstLaunch: false);
    var opened = 0;
    for (var i = 0; i < 3; i++) {
      a.showInterstitial(
        AdsService.placementHomeTap,
        toolId: 'ruler',
        then: () => opened++,
      );
    }
    expect(opened, 3);
  });

  test('default JSON lists every tool', () {
    final m = AdsRemote.defaults.toJson();
    expect((m['tools'] as Map).containsKey('ruler'), isTrue);
    expect((m['tools'] as Map).containsKey('compass'), isTrue);
  });

  test('Firebase values switch each ad type off and on live', () async {
    final rc = await remote();
    final a = Get.put(await AdsService(storage, startSdk: false).init());
    expect(a.bannerEffective, isTrue);
    rc.apply(adsJson: '{"ads":1,"app_open":1,"banner":0,"interstitial":1}');
    expect(a.bannerEffective, isFalse);
    expect(a.appOpenEffective, isTrue);
    expect(a.interstitialEffective, isTrue);
    rc.apply(adsJson: '{"ads":0}');
    expect(a.appOpenEffective, isFalse);
    expect(a.bannerEffective, isFalse);
    expect(a.interstitialEffective, isFalse);
    rc.apply(adsJson: '{"ads":1}');
    expect(a.bannerEffective, isTrue);
  });

  test('last Firebase values are remembered for the next launch', () async {
    final rc = await remote();
    rc.apply(
      adsJson: '{"banner":0}',
      privacy: 'https://example.com/privacy',
      terms: 'not a link',
    );
    Get.delete<RemoteConfigService>(force: true);
    final again = await remote();
    expect(again.ads.value.banner, isFalse);
    expect(again.privacyUrl.value, 'https://example.com/privacy');
    expect(again.termsUrl.value, isEmpty);
  });

  test('full-screen ads wait for the splash to finish', () async {
    final a = await AdsService(storage, startSdk: false).init();
    expect(a.splashDone, isFalse);
    a.onAction();
    expect(a.showingFullScreen.value, isFalse);
    a.onSplashFinished(firstLaunch: true);
    expect(a.splashDone, isTrue);
  });

  test('without the SDK, actions are safe no-ops', () async {
    final a = await AdsService(storage, startSdk: false).init();
    expect(a.sdkAllowed, isFalse);
    expect(a.bannerActive, isFalse);
    for (var i = 0; i < 5; i++) {
      a.onAction();
    }
    expect(a.showingFullScreen.value, isFalse);
  });

  testWidgets('banner shell shows the screen untouched when ads are off', (
    t,
  ) async {
    Get.put(await AdsService(storage, startSdk: false).init());
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => BannerAdShell(child: child),
        home: const Scaffold(body: Text('screen')),
      ),
    );
    expect(find.text('screen'), findsOneWidget);
  });
}
