import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Fills its parent with a camera preview, cropping (cover) instead of
/// letter-boxing, in portrait orientation.
class CoverCameraPreview extends StatelessWidget {
  const CoverCameraPreview({super.key, required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }
    final ratio = controller.value.aspectRatio; // landscape ratio (w/h)
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: 1000,
            height: 1000 * ratio,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }
}
