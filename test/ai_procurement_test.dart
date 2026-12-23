import 'package:flutter_test/flutter_test.dart';
import 'package:farmflow/models/crop_catalogue.dart';
import 'package:farmflow/models/produce_model.dart';
import 'package:farmflow/services/ai_procurement_service.dart';

void main() {
  group('AI Procurement Service & Model Integrity', () {
    test('DetailedAiRecommendation getters and payout calculation', () async {
      final tomatoCrop = MasterCropCatalogue.findByName('Tomato');
      final registration = ProduceRegistration(
        crop: 'Tomato',
        quantityKg: 850,
        location: 'Erode',
        farmerName: 'Demo Farmer',
        readyStatus: 'Harvested',
      );

      final recommendation = await AiProcurementService.computeRecommendation(registration);

      // Verify that payout aliases match exactly
      expect(recommendation.estimatedNetRealization, greaterThan(0));
      expect(recommendation.receivedTotalPayout, equals(recommendation.estimatedNetRealization));
      expect(recommendation.estimatedTotalPayout, equals(recommendation.estimatedNetRealization));

      // Verify time and rationale getters
      expect(recommendation.expectedWaitingTimeMinutes, equals(recommendation.expectedWaitMinutes));
      expect(recommendation.rationale, equals(recommendation.rationaleEn));
      expect(recommendation.alternativeCentres.length, equals(3));
      expect(recommendation.demandLevel, equals(tomatoCrop.demandLevel));
    });

    test('SIH Demo Scenario generates valid recommendation', () async {
      final sihReg = AiProcurementService.getDemoScenarioRegistration();
      final sihRec = await AiProcurementService.computeRecommendation(sihReg);

      expect(sihRec.cropItem.nameEn, equals('Tomato'));
      expect(sihRec.registration.quantityKg, equals(850));
      expect(sihRec.registration.location, equals('Erode'));
      expect(sihRec.receivedTotalPayout, equals(sihRec.estimatedNetRealization));
      expect(sihRec.bestValueAlternative.centreName, isNotEmpty);
      expect(sihRec.fastestAlternative.centreName, isNotEmpty);
      expect(sihRec.safestAlternative.centreName, isNotEmpty);
    });

    test('Master crop catalogue contains 85+ crops with Tamil translations', () {
      final crops = MasterCropCatalogue.allCrops;
      expect(crops.length, greaterThanOrEqualTo(85));
      for (final crop in crops) {
        expect(crop.nameEn, isNotEmpty);
        expect(crop.nameTa, isNotEmpty);
        expect(crop.basePricePerKg, greaterThan(0));
        expect(crop.rating, inInclusiveRange(1.0, 5.0));
      }
    });
  });
}
