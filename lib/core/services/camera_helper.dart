import 'package:camera/camera.dart';

/// Small helper that opens the first back-facing camera.
class CameraHelper {
  CameraHelper._();

  static Future<CameraController?> openBack({
    ResolutionPreset preset = ResolutionPreset.high,
    ImageFormatGroup? format,
  }) async {
    final cams = await availableCameras();
    if (cams.isEmpty) return null;
    final back = cams.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cams.first,
    );
    final controller = CameraController(
      back,
      preset,
      enableAudio: false,
      imageFormatGroup: format,
    );
    await controller.initialize();
    return controller;
  }
}
