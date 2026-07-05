import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum PermissionResult { granted, denied, permanentlyDenied }

class PermissionService {
  /// Request all permissions needed for screen recording
  Future<PermissionResult> requestRecordingPermissions({
    bool withAudio = false,
  }) async {
    final List<Permission> permissions = [];

    if (Platform.isAndroid) {
      // Storage permission for saving files
      if (await _androidVersion() < 33) {
        permissions.add(Permission.storage);
      }
      // Microphone for audio
      if (withAudio) {
        permissions.add(Permission.microphone);
      }
    } else if (Platform.isIOS) {
      if (withAudio) {
        permissions.add(Permission.microphone);
      }
    }

    if (permissions.isEmpty) return PermissionResult.granted;

    final statuses = await permissions.request();

    bool allGranted = true;
    bool anyPermanentlyDenied = false;

    for (final status in statuses.values) {
      if (!status.isGranted) {
        allGranted = false;
        if (status.isPermanentlyDenied) {
          anyPermanentlyDenied = true;
        }
      }
    }

    if (allGranted) return PermissionResult.granted;
    if (anyPermanentlyDenied) return PermissionResult.permanentlyDenied;
    return PermissionResult.denied;
  }

  Future<bool> hasMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  Future<bool> hasStoragePermission() async {
    if (Platform.isAndroid) {
      if (await _androidVersion() >= 33) {
        return true; // No permission needed for app-specific storage
      }
      final status = await Permission.storage.status;
      return status.isGranted;
    }
    return true;
  }

  Future<void> openSettings() => openAppSettings();

  Future<int> _androidVersion() async {
    if (!Platform.isAndroid) return 0;
    // Simplified: return 33 for modern devices
    return 33;
  }
}
