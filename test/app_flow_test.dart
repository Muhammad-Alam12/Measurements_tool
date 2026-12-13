// End-to-end widget tests for the whole app: splash, onboarding, dashboard,
// every tool screen, settings and the ad switches. Platform plugins
// (sensors, camera, permissions, audio, wakelock) are faked so this runs on
// any machine; real sensor values are covered on a device.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:measurekit/app/routes/app_routes.dart';
import 'package:measurekit/core/ads/ads_service.dart';
import 'package:measurekit/core/constants/app_info.dart';
import 'package:measurekit/core/constants/tools.dart';
import 'package:measurekit/core/services/display_service.dart';
import 'package:measurekit/core/services/favorites_service.dart';
import 'package:measurekit/core/services/feedback_service.dart';
import 'package:measurekit/core/services/history_service.dart';
import 'package:measurekit/core/services/permission_service.dart';
import 'package:measurekit/core/services/settings_service.dart';
import 'package:measurekit/core/services/storage_service.dart';
import 'package:measurekit/core/widgets/brand_mark.dart';
import 'package:measurekit/features/home/widgets/tool_card.dart';
import 'package:measurekit/features/splash/view/splash_view.dart';
import 'package:measurekit/main.dart';

const _channels = [
  'plugins.flutter.io/path_provider',
  'measurekit/display',
  'flutter.baseflow.com/permissions/methods',
  'xyz.luan/audioplayers',
  'xyz.luan/audioplayers.global',
  'plugins.flutter.io/camera',
  'plugins.flutter.io/camera_android',
  'hemanthraj/flutter_compass',
  'dev.fluttercommunity.plus/share',
];

Future<void> _mockPlatform() async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final name in _channels) {
    m.setMockMethodCallHandler(MethodChannel(name), (call) async {
      switch (call.method) {
        case 'getApplicationDocumentsDirectory':
        case 'getApplicationSupportDirectory':
        case 'getTemporaryDirectory':
          return Directory.systemTemp.path;
        case 'metrics':
          return {'ydpi': 400.0, 'density': 2.625};
        case 'checkPermissionStatus':
        case 'requestPermissions':
          // 0 = denied: tools show their permission screen.
          if (call.method == 'requestPermissions') {
            final list = (call.arguments as List).cast<int>();
            return {for (final p in list) p: 0};
          }
          return 0;
        case 'shouldShowRequestPermissionRationale':
          return false;
        case 'availableCameras':
          return <dynamic>[];
      }
      return null;
    });
  }
  // Pigeon / basic message channels (wakelock, camera_android) answer with
  // an empty success reply.
  m.setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
  );
}

Future<void> _registerServices() async {
  Get.reset();
  final storage = await StorageService().init();
  await storage.box.erase();
  Get.put(storage, permanent: true);
  final settings = Get.put(SettingsService(storage).init(), permanent: true);
  Get.put(PermissionService(), permanent: true);
  Get.put(HistoryService(storage).init(), permanent: true);
  Get.put(FavoritesService(storage).init(), permanent: true);
  Get.put(await DisplayService(storage).init(), permanent: true);
  Get.put(FeedbackService(settings), permanent: true);
  Get.put(await AdsService(storage, startSdk: false).init(), permanent: true);
}

Future<void> _phone(WidgetTester t) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
}

/// Pumps enough frames for the splash animation and route change.
Future<void> _passSplash(WidgetTester t) async {
  for (var i = 0; i < 30; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pumpAndSettle(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_mockPlatform);
  setUp(_registerServices);

  test('version in pubspec matches the version shown in the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(
      r'^version:\s*([\d.]+)\+(\d+)',
      multiLine: true,
    ).firstMatch(pubspec)!;
    expect(m.group(1), AppInfo.version);
    expect(int.parse(m.group(2)!), AppInfo.build);
  });

  test('launcher icon, adaptive icon and splash resources exist', () {
    const res = 'android/app/src/main/res';
    for (final d in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      for (final f in [
        'ic_launcher',
        'ic_launcher_round',
        'ic_launcher_foreground',
        'ic_launcher_background',
        'ic_launcher_monochrome',
      ]) {
        expect(
          File('$res/mipmap-$d/$f.png').existsSync(),
          isTrue,
          reason: '$d/$f',
        );
      }
      expect(File('$res/drawable-$d/splash_logo.png').existsSync(), isTrue);
      expect(
        File('$res/drawable-$d/splash_logo_android12.png').existsSync(),
        isTrue,
      );
    }
    expect(File('$res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
    expect(
      File('$res/values-v31/styles.xml').readAsStringSync(),
      contains('windowSplashScreenAnimatedIcon'),
    );
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
  });

  testWidgets('brand mark paints at any size and needle angle', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            BrandMark(size: 24, needleDegrees: 0, progress: 0),
            BrandMark(size: 120),
            BrandMark(size: 300, needleDegrees: 90, progress: 0.5),
          ],
        ),
      ),
    );
    expect(find.byType(BrandMark), findsNWidgets(3));
    expect(t.takeException(), isNull);
  });

  testWidgets('first launch: splash, then onboarding, then dashboard', (
    t,
  ) async {
    await _phone(t);
    await t.pumpWidget(const MeasureKitApp());
    await t.pump();
    expect(find.byType(SplashView), findsOneWidget);
    expect(find.text(AppInfo.name), findsWidgets);

    await _passSplash(t);
    expect(Get.currentRoute, Routes.onboarding);
    expect(find.text('Welcome to MeasureKit'), findsOneWidget);
    expect(AdsService.maybe!.splashDone, isTrue);

    // Walk every page with Next.
    for (final title in [
      'Every tool in one place',
      'Real sensor readings',
      'Save & share',
      'Permissions',
    ]) {
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    // Back works, then forward again.
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('Save & share'), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Skip'), findsNothing);
    expect(find.textContaining('Settings > Ads'), findsOneWidget);

    await t.tap(find.text('Get started'));
    await t.pumpAndSettle();
    expect(Get.currentRoute, Routes.home);
    expect(
      Get.find<StorageService>().read<bool>(StorageKeys.onboardingDone),
      isTrue,
    );
    expect(find.text('Tools'), findsWidgets);
  });

  testWidgets('skip on the first page goes straight to the dashboard', (
    t,
  ) async {
    await _phone(t);
    await t.pumpWidget(const MeasureKitApp());
    await _passSplash(t);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(Get.currentRoute, Routes.home);
  });

  testWidgets('returning user: splash goes straight to the dashboard', (
    t,
  ) async {
    await _phone(t);
    await Get.find<StorageService>().write(StorageKeys.onboardingDone, true);
    await t.pumpWidget(const MeasureKitApp());
    await t.pump();
    expect(find.byType(SplashView), findsOneWidget);
    await _passSplash(t);
    expect(Get.currentRoute, Routes.home);
  });

  group('every tool opens from the dashboard and closes cleanly', () {
    for (final tool in Tools.all) {
      testWidgets(tool.title, (t) async {
        await _phone(t);
        await Get.find<StorageService>().write(
          StorageKeys.onboardingDone,
          true,
        );
        await t.pumpWidget(const MeasureKitApp());
        await _passSplash(t);

        // Find it with the dashboard search, as a user would.
        await t.enterText(find.byType(TextField).first, tool.title);
        await t.pumpAndSettle();
        final card = find
            .descendant(
              of: find.byType(ToolCard),
              matching: find.text(tool.title),
            )
            .first;
        await t.ensureVisible(card);
        await t.pumpAndSettle();
        await t.tap(card);
        for (var i = 0; i < 10; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(Get.currentRoute, tool.route);
        expect(find.byType(AppBar), findsWidgets);
        expect(t.takeException(), isNull);

        Get.back<void>();
        for (var i = 0; i < 10; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(Get.currentRoute, Routes.home);
        // Let periodic timers in sensor controllers wind down.
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 6));
      });
    }
  });

  group('Settings > Ads switches', () {
    Future<void> openSettings(WidgetTester t) async {
      await _phone(t);
      await Get.find<StorageService>().write(StorageKeys.onboardingDone, true);
      await t.pumpWidget(const MeasureKitApp());
      await _passSplash(t);
      await t.tap(find.text('Settings').last);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('ads-interstitial')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await t.pumpAndSettle();
    }

    SwitchListTile tile(WidgetTester t, String key) =>
        t.widget<SwitchListTile>(find.byKey(ValueKey(key)));

    testWidgets('each ad type switches off and on on its own', (t) async {
      await openSettings(t);
      final ads = AdsService.maybe!;
      for (final key in ['ads-app-open', 'ads-banner', 'ads-interstitial']) {
        expect(tile(t, key).value, isTrue);
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
        expect(tile(t, key).value, isFalse, reason: key);
      }
      expect(ads.appOpenOn.value, isFalse);
      expect(ads.bannerOn.value, isFalse);
      expect(ads.interstitialOn.value, isFalse);
      expect(ads.allOn.value, isTrue);
      await t.tap(find.byKey(const ValueKey('ads-banner')));
      await t.pumpAndSettle();
      expect(ads.bannerOn.value, isTrue);
      expect(ads.bannerEffective, isTrue);
      expect(ads.interstitialEffective, isFalse);
    });

    testWidgets('All ads turns every ad off and back on', (t) async {
      await openSettings(t);
      final ads = AdsService.maybe!;
      await t.tap(find.byKey(const ValueKey('ads-all')));
      await t.pumpAndSettle();
      expect(ads.allOn.value, isFalse);
      expect(ads.appOpenEffective, isFalse);
      expect(ads.bannerEffective, isFalse);
      expect(ads.interstitialEffective, isFalse);
      // Per-type switches are greyed out but keep their own setting.
      expect(tile(t, 'ads-banner').onChanged, isNull);
      expect(tile(t, 'ads-banner').value, isTrue);
      expect(find.text('Every ad is off'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('ads-all')));
      await t.pumpAndSettle();
      expect(ads.allOn.value, isTrue);
      expect(ads.appOpenEffective, isTrue);
      expect(ads.bannerEffective, isTrue);
      expect(ads.interstitialEffective, isTrue);
      expect(tile(t, 'ads-banner').onChanged, isNotNull);
    });
  });
}
