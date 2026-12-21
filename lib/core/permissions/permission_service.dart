import 'dart:io';

import 'package:geolocator/geolocator.dart' hide PermissionDeniedException;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/app_config.dart';
import '../utils/app_exceptions.dart';

enum PermissionOutcome { granted, denied, permanentlyDenied }

/// Camera permission + system settings shortcuts.
class PermissionService {
  Future<PermissionOutcome> requestCamera() async {
    try {
      final status = await Permission.camera.request();
      if (status.isGranted || status.isLimited) return PermissionOutcome.granted;
      if (status.isPermanentlyDenied) return PermissionOutcome.permanentlyDenied;
      return PermissionOutcome.denied;
    } catch (_) {
      // Plugin unavailable: let the system camera intent decide.
      return PermissionOutcome.granted;
    }
  }

  Future<void> openSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }
}

enum LocationFailure { serviceDisabled, denied, deniedForever, unavailable }

class LocationResult {
  const LocationResult.success(this.latitude, this.longitude) : failure = null;
  const LocationResult.failure(this.failure)
      : latitude = null,
        longitude = null;

  final double? latitude;
  final double? longitude;
  final LocationFailure? failure;

  bool get isSuccess => failure == null;

  String get message {
    switch (failure) {
      case LocationFailure.serviceDisabled:
        return 'Location services are turned off. Turn on GPS to see centres near you.';
      case LocationFailure.denied:
        return 'Location permission was denied. You can still search centres manually.';
      case LocationFailure.deniedForever:
        return 'Location permission is blocked. Enable it in Settings to find centres near you.';
      case LocationFailure.unavailable:
        return 'We could not get your location. Please try again outdoors or search manually.';
      case null:
        return '';
    }
  }
}

/// GPS access with graceful failure reasons.
class LocationService {
  Future<LocationResult> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failure(LocationFailure.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult.failure(LocationFailure.denied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.failure(LocationFailure.deniedForever);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LocationResult.success(pos.latitude, pos.longitude);
    } catch (_) {
      return const LocationResult.failure(LocationFailure.unavailable);
    }
  }

  Future<void> openSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {}
  }

  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }
}

/// Camera + gallery with permission handling and validation.
class ImageService {
  ImageService(this._permissions, [ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final PermissionService _permissions;
  final ImagePicker _picker;

  /// Returns the captured file path, or null if the user cancelled.
  Future<String?> capture() async {
    final outcome = await _permissions.requestCamera();
    if (outcome != PermissionOutcome.granted) {
      throw PermissionDeniedException(
        outcome == PermissionOutcome.permanentlyDenied
            ? 'Camera access is blocked. Enable it in Settings, or choose a photo from your gallery.'
            : 'EcoGuide needs camera access to take a photo. You can also choose one from your gallery.',
        permanent: outcome == PermissionOutcome.permanentlyDenied,
      );
    }
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      return file?.path;
    } catch (_) {
      throw const UploadException('The camera could not be opened. Try choosing from your gallery.');
    }
  }

  Future<String?> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      return file?.path;
    } catch (_) {
      throw const UploadException('Your gallery could not be opened. Please check app permissions.');
    }
  }

  /// Returns an error message, or null when the image is acceptable.
  static String? validate(String path) {
    final file = File(path);
    if (!file.existsSync()) return 'We cannot find this image any more. Please pick another one.';
    final ext = path.split('.').last.toLowerCase();
    if (!AppConfig.allowedImageExtensions.contains(ext)) {
      return 'Unsupported image type. Please use a JPG, PNG or WebP photo.';
    }
    if (file.lengthSync() > AppConfig.maxImageBytes) {
      return 'This image is larger than 10 MB. Please choose a smaller photo.';
    }
    return null;
  }
}
