import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:measurekit/core/constants/tools.dart';
import 'package:measurekit/core/services/feedback_service.dart';
import 'package:measurekit/core/services/history_service.dart';
import 'package:measurekit/core/services/settings_service.dart';
import 'package:measurekit/core/services/storage_service.dart';
import 'package:measurekit/features/camera_measure/controller/camera_measure_controller.dart';
import 'package:measurekit/features/camera_measure/view/camera_measure_view.dart';

void main() {
  group('MeasureGeometry', () {
    test('scale from a card drawn 171.2 px long is 0.5 mm/px', () {
      expect(MeasureGeometry.scale(171.2, 85.6), closeTo(0.5, 1e-9));
    });

    test('scale rejects zero length', () {
      expect(() => MeasureGeometry.scale(0, 85.6), throwsArgumentError);
      expect(() => MeasureGeometry.scale(10, 0), throwsArgumentError);
    });

    test('line length', () {
      final m = MeasureGeometry.measure(MeasureShape.line, const [
        Offset(0, 0),
        Offset(300, 400),
      ], 2)!;
      expect(m.total, closeTo(1000, 1e-9));
    });

    test('path sums segments', () {
      final m = MeasureGeometry.measure(MeasureShape.path, const [
        Offset(0, 0),
        Offset(100, 0),
        Offset(100, 50),
        Offset(40, 130),
      ], 1)!;
      expect(m.segments.length, 3);
      expect(m.total, closeTo(100 + 50 + 100, 1e-9));
    });

    test('rectangle area and perimeter', () {
      final m = MeasureGeometry.measure(MeasureShape.rectangle, const [
        Offset(0, 0),
        Offset(81, 0),
        Offset(81, 200),
        Offset(0, 200),
      ], 10)!;
      expect(m.area, closeTo(810 * 2000, 1e-6));
      expect(m.perimeter, closeTo(2 * (810 + 2000), 1e-9));
      expect(m.segments.length, 4);
    });

    test('polygon (triangle) area, any winding', () {
      const tri = [Offset(0, 0), Offset(4, 0), Offset(0, 3)];
      final a = MeasureGeometry.measure(MeasureShape.polygon, tri, 1)!;
      final b = MeasureGeometry.measure(
        MeasureShape.polygon,
        tri.reversed.toList(),
        1,
      )!;
      expect(a.area, closeTo(6, 1e-9));
      expect(b.area, closeTo(6, 1e-9));
      expect(a.perimeter, closeTo(12, 1e-9));
    });

    test('circle', () {
      final m = MeasureGeometry.measure(MeasureShape.circle, const [
        Offset(10, 10),
        Offset(10, 55),
      ], 10)!;
      expect(m.radius, closeTo(450, 1e-9));
      expect(m.area, closeTo(math.pi * 450 * 450, 1e-6));
      expect(m.perimeter, closeTo(2 * math.pi * 450, 1e-9));
    });

    test('too few points returns null', () {
      expect(
        MeasureGeometry.measure(MeasureShape.polygon, const [
          Offset(0, 0),
          Offset(1, 1),
        ], 1),
        isNull,
      );
      expect(
        MeasureGeometry.measure(MeasureShape.rectangle, const [
          Offset(0, 0),
          Offset(1, 1),
          Offset(2, 2),
        ], 1),
        isNull,
      );
    });

    test('unit formatting', () {
      expect(MeasureUnits.length(1234, 'cm'), '123.4 cm');
      expect(MeasureUnits.length(1234, 'm'), '1.23 m');
      expect(MeasureUnits.length(254, 'in'), '10.00 in');
      expect(MeasureUnits.area(1e6, 'm'), '1.00 m²');
      expect(MeasureUnits.area(1e4, 'cm'), '100.0 cm²');
    });

    test('registered as a tool', () {
      final t = Tools.all.firstWhere((t) => t.id == 'camera_measure');
      expect(t.route, '/camera-measure');
      expect(t.matches('area'), isTrue);
    });
  });

  group('Camera Measure screen', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    setUpAll(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => '.',
          );
      final storage = await StorageService().init();
      Get.put(storage, permanent: true);
      final settings = Get.put(
        SettingsService(storage).init(),
        permanent: true,
      );
      Get.put(HistoryService(storage).init(), permanent: true);
      Get.put(FeedbackService(settings), permanent: true);
    });

    late CameraMeasureController c;

    Future<void> pump(WidgetTester t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.6;
      c = Get.put(CameraMeasureController(useCamera: false));
      await t.pumpWidget(const GetMaterialApp(home: CameraMeasureView()));
      await t.pumpAndSettle();
    }

    tearDown(() => Get.delete<CameraMeasureController>(force: true));

    Future<void> tapAt(WidgetTester t, Offset local) async {
      final box = t.getRect(find.byKey(const Key('measure-canvas')));
      await t.tapAt(box.topLeft + local);
      await t.pump(const Duration(milliseconds: 400));
    }

    testWidgets('calibrate with a card, then measure a line', (t) async {
      await pump(t);
      expect(find.textContaining('Step 1'), findsOneWidget);
      // Card long side drawn 171.2 px -> 0.5 mm per px.
      await tapAt(t, const Offset(50, 100));
      await tapAt(t, const Offset(221.2, 100));
      expect(c.calibrated, isTrue);
      expect(c.mmPerPx, closeTo(0.5, 1e-6));
      expect(find.textContaining('Step 2'), findsOneWidget);
      // 300 px line -> 150 mm -> 15.00 cm.
      await tapAt(t, const Offset(50, 300));
      await tapAt(t, const Offset(350, 300));
      expect(find.text('L = 15.00 cm'), findsOneWidget);
      await t.ensureVisible(find.text('mm'));
      await t.tap(find.text('mm'));
      await t.pumpAndSettle();
      expect(find.text('L = 150.0 mm'), findsOneWidget);
    });

    testWidgets('rectangle shows area and perimeter, then saves', (t) async {
      await pump(t);
      await tapAt(t, const Offset(50, 100));
      await tapAt(t, const Offset(221.2, 100));
      await t.ensureVisible(find.text('Rectangle'));
      await t.pumpAndSettle();
      await t.tap(find.text('Rectangle'));
      await t.pumpAndSettle();
      // 200 x 100 px -> 100 x 50 mm -> 10 x 5 cm.
      for (final p in const [
        Offset(50, 300),
        Offset(250, 300),
        Offset(250, 400),
        Offset(50, 400),
      ]) {
        await tapAt(t, p);
      }
      expect(find.text('S = 50.00 cm²'), findsOneWidget);
      expect(find.text('P = 30.00 cm'), findsOneWidget);

      final history = Get.find<HistoryService>();
      final before = history.entries.length;
      await t.tap(find.byTooltip('Save to history'));
      await t.pump(const Duration(seconds: 1));
      expect(history.entries.length, before + 1);
      expect(history.entries.first.value, 'S = 50.00 cm²');
      await t.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('undo and clear', (t) async {
      await pump(t);
      await tapAt(t, const Offset(50, 100));
      await tapAt(t, const Offset(221.2, 100));
      await tapAt(t, const Offset(50, 300));
      expect(c.points.length, 1);
      await t.tap(find.byTooltip('Undo'));
      await t.pump(const Duration(milliseconds: 300));
      expect(c.points, isEmpty);
      await t.tap(find.byTooltip('Clear'));
      await t.pump(const Duration(milliseconds: 300));
      expect(c.refPoints, isEmpty);
      expect(c.calibrated, isFalse);
    });

    testWidgets('dragging a point updates the length', (t) async {
      await pump(t);
      await tapAt(t, const Offset(50, 100));
      await tapAt(t, const Offset(221.2, 100));
      await tapAt(t, const Offset(50, 300));
      await tapAt(t, const Offset(250, 300));
      expect(find.text('L = 10.00 cm'), findsOneWidget);
      final box = t.getRect(find.byKey(const Key('measure-canvas')));
      await t.dragFrom(
        box.topLeft + const Offset(250, 300),
        const Offset(100, 0),
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(c.measurement!.total, closeTo(150, 3));
    });
  });
}
