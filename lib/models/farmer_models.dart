// ============================================================
// FARMER MODELS — Farm2Flow
// Single source of truth for all farmer-side data structures
// ============================================================

import '../services/market_data_service.dart';
import 'crop_catalogue.dart';

// ────────────────────────────────────────────────
// HARVEST LOT STATUS (Full 10-Step Order Lifecycle)
// Requested → Confirmed → Pickup Scheduled → Picked Up → At Hub →
// Quality Verified → Dispatched → Delivered → Payment Processing → Settled
// ────────────────────────────────────────────────

enum HarvestStatus {
  requested,
  confirmed,
  pickupScheduled,
  pickedUp,
  atHub,
  qualityVerified,
  dispatched,
  delivered,
  paymentProcessing,
  settled;

  // Backward-compatibility aliases so existing code never breaks
  static const HarvestStatus registered = requested;
  static const HarvestStatus slotConfirmed = confirmed;
  static const HarvestStatus inTransit = pickedUp;
  static const HarvestStatus arrived = atHub;
  static const HarvestStatus procured = paymentProcessing;

  String get label {
    switch (this) {
      case HarvestStatus.requested:
        return 'Requested';
      case HarvestStatus.confirmed:
        return 'Confirmed';
      case HarvestStatus.pickupScheduled:
        return 'Pickup Scheduled';
      case HarvestStatus.pickedUp:
        return 'Picked Up';
      case HarvestStatus.atHub:
        return 'At Hub';
      case HarvestStatus.qualityVerified:
        return 'Quality Verified';
      case HarvestStatus.dispatched:
        return 'Dispatched';
      case HarvestStatus.delivered:
        return 'Delivered';
      case HarvestStatus.paymentProcessing:
        return 'Payment Processing';
      case HarvestStatus.settled:
        return 'Settled';
    }
  }

  String get labelTa {
    switch (this) {
      case HarvestStatus.requested:
        return 'கோரிக்கை வைக்கப்பட்டது';
      case HarvestStatus.confirmed:
        return 'உறுதி செய்யப்பட்டது';
      case HarvestStatus.pickupScheduled:
        return 'வாகனம் திட்டமிடப்பட்டது';
      case HarvestStatus.pickedUp:
        return 'ஏற்றப்பட்டது (போக்குவரத்தில்)';
      case HarvestStatus.atHub:
        return 'மையத்திற்கு வந்துவிட்டது';
      case HarvestStatus.qualityVerified:
        return 'தரம் சரிபார்க்கப்பட்டது';
      case HarvestStatus.dispatched:
        return 'கொள்முதல் அனுப்புதல்';
      case HarvestStatus.delivered:
        return 'டெலிவரி செய்யப்பட்டது';
      case HarvestStatus.paymentProcessing:
        return 'பணம் செயலாக்கத்தில்';
      case HarvestStatus.settled:
        return 'பணம் செலுத்தப்பட்டது';
    }
  }

  int get stepIndex {
    return HarvestStatus.values.indexOf(this);
  }
}

typedef HarvestLotStatus = HarvestStatus;

// ────────────────────────────────────────────────
// HARVEST LOT
// ────────────────────────────────────────────────

class HarvestLot {
  final String lotId;
  final String farmerId;
  final String farmerName;
  final String cropType;
  final String cropVariety;
  final double quantityKg;
  final DateTime harvestDate;
  final String qualityGrade;
  final String location;
  final String storageCondition;
  final HarvestStatus status;
  final String? assignedCentreId;
  final String? assignedCentreName;
  final String? tokenNumber;
  final String? timeSlot;
  final double freshnessIndex; // 0.0 to 100.0
  final DateTime createdAt;

  const HarvestLot({
    required this.lotId,
    required this.farmerId,
    required this.farmerName,
    required this.cropType,
    required this.cropVariety,
    required this.quantityKg,
    required this.harvestDate,
    required this.qualityGrade,
    required this.location,
    required this.storageCondition,
    required this.status,
    this.assignedCentreId,
    this.assignedCentreName,
    this.tokenNumber,
    this.timeSlot,
    required this.freshnessIndex,
    required this.createdAt,
  });

  String get id => lotId;
  String get cropName => cropType;
  String get variety => cropVariety;
  String get grade => qualityGrade;
  double get expectedPricePerKg {
    final entry = MarketDataService.findByName(cropType);
    if (entry != null) return entry.pricePerKg;
    return MasterCropCatalogue.findByName(cropType).basePricePerKg;
  }

  /// Hours since harvest
  int get harvestAgeHours =>
      DateTime.now().difference(harvestDate).inHours.abs();

  /// Freshness status label
  String get freshnessStatus {
    if (freshnessIndex >= 90) return 'Excellent';
    if (freshnessIndex >= 75) return 'Good';
    if (freshnessIndex >= 55) return 'Fair';
    if (freshnessIndex >= 35) return 'Poor';
    return 'Critical';
  }

  /// Risk level
  String get riskLevel {
    if (freshnessIndex >= 90) return 'Low Risk';
    if (freshnessIndex >= 75) return 'Moderate Risk';
    if (freshnessIndex >= 55) return 'Medium Risk';
    return 'High Risk';
  }

  /// Recommended action based on freshness
  String get recommendedAction {
    if (freshnessIndex >= 90) {
      return 'Optimal quality. Proceed to procurement centre today.';
    } else if (freshnessIndex >= 75) {
      return 'Good quality. Book a slot within 24 hours.';
    } else if (freshnessIndex >= 55) {
      return 'Fair quality. Book immediately to prevent further degradation.';
    } else {
      return 'Critical: Seek urgent procurement or alternative storage.';
    }
  }

  HarvestLot copyWith({
    HarvestStatus? status,
    String? assignedCentreId,
    String? assignedCentreName,
    String? tokenNumber,
    String? timeSlot,
    double? freshnessIndex,
  }) {
    return HarvestLot(
      lotId: lotId,
      farmerId: farmerId,
      farmerName: farmerName,
      cropType: cropType,
      cropVariety: cropVariety,
      quantityKg: quantityKg,
      harvestDate: harvestDate,
      qualityGrade: qualityGrade,
      location: location,
      storageCondition: storageCondition,
      status: status ?? this.status,
      assignedCentreId: assignedCentreId ?? this.assignedCentreId,
      assignedCentreName: assignedCentreName ?? this.assignedCentreName,
      tokenNumber: tokenNumber ?? this.tokenNumber,
      timeSlot: timeSlot ?? this.timeSlot,
      freshnessIndex: freshnessIndex ?? this.freshnessIndex,
      createdAt: createdAt,
    );
  }
}

// ────────────────────────────────────────────────
// PAYMENT STATUS
// ────────────────────────────────────────────────

enum PaymentStatus {
  pending,
  processing,
  paid;

  String get label {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.processing:
        return 'Processing';
      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}

// ────────────────────────────────────────────────
// SALE TRANSACTION
// ────────────────────────────────────────────────

class SaleTransaction {
  final String transactionId;
  final String lotId;
  final String farmerId;
  final String cropType;
  final String cropVariety;
  final double quantityKg;
  final double pricePerKg;
  final double totalAmount;
  final String buyerName;
  final String buyerType;
  final String centreName;
  final DateTime transactionDate;
  final PaymentStatus paymentStatus;

  const SaleTransaction({
    required this.transactionId,
    required this.lotId,
    required this.farmerId,
    required this.cropType,
    required this.cropVariety,
    required this.quantityKg,
    required this.pricePerKg,
    required this.totalAmount,
    required this.buyerName,
    required this.buyerType,
    required this.centreName,
    required this.transactionDate,
    required this.paymentStatus,
  });

  String get id => transactionId;
  String get cropName => cropType;
  double get netPayout => totalAmount;
  bool get isSettled => paymentStatus == PaymentStatus.paid;
  String get status => paymentStatus.label;
  DateTime get timestamp => transactionDate;
  double get qualityBonus => 500.0;
  double get buyerPremium => 1000.0;
  double get transportDeduction => 0.0;

  SaleTransaction copyWith({
    PaymentStatus? paymentStatus,
  }) {
    return SaleTransaction(
      transactionId: transactionId,
      lotId: lotId,
      farmerId: farmerId,
      cropType: cropType,
      cropVariety: cropVariety,
      quantityKg: quantityKg,
      pricePerKg: pricePerKg,
      totalAmount: totalAmount,
      buyerName: buyerName,
      buyerType: buyerType,
      centreName: centreName,
      transactionDate: transactionDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }
}

// ────────────────────────────────────────────────
// BUYER FEEDBACK
// ────────────────────────────────────────────────

class BuyerFeedback {
  final String feedbackId;
  final String transactionId;
  final String buyerName;
  final String buyerType; // 'Retailer', 'Wholesaler', 'Processor'
  final double rating; // 1.0 – 5.0
  final String review;
  final String cropPurchased;
  final DateTime date;

  const BuyerFeedback({
    required this.feedbackId,
    required this.transactionId,
    required this.buyerName,
    required this.buyerType,
    required this.rating,
    required this.review,
    required this.cropPurchased,
    required this.date,
  });
}

// ────────────────────────────────────────────────
// NOTIFICATION
// ────────────────────────────────────────────────

enum NotificationType {
  tokenConfirmed,
  upcomingSlot,
  procurementStatus,
  paymentUpdate,
  priceChange,
  highDemand,
  freshnessWarning;
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });
}

// ────────────────────────────────────────────────
// PRICE HISTORY
// ────────────────────────────────────────────────

class PriceDataPoint {
  final DateTime date;
  final double price;

  const PriceDataPoint({required this.date, required this.price});
}

class CropPrice {
  final String cropName;
  final String cropNameTa;
  final double currentPrice;
  final String trend; // 'rising', 'stable', 'falling'
  final String demandLevel; // 'High', 'Moderate', 'Low'
  final String aiInsight;
  final List<PriceDataPoint> history;
  final List<CentrePrice> centrePrices;

  const CropPrice({
    required this.cropName,
    required this.cropNameTa,
    required this.currentPrice,
    required this.trend,
    required this.demandLevel,
    required this.aiInsight,
    required this.history,
    required this.centrePrices,
  });
}

class CentrePrice {
  final String centreName;
  final String location;
  final double price;
  final String demand;

  const CentrePrice({
    required this.centreName,
    required this.location,
    required this.price,
    required this.demand,
  });
}

// ────────────────────────────────────────────────
// TODAY'S SUMMARY
// ────────────────────────────────────────────────

class CropSalesSummary {
  final String cropName;
  final double quantityKg;
  final double amount;
  final double percentage;
  final int colorIndex; // For chart color assignment

  const CropSalesSummary({
    required this.cropName,
    required this.quantityKg,
    required this.amount,
    required this.percentage,
    required this.colorIndex,
  });
}

class DailySummary {
  final double totalQuantityKg;
  final double totalEarnings;
  final int completedTransactions;
  final List<CropSalesSummary> cropSales;

  const DailySummary({
    required this.totalQuantityKg,
    required this.totalEarnings,
    required this.completedTransactions,
    required this.cropSales,
  });

  double get totalRevenue => totalEarnings;
  double get totalQuantitySold => totalQuantityKg;
  double get pendingPayment => 0.0;
  double get averagePricePerKg => totalQuantityKg > 0 ? totalEarnings / totalQuantityKg : 0.0;
  Map<String, double> get cropBreakdown => { for (var s in cropSales) s.cropName: s.quantityKg };
}

typedef FarmerSummary = DailySummary;

// ────────────────────────────────────────────────
// PROCUREMENT CENTRE RECOMMENDATION (enhanced)
// ────────────────────────────────────────────────

class CentreRecommendation {
  final String centreId;
  final String centreName;
  final String location;
  final double distanceKm;
  final int score; // 0-100
  final double pricePerKg;
  final int waitingTimeMinutes;
  final String demandLevel;
  final String availability; // 'High', 'Medium', 'Low'
  final String tag; // 'BEST MATCH', 'BEST VALUE', 'FASTEST'
  final Map<String, int> explainabilityWeights;

  const CentreRecommendation({
    required this.centreId,
    required this.centreName,
    required this.location,
    required this.distanceKm,
    required this.score,
    required this.pricePerKg,
    required this.waitingTimeMinutes,
    required this.demandLevel,
    required this.availability,
    required this.tag,
    this.explainabilityWeights = const {
      'Price Realization': 30,
      'Market Demand': 25,
      'Queue Turnaround': 20,
      'Proximity Distance': 10,
      'Buyer Match Rate': 10,
      'Freshness Retention': 5,
    },
  });
}

// ────────────────────────────────────────────────
// BUYER & BUYER MATCHING
// ────────────────────────────────────────────────

class BuyerMatch {
  final String buyerId;
  final String buyerName;
  final String buyerType; // 'Corporate Retailer', 'Wholesaler', 'Processing Consortium', 'Exporter'
  final String crop;
  final double requiredQuantityKg;
  final double offeredPricePerKg;
  final double distanceKm;
  final double matchPercentage;
  final String location;
  final String timingWindow;

  const BuyerMatch({
    required this.buyerId,
    required this.buyerName,
    required this.buyerType,
    required this.crop,
    required this.requiredQuantityKg,
    required this.offeredPricePerKg,
    required this.distanceKm,
    required this.matchPercentage,
    required this.location,
    required this.timingWindow,
  });
}

// ────────────────────────────────────────────────
// PRODUCE AGGREGATION
// ────────────────────────────────────────────────

class AggregationMember {
  final String farmerName;
  final double quantityKg;
  final String location;
  final bool isCurrentFarmer;

  const AggregationMember({
    required this.farmerName,
    required this.quantityKg,
    required this.location,
    this.isCurrentFarmer = false,
  });
}

class ProduceAggregation {
  final String aggregationId;
  final String buyerName;
  final String crop;
  final double targetQuantityKg;
  final List<AggregationMember> members;
  final String status; // 'MATCHED', 'IN PROGRESS', 'DISPATCHED'

  const ProduceAggregation({
    required this.aggregationId,
    required this.buyerName,
    required this.crop,
    required this.targetQuantityKg,
    required this.members,
    this.status = 'MATCHED',
  });

  double get totalAggregatedKg =>
      members.fold(0.0, (sum, m) => sum + m.quantityKg);

  bool get isFullTargetReached => totalAggregatedKg >= targetQuantityKg;
}

// ────────────────────────────────────────────────
// WEIGHBRIDGE TOKEN
// ────────────────────────────────────────────────

class WeighbridgeToken {
  final String tokenId;
  final String tokenNumber;
  final String lotId;
  final String farmerId;
  final String farmerName;
  final String crop;
  final double quantityKg;
  final String centreName;
  final String centreAddress;
  final String bookingDate;
  final String timeSlot;
  final String status; // 'CONFIRMED', 'CALLED', 'WEIGHED', 'COMPLETED'
  final String qrData;
  final DateTime createdAt;

  const WeighbridgeToken({
    required this.tokenId,
    required this.tokenNumber,
    required this.lotId,
    required this.farmerId,
    required this.farmerName,
    required this.crop,
    required this.quantityKg,
    required this.centreName,
    required this.centreAddress,
    required this.bookingDate,
    required this.timeSlot,
    required this.status,
    required this.qrData,
    required this.createdAt,
  });
}

// ────────────────────────────────────────────────
// LOGISTICS RECOMMENDATION
// ────────────────────────────────────────────────

class LogisticsRecommendation {
  final String vehicleType;
  final double distanceKm;
  final int travelTimeMinutes;
  final double estimatedTransportCost;
  final double estimatedHandlingCost;
  final bool isSharedTransport;
  final int nearbyFarmersSharing;
  final String notes;

  const LogisticsRecommendation({
    required this.vehicleType,
    required this.distanceKm,
    required this.travelTimeMinutes,
    required this.estimatedTransportCost,
    this.estimatedHandlingCost = 100.0,
    this.isSharedTransport = true,
    this.nearbyFarmersSharing = 3,
    this.notes = 'Share with 2 other farmers on Perundurai route to save 40% on fuel.',
  });

  double get totalLogisticsCost => estimatedTransportCost + estimatedHandlingCost;
}
