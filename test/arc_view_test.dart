import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:measurekit/core/services/feedback_service.dart';
import 'package:measurekit/core/services/history_service.dart';
import 'package:measurekit/core/services/settings_service.dart';
import 'package:measurekit/core/services/storage_service.dart';
import 'package:measurekit/features/arc/controller/arc_controller.dart';
import 'package:measurekit/features/arc/view/arc_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => '.',
        );
    final storage = await StorageService().init();
    Get.put(storage, permanent: true);
    final settings = Get.put(SettingsService(storage).init(), permanent: true);
    Get.put(HistoryService(storage).init(), permanent: true);
    Get.put(FeedbackService(settings), permanent: true);
  });

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.6;
    Get.put(ArcController());
    await t.pumpWidget(const GetMaterialApp(home: ArcView()));
    await t.pumpAndSettle();
  }

  tearDown(() => Get.delete<ArcController>(force: true));

  testWidgets('shows hint, then results for radius + angle', (t) async {
    await pump(t);
    expect(find.text('Enter two values to see the arc.'), findsOneWidget);
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), '10');
    await t.enterText(fields.at(1), '90');
    await t.pumpAndSettle();
    expect(find.text('15.708 cm'), findsOneWidget); // arc length
    expect(find.text('90.00°'), findsOneWidget);
    expect(find.text('14.142 cm'), findsOneWidget); // chord
  });

  testWidgets('chord + height mode and unit switch', (t) async {
    await pump(t);
    await t.tap(find.text('Chord + Height'));
    await t.pumpAndSettle();
    expect(find.text('Height / rise (h)'), findsOneWidget);
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), '8');
    await t.enterText(fields.at(1), '2');
    await t.pumpAndSettle();
    expect(find.text('5.000 cm'), findsOneWidget); // radius
    await t.tap(find.text('in'));
    await t.pumpAndSettle();
    expect(find.text('5.000 in'), findsOneWidget);
  });

  testWidgets('shows error for impossible chord', (t) async {
    await pump(t);
    await t.tap(find.text('Chord + Radius'));
    await t.pumpAndSettle();
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), '20');
    await t.enterText(fields.at(1), '5');
    await t.pumpAndSettle();
    expect(find.textContaining('longer than the diameter'), findsOneWidget);
  });

  testWidgets('comma decimal works and save adds history', (t) async {
    await pump(t);
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), '2,5');
    await t.enterText(fields.at(1), '180');
    await t.pumpAndSettle();
    expect(find.text('7.854 cm'), findsOneWidget);
    final before = Get.find<HistoryService>().entries.length;
    await t.tap(find.byTooltip('Save to history'));
    await t.pump(const Duration(seconds: 1));
    final h = Get.find<HistoryService>();
    expect(h.entries.length, before + 1);
    expect(h.entries.first.value, 'L = 7.854 cm');
    await t.pumpAndSettle(const Duration(seconds: 5));
  });
}
