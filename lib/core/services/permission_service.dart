import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermState { checking, granted, denied, permanentlyDenied, restricted }

/// Centralised runtime-permission handling with graceful denial states.
class PermissionService extends GetxService {
  Future<PermState> status(Permission p) async => _map(await p.status);

  Future<PermState> request(Permission p) async {
    final current = await p.status;
    if (current.isGranted || current.isLimited) return PermState.granted;
    return _map(await p.request());
  }

  Future<bool> openSettings() => openAppSettings();

  PermState _map(PermissionStatus s) {
    if (s.isGranted || s.isLimited || s.isProvisional) return PermState.granted;
    if (s.isPermanentlyDenied) return PermState.permanentlyDenied;
    if (s.isRestricted) return PermState.restricted;
    return PermState.denied;
  }
}
