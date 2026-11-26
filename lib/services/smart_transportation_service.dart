// ============================================================
// SMART TRANSPORTATION SERVICE — Farm2Home
// Intelligent logistics & vehicle recommendation engine for Tamil Nadu farmers.
// Real photographs, capacity matching, dynamic pricing, and route estimation.
// ============================================================

import '../models/real_crop_repository.dart';

class TransportVehicle {
  final String id;
  final String name;
  final String nameTa;
  final String category; // 'Small', 'Medium', 'Large'
  final double maxCapacityKg;
  final double baseCost;
  final double perKmRate;
  final String photoUrl;
  final String assetPath;
  final String estimatedArrivalMins;
  final bool isRecommended;
  final String driverName;
  final String driverPhone;
  final double driverRating;
  final int driverTrips;
  final String vehicleNumber;
  final String suitsDescription;

  const TransportVehicle({
    required this.id,
    required this.name,
    required this.nameTa,
    required this.category,
    required this.maxCapacityKg,
    required this.baseCost,
    required this.perKmRate,
    required this.photoUrl,
    required this.assetPath,
    required this.estimatedArrivalMins,
    this.isRecommended = false,
    this.driverName = 'Karthik',
    this.driverPhone = '+91 94438 12903',
    this.driverRating = 4.8,
    this.driverTrips = 126,
    this.vehicleNumber = 'TN 38 AB 7421',
    this.suitsDescription = 'Ideal for mid-sized harvest batches',
  });
}

class TransportBookingOrder {
  final String bookingId;
  final String cropName;
  final double quantityKg;
  final String pickupLocation;
  final String dropLocation;
  final double distanceKm;
  final double totalCost;
  final String estTimeMins;
  final TransportVehicle vehicle;
  final DateTime bookingDate;
  final String status; // Searching, Assigned, EnRoute, Arrived, Loaded, OnTheWay, Delivered

  const TransportBookingOrder({
    required this.bookingId,
    required this.cropName,
    required this.quantityKg,
    required this.pickupLocation,
    required this.dropLocation,
    required this.distanceKm,
    required this.totalCost,
    required this.estTimeMins,
    required this.vehicle,
    required this.bookingDate,
    this.status = 'EnRoute',
  });
}

class SmartTransportationService {
  SmartTransportationService._();

  static final List<TransportVehicle> fleet = [
    // ──────────────────────────────────────────────────────
    // 1. Bullock Cart — Traditional Tamil Nadu Farm Transport
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'bullock_cart',
      name: 'Bullock Cart (புல்லோக் கார்ட்)',
      nameTa: 'மாட்டு வண்டி (பாரம்பரியம்)',
      category: 'Traditional',
      maxCapacityKg: 500,
      baseCost: 150,
      perKmRate: 8,
      photoUrl: RealCropRepository.getVehicleEntry('bullock_cart').remoteUrl,
      assetPath: RealCropRepository.getVehicleEntry('bullock_cart').assetPath,
      estimatedArrivalMins: 'Village transport',
      isRecommended: false,
      driverName: 'Mariappan',
      driverPhone: '+91 94433 71209',
      driverRating: 4.6,
      driverTrips: 340,
      vehicleNumber: 'Traditional',
      suitsDescription: 'Field-to-road, < 500 kg, short distance',
    ),
    // ──────────────────────────────────────────────────────
    // 2. Mini Truck — Tata Ace
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'mini_truck_1t',
      name: 'Mini Truck (Tata Ace)',
      nameTa: 'மினி டிரக் (1 டன்)',
      category: 'Small',
      maxCapacityKg: 1000,
      baseCost: 600,
      perKmRate: 48,
      photoUrl: RealCropRepository.vehicles[0].remoteUrl,
      assetPath: RealCropRepository.vehicles[0].assetPath,
      estimatedArrivalMins: '15 mins',
      isRecommended: true,
      driverName: 'Karthik',
      driverPhone: '+91 94438 12903',
      driverRating: 4.8,
      driverTrips: 126,
      vehicleNumber: 'TN 38 AB 7421',
      suitsDescription: 'Ideal for your 500 kg of produce',
    ),
    // ──────────────────────────────────────────────────────
    // 3. Pickup Truck — Bolero Maxi
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'pickup_van_750',
      name: 'Pickup Truck (Bolero Maxi)',
      nameTa: 'பிக்கப் டிரக் (750 கிலோ)',
      category: 'Small',
      maxCapacityKg: 750,
      baseCost: 500,
      perKmRate: 36,
      photoUrl: RealCropRepository.vehicles[1].remoteUrl,
      assetPath: RealCropRepository.vehicles[1].assetPath,
      estimatedArrivalMins: '25 mins',
      isRecommended: false,
      driverName: 'Murugesan P',
      driverPhone: '+91 98421 56341',
      driverRating: 4.7,
      driverTrips: 94,
      vehicleNumber: 'TN 33 BE 5104',
      suitsDescription: 'Suits small quantities & quick transit',
    ),
    // ──────────────────────────────────────────────────────
    // 4. Tractor + Trailer
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'tractor_trailer',
      name: 'Tractor + Trailer',
      nameTa: 'டிராக்டர் + டிரெய்லர்',
      category: 'Medium',
      maxCapacityKg: 5000,
      baseCost: 700,
      perKmRate: 32,
      photoUrl: RealCropRepository.vehicles[2].remoteUrl,
      assetPath: RealCropRepository.vehicles[2].assetPath,
      estimatedArrivalMins: '20 mins',
      isRecommended: false,
      driverName: 'Palani R',
      driverPhone: '+91 94435 71820',
      driverRating: 4.9,
      driverTrips: 287,
      vehicleNumber: 'TN 38 T 4102',
      suitsDescription: 'Direct farm gate haulage up to 5 tons',
    ),
    // ──────────────────────────────────────────────────────
    // 5. Small Goods Vehicle (Tata 407)
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'truck_2t',
      name: 'Small Goods Vehicle (Tata 407)',
      nameTa: 'சிறிய சரக்கு வாகனம் (2 டன்)',
      category: 'Medium',
      maxCapacityKg: 2000,
      baseCost: 900,
      perKmRate: 72,
      photoUrl: RealCropRepository.vehicles[0].remoteUrl,
      assetPath: RealCropRepository.vehicles[0].assetPath,
      estimatedArrivalMins: '30 mins',
      isRecommended: false,
      driverName: 'Selvakumar R',
      driverPhone: '+91 94432 99014',
      driverRating: 4.9,
      driverTrips: 210,
      vehicleNumber: 'TN 33 CK 8820',
      suitsDescription: 'For large loads & multi-farmer sharing',
    ),
    // ──────────────────────────────────────────────────────
    // 6. Lorry / Truck (Eicher 3T)
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'lorry_3t',
      name: 'Lorry / Truck (Eicher 3T)',
      nameTa: 'சரக்கு லாரி (3 டன்)',
      category: 'Large',
      maxCapacityKg: 3500,
      baseCost: 1100,
      perKmRate: 80,
      photoUrl: RealCropRepository.vehicles[3].remoteUrl,
      assetPath: RealCropRepository.vehicles[3].assetPath,
      estimatedArrivalMins: '35 mins',
      isRecommended: false,
      driverName: 'Dhanapal K',
      driverPhone: '+91 97871 44329',
      driverRating: 4.8,
      driverTrips: 185,
      vehicleNumber: 'TN 38 Q 3341',
      suitsDescription: 'Bulk Mandi dispatches & grain bags',
    ),
    // ──────────────────────────────────────────────────────
    // 7. Heavy Truck / Lorry (10-Wheeler)
    // ──────────────────────────────────────────────────────
    TransportVehicle(
      id: 'truck_10w',
      name: 'Heavy Lorry (10-Wheeler)',
      nameTa: 'கனரக லாரி (10 சக்கரம்)',
      category: 'Large',
      maxCapacityKg: 10000,
      baseCost: 2200,
      perKmRate: 110,
      photoUrl: RealCropRepository.vehicles[3].remoteUrl,
      assetPath: RealCropRepository.vehicles[3].assetPath,
      estimatedArrivalMins: '45 mins',
      isRecommended: false,
      driverName: 'Periasamy A',
      driverPhone: '+91 94436 82210',
      driverRating: 4.7,
      driverTrips: 430,
      vehicleNumber: 'TN 09 S 7720',
      suitsDescription: 'Inter-district bulk mandi transit',
    ),
  ];

  /// Recommend the most cost-effective & capacity-suited vehicle for a given weight
  static TransportVehicle recommendVehicle(double weightKg) {
    if (weightKg <= 200) {
      return fleet.firstWhere((v) => v.id == 'bullock_cart', orElse: () => fleet[0]);
    } else if (weightKg <= 750) {
      return fleet.firstWhere((v) => v.id == 'pickup_van_750', orElse: () => fleet[1]);
    } else if (weightKg <= 1000) {
      return fleet.firstWhere((v) => v.id == 'mini_truck_1t', orElse: () => fleet[1]);
    } else if (weightKg <= 2000) {
      return fleet.firstWhere((v) => v.id == 'truck_2t', orElse: () => fleet[4]);
    } else if (weightKg <= 5000) {
      return fleet.firstWhere((v) => v.id == 'tractor_trailer', orElse: () => fleet[3]);
    } else {
      return fleet.firstWhere((v) => v.id == 'truck_10w', orElse: () => fleet[6]);
    }
  }

  /// Calculate realistic transport cost based on distance and vehicle base rate
  static double calculateCost(TransportVehicle vehicle, double distanceKm) {
    return vehicle.baseCost + (distanceKm * vehicle.perKmRate);
  }
}
