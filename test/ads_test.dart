import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:measurekit/core/ads/ads_config.dart';
import 'package:measurekit/core/ads/ads_service.dart';
import 'package:measurekit/core/ads/banner_ad_box.dart';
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

  tearDown(() => Get.delete<AdsService>(force: true));

  test('config uses Google test ad units while developing', () {
    expect(AdsConfig.useTestAds, isTrue);
    expect(AdsConfig.bannerId, startsWith('ca-app-pub-3940256099942544/'));
    expect(
      AdsConfig.interstitialId,
      startsWith('ca-app-pub-3940256099942544/'),
    );
    expect(AdsConfig.appOpenId, startsWith('ca-app-pub-3940256099942544/'));
    expect(AdsConfig.interstitialCooldownSeconds, greaterThan(0));
  });

  test('each ad switch turns off and on and is remembered', () async {
    final a = await AdsService(storage, startSdk: false).init();
    a.setBanner(false);
    a.setInterstitial(false);
    a.setAppOpen(false);
    final b = await AdsService(storage, startSdk: false).init();
    expect(b.bannerOn.value, isFalse);
    expect(b.interstitialOn.value, isFalse);
    expect(b.appOpenOn.value, isFalse);
    b.setBanner(true);
    b.setInterstitial(true);
    b.setAppOpen(true);
    final c = await AdsService(storage, startSdk: false).init();
    expect(c.bannerOn.value, isTrue);
    expect(c.interstitialOn.value, isTrue);
    expect(c.appOpenOn.value, isTrue);
  });

  test(
    'All ads switch turns every type off and on, and is remembered',
    () async {
      final a = await AdsService(storage, startSdk: false).init();
      a.setAppOpen(true);
      a.setBanner(true);
      a.setInterstitial(true);
      a.setAll(false);
      expect(a.appOpenEffective, isFalse);
      expect(a.bannerEffective, isFalse);
      expect(a.interstitialEffective, isFalse);
      // Each type keeps its own setting while every ad is off.
      expect(a.bannerOn.value, isTrue);

      final b = await AdsService(storage, startSdk: false).init();
      expect(b.allOn.value, isFalse);
      expect(b.bannerEffective, isFalse);
      b.setAll(true);
      expect(b.appOpenEffective, isTrue);
      expect(b.bannerEffective, isTrue);
      expect(b.interstitialEffective, isTrue);

      final c = await AdsService(storage, startSdk: false).init();
      expect(c.allOn.value, isTrue);
    },
  );

  test('one type off leaves the others on', () async {
    final a = await AdsService(storage, startSdk: false).init();
    a.setAll(true);
    a.setAppOpen(true);
    a.setBanner(false);
    a.setInterstitial(true);
    expect(a.bannerEffective, isFalse);
    expect(a.appOpenEffective, isTrue);
    expect(a.interstitialEffective, isTrue);
    a.setBanner(true);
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
