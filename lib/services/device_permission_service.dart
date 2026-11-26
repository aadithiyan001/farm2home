import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================
// DEVICE PERMISSION SERVICE — Farm2Home
// Safe, crash-free contextual permission management.
// Requests permissions only when a feature is used.
// Handles real GPS coordinates and real camera/gallery media.
// ============================================================

enum PermissionType {
  camera,
  location,
  photos,
}

enum PermissionStatusState {
  granted,
  denied,
  permanentlyDenied,
}

class DevicePermissionService {
  DevicePermissionService._();

  static final ImagePicker _picker = ImagePicker();

  /// Check if location services (GPS) are enabled on the device.
  static Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return false;
    }
  }

  /// Request Location Permission contextually.
  /// Handles disabled location service, denied, and permanently denied states safely.
  static Future<bool> requestLocationPermission(BuildContext context) async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          final shouldOpenSettings = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: const [
                  Icon(Icons.location_off, color: Color(0xFF1B4D2E)),
                  SizedBox(width: 8),
                  Text('Location Services Disabled', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: const Text(
                'Please turn on your device GPS location services so Farm2Home can show your exact position on the India map and calculate real travel distances.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Open Location Settings'),
                ),
              ],
            ),
          );
          if (shouldOpenSettings == true) {
            await Geolocator.openLocationSettings();
          }
        }
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location permission denied. Real distances cannot be calculated without GPS.'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          final shouldOpenSettings = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: const [
                  Icon(Icons.settings, color: Color(0xFF1B4D2E)),
                  SizedBox(width: 8),
                  Text('Location Permission Required', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: const Text(
                'Location permission is permanently denied. To view your real location on the India map, please enable location permission in app settings.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Open App Settings'),
                ),
              ],
            ),
          );
          if (shouldOpenSettings == true) {
            await Geolocator.openAppSettings();
          }
        }
        return false;
      }

      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      debugPrint('Location permission error: $e');
      return false;
    }
  }

  /// Get current real device position.
  /// Returns null if permission is denied, GPS is disabled, or location times out.
  static Future<Position?> getCurrentPosition(BuildContext context) async {
    try {
      final hasPermission = await requestLocationPermission(context);
      if (!hasPermission) return null;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return position;
    } catch (e) {
      debugPrint('Error getting current GPS position: $e');
      try {
        // Fallback to last known position
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  /// Calculate distance in kilometers between two GPS coordinates using Geolocator.
  /// Returns null if user position is not available.
  static double? calculateDistanceKm({
    required double? userLat,
    required double? userLon,
    required double targetLat,
    required double targetLon,
  }) {
    if (userLat == null || userLon == null) return null;
    try {
      final meters = Geolocator.distanceBetween(userLat, userLon, targetLat, targetLon);
      return meters / 1000.0;
    } catch (_) {
      return null;
    }
  }

  /// Format distance string (e.g. "4.2 km away") or "Location unavailable".
  static String formatDistance(double? distanceKm) {
    if (distanceKm == null) return 'Location unavailable';
    return '${distanceKm.toStringAsFixed(1)} km away';
  }

  /// Open external map / navigation app with GPS coordinates for turn-by-turn navigation.
  static Future<bool> openMapsNavigation(double lat, double lon, String label) async {
    final googleNavUri = Uri.parse('google.navigation:q=$lat,$lon&mode=d');
    final geoUri = Uri.parse('geo:$lat,$lon?q=$lat,$lon($label)');
    final webUri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lon');

    try {
      if (await canLaunchUrl(googleNavUri)) {
        return await launchUrl(googleNavUri);
      } else if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri);
      } else if (await canLaunchUrl(webUri)) {
        return await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Navigation launch error: $e');
    }
    return false;
  }

  /// Capture Photo using the real device camera.
  /// Handles denial, cancellation, and invalid images safely.
  static Future<XFile?> capturePhoto(BuildContext context) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      return photo;
    } catch (e) {
      debugPrint('Camera capture error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera error or permission denied: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return null;
    }
  }

  /// Pick Photo from device Gallery / Photos using modern picker.
  /// Handles denial, cancellation, and invalid images safely.
  static Future<XFile?> pickImageFromGallery(BuildContext context) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      debugPrint('Gallery picker error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gallery access error: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return null;
    }
  }

  /// Legacy helper for backwards compatibility
  static Future<bool> requestCameraPermission(BuildContext context) async {
    return true;
  }

  /// Legacy helper for backwards compatibility
  static Future<bool> requestPhotosPermission(BuildContext context) async {
    return true;
  }
}
