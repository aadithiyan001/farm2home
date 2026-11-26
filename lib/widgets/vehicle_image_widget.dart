import 'package:flutter/material.dart';
import '../models/real_crop_repository.dart';

/// Authentic Real Vehicle Photograph Widget.
/// Strictly enforces:
/// - Real commercial transport photography only
/// - Proper aspect ratio and border radius
/// - Smooth loading skeleton
/// - Instant offline asset fallback
class VehicleImageWidget extends StatelessWidget {
  final String? vehicleType;
  final String? vehicleId;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  const VehicleImageWidget({
    super.key,
    this.vehicleType,
    this.vehicleId,
    this.width,
    this.height = 120.0,
    this.borderRadius = 12.0,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final entry = RealCropRepository.getVehicleEntry(vehicleType ?? vehicleId ?? 'mini_truck');

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFE8ECE8),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Image.asset(
          entry.assetPath,
          width: width,
          height: height,
          fit: fit,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return child;
            }
            return Container(
              width: width,
              height: height,
              color: const Color(0xFFE0E6E0),
              child: const Center(
                child: Icon(Icons.local_shipping_outlined, color: Color(0xFF81C784), size: 24),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Image.network(
              entry.remoteUrl,
              width: width,
              height: height,
              fit: fit,
            );
          },
        ),
      ),
    );
  }
}
