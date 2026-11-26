import '../models/produce_model.dart';
import '../models/recommendation_model.dart';
import '../models/booking_model.dart';
import 'ai_procurement_service.dart';
import 'market_data_service.dart';

class MarketCropRate {
  final String cropName;
  final String cropNameTa;
  final double pricePerKg;
  final String trend; // 'up', 'stable', 'down'
  final String demandLevel;

  const MarketCropRate({
    required this.cropName,
    required this.cropNameTa,
    required this.pricePerKg,
    required this.trend,
    required this.demandLevel,
  });
}

class MockProcurementService {
  /// Bridged dynamically to MarketDataService (the single source of truth)
  /// Guarantees that crop prices are 100% consistent across all screens.
  static List<MarketCropRate> get districtMarketRates {
    return MarketDataService.featuredEntries.map((e) {
      return MarketCropRate(
        cropName: e.nameEn,
        cropNameTa: e.nameTa,
        pricePerKg: e.pricePerKg,
        trend: e.trend,
        demandLevel: e.demandLevel,
      );
    }).toList();
  }

  static Future<ProcurementRecommendation> getRecommendation(
    ProduceRegistration registration,
  ) async {
    final detailed = await AiProcurementService.computeRecommendation(registration);

    return ProcurementRecommendation(
      recommendedCentre: detailed.recommendedCentre,
      recommendedSlot: detailed.recommendedSlot,
      expectedWaitingTimeMinutes: detailed.expectedWaitMinutes,
      demandLevel: detailed.cropItem.demandLevel,
      predictedPricePerKg: detailed.predictedPricePerKg,
      estimatedTotalPayout: detailed.estimatedNetRealization,
      rationale: detailed.rationaleEn,
      availableSlots: detailed.availableSlots,
      alternativeCentres: [
        detailed.bestValueAlternative,
        detailed.fastestAlternative,
        detailed.safestAlternative,
      ],
    );
  }

  static Future<SlotBooking> confirmBooking({
    required ProduceRegistration registration,
    required String centreName,
    required String centreAddress,
    required String timeSlot,
    required String vehicleType,
    String? vehicleNumber,
    required double predictedPricePerKg,
  }) async {
    return AiProcurementService.confirmBooking(
      registration: registration,
      centreName: centreName,
      centreAddress: centreAddress,
      timeSlot: timeSlot,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber,
      predictedPricePerKg: predictedPricePerKg,
    );
  }

  static SlotBooking getInitialSampleBooking() {
    return AiProcurementService.getInitialSampleBooking();
  }
}
