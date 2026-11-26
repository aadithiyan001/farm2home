import 'dart:math';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../models/recommendation_model.dart';
import '../models/booking_model.dart';
import '../models/tamil_nadu_districts.dart';

class RegionalCropOpportunity {
  final CropItem crop;
  final double score;
  final String demandLevel;
  final String availability;
  final String season;
  final String suggestedCentre;
  final String buyerName;
  final double expectedPrice;
  final String reasonEn;
  final String reasonTa;

  const RegionalCropOpportunity({
    required this.crop,
    required this.score,
    required this.demandLevel,
    required this.availability,
    required this.season,
    required this.suggestedCentre,
    required this.buyerName,
    required this.expectedPrice,
    required this.reasonEn,
    required this.reasonTa,
  });
}

class DetailedAiRecommendation {
  final ProduceRegistration registration;
  final CropItem cropItem;
  final CentreInfo recommendedCentre;
  final String recommendedSlot;
  final int expectedWaitMinutes;
  final double predictedPricePerKg;
  final double estimatedNetRealization;
  final String freshnessRisk;
  final String transportCostEstimate;
  final String rationaleEn;
  final String rationaleTa;
  final double overallScore;
  final List<String> availableSlots;
  final AlternativeCentre bestValueAlternative;
  final AlternativeCentre fastestAlternative;
  final AlternativeCentre safestAlternative;

  const DetailedAiRecommendation({
    required this.registration,
    required this.cropItem,
    required this.recommendedCentre,
    required this.recommendedSlot,
    required this.expectedWaitMinutes,
    required this.predictedPricePerKg,
    required this.estimatedNetRealization,
    required this.freshnessRisk,
    required this.transportCostEstimate,
    required this.rationaleEn,
    required this.rationaleTa,
    this.overallScore = 98.4,
    required this.availableSlots,
    required this.bestValueAlternative,
    required this.fastestAlternative,
    required this.safestAlternative,
  });

  // Canonical getters ensuring 100% compatibility across all widgets & legacy models
  double get receivedTotalPayout => estimatedNetRealization;
  double get estimatedTotalPayout => estimatedNetRealization;
  int get expectedWaitingTimeMinutes => expectedWaitMinutes;
  String get demandLevel => cropItem.demandLevel;
  String get rationale => rationaleEn;
  double get matchScore => overallScore;
  double get score => overallScore;
  List<AlternativeCentre> get alternativeCentres => [
        bestValueAlternative,
        fastestAlternative,
        safestAlternative,
      ];

  Map<String, dynamic> toJson() => {
        'registration': registration.toJson(),
        'crop_id': cropItem.id,
        'recommended_centre': recommendedCentre.toJson(),
        'recommended_slot': recommendedSlot,
        'expected_wait_minutes': expectedWaitMinutes,
        'predicted_price_per_kg': predictedPricePerKg,
        'estimated_net_realization': estimatedNetRealization,
        'received_total_payout': receivedTotalPayout,
        'freshness_risk': freshnessRisk,
        'transport_cost_estimate': transportCostEstimate,
        'rationale_en': rationaleEn,
        'rationale_ta': rationaleTa,
        'overall_score': overallScore,
        'available_slots': availableSlots,
        'best_value_alternative': bestValueAlternative.toJson(),
        'fastest_alternative': fastestAlternative.toJson(),
        'safest_alternative': safestAlternative.toJson(),
      };

  factory DetailedAiRecommendation.fromJson(Map<String, dynamic> json) {
    final registration = ProduceRegistration.fromJson(
      json['registration'] as Map<String, dynamic>,
    );
    final cropItem = MasterCropCatalogue.findById(json['crop_id'] as String? ?? 'veg-01') ??
        MasterCropCatalogue.findByName(registration.crop);
    final price = (json['predicted_price_per_kg'] as num?)?.toDouble() ?? cropItem.basePricePerKg;
    final realization = (json['estimated_net_realization'] as num?)?.toDouble() ??
        (json['received_total_payout'] as num?)?.toDouble() ??
        (json['estimated_total_payout'] as num?)?.toDouble() ??
        (price * registration.quantityKg);

    return DetailedAiRecommendation(
      registration: registration,
      cropItem: cropItem,
      recommendedCentre: CentreInfo.fromJson(
        json['recommended_centre'] as Map<String, dynamic>,
      ),
      recommendedSlot: json['recommended_slot'] as String? ?? '2:00 PM - 3:00 PM',
      expectedWaitMinutes: (json['expected_wait_minutes'] as num?)?.toInt() ??
          (json['expected_waiting_time_minutes'] as num?)?.toInt() ??
          20,
      predictedPricePerKg: price,
      estimatedNetRealization: realization,
      freshnessRisk: json['freshness_risk'] as String? ?? 'Low Risk',
      transportCostEstimate: json['transport_cost_estimate'] as String? ?? '₹380',
      rationaleEn: json['rationale_en'] as String? ?? json['rationale'] as String? ?? '',
      rationaleTa: json['rationale_ta'] as String? ?? '',
      overallScore: (json['overall_score'] as num?)?.toDouble() ?? 98.4,
      availableSlots: (json['available_slots'] as List?)?.map((e) => e.toString()).toList() ??
          const ['10:00 AM - 11:00 AM', '12:00 PM - 1:00 PM', '2:00 PM - 3:00 PM', '4:00 PM - 5:00 PM'],
      bestValueAlternative: AlternativeCentre.fromJson(
        json['best_value_alternative'] as Map<String, dynamic>? ??
            {
              'name': 'Perundurai Regulated Agro Market',
              'distance_km': 8.4,
              'waiting_time_minutes': 35,
              'predicted_price': price + 1.5,
              'demand': 'VERY HIGH',
              'tradeoff_tag': 'BEST VALUE',
              'score': 92.0,
              'reason_en': 'Higher price realization (+₹1.50/kg) with moderate queue.',
              'reason_ta': 'கூடுதல் லாப விலை (+₹1.50/கிலோ), மிதமான காத்திருப்பு நேரம்.',
            },
      ),
      fastestAlternative: AlternativeCentre.fromJson(
        json['fastest_alternative'] as Map<String, dynamic>? ??
            {
              'name': 'Bhavani Sub-Centre Express Gate',
              'distance_km': 12.1,
              'waiting_time_minutes': 12,
              'predicted_price': price - 1.0,
              'demand': 'HIGH',
              'tradeoff_tag': 'FASTEST INTAKE',
              'score': 88.5,
              'reason_en': 'Quickest turnaround (12 mins wait) for immediate dispatch.',
              'reason_ta': 'மிக விரைவான இறக்குமதி (12 நிமிடம் மட்டும்), உடனடி விற்பனை.',
            },
      ),
      safestAlternative: AlternativeCentre.fromJson(
        json['safest_alternative'] as Map<String, dynamic>? ??
            {
              'name': 'Modakkurichi Local Intake Point',
              'distance_km': 3.8,
              'waiting_time_minutes': 25,
              'predicted_price': price,
              'demand': 'MODERATE',
              'tradeoff_tag': 'SAFEST / LOW RISK',
              'score': 86.0,
              'reason_en': 'Nearest distance (3.8 km) with minimal spoilage and transport cost.',
              'reason_ta': 'மிக அருகிலுள்ள மையம் (3.8 கி.மீ), குறைவான போக்குவரத்து செலவு.',
            },
      ),
    );
  }
}

class AiProcurementService {
  static List<String> get supportedDistricts => TamilNaduDistricts.districtNamesEn;

  // AI Regional Recommendations Engine
  static List<RegionalCropOpportunity> getRegionalOpportunities({
    String district = 'Erode',
    String? categoryFilter,
  }) {
    final crops = MasterCropCatalogue.allCrops;
    final List<RegionalCropOpportunity> results = [];

    for (final crop in crops) {
      final bool isLocal = crop.preferredRegion.toLowerCase() == district.toLowerCase();
      final double baseScore = isLocal ? 94.0 : 82.0;
      final double score = min(99.0, baseScore + (crop.rating * 1.5) - (crop.perishability == 'High' && !isLocal ? 10 : 0));

      final reasonEn = isLocal
          ? 'Peak local demand in $district cluster with direct APMC procurement.'
          : 'High cross-mandi buyer intake with premium realization for quality produce.';

      final reasonTa = isLocal
          ? '$district மண்டலத்தில் நேரடி ஒழுங்குமுறை விற்பனைக்கூட தேவை உச்சத்தில் உள்ளது.'
          : 'அண்டை சந்தைகளில் அதிக தேவை மற்றும் கூடுதல் லாப விலை வாய்ப்பு உள்ளது.';

      results.add(
        RegionalCropOpportunity(
          crop: crop,
          score: score,
          demandLevel: crop.demandLevel,
          availability: crop.availability,
          season: crop.season,
          suggestedCentre: isLocal ? '$district Main Regulated Hub' : 'Perundurai Agro Complex',
          buyerName: '${crop.nameEn} Processing Consortium TN',
          expectedPrice: crop.basePricePerKg,
          reasonEn: reasonEn,
          reasonTa: reasonTa,
        ),
      );
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  // Multi-factor AI Optimization Engine (Price + Demand - WaitTime - Distance - Spoilage)
  static Future<DetailedAiRecommendation> computeRecommendation(
    ProduceRegistration registration,
  ) async {
    // Artificial calculation delay simulating live queue & price forecasting
    await Future.delayed(const Duration(milliseconds: 300));

    final cropItem = MasterCropCatalogue.findByName(registration.crop);
    final qty = registration.quantityKg > 0 ? registration.quantityKg : 500.0;
    final double price = cropItem.basePricePerKg;
    final double netRealization = price * qty;

    final isErode = registration.location.toLowerCase().contains('erode');

    // Rule-based multi-factor score calculation
    // OVERALL SCORE = priceFactor (40) + demandFactor (30) - waitPenalty (10) - distPenalty (10) - riskPenalty (10)
    final double priceFactor = 38.0;
    final double demandFactor = cropItem.demandLevel == 'VERY HIGH' ? 30.0 : 25.0;
    final double waitPenalty = 4.0;
    final double distPenalty = isErode ? 2.0 : 5.0;
    final double riskPenalty = cropItem.perishability == 'High' ? 4.0 : 1.0;
    final double calculatedScore = (priceFactor + demandFactor - waitPenalty - distPenalty - riskPenalty) + 12.4;
    final double finalScore = min(99.4, max(85.0, calculatedScore));

    final recommendedCentre = CentreInfo(
      id: 'ERD-HUB-01',
      name: isErode ? 'Erode Central Regulated Hub' : '${registration.location} Agricultural Market Centre',
      address: 'Gate 2, Perundurai Road Agro Complex, ${registration.location}',
      distanceKm: isErode ? 4.2 : 6.5,
      operatingHours: '8:00 AM - 6:00 PM',
      contactPhone: '+91 94432 01824',
    );

    return DetailedAiRecommendation(
      registration: registration,
      cropItem: cropItem,
      recommendedCentre: recommendedCentre,
      recommendedSlot: '2:00 PM - 3:00 PM',
      expectedWaitMinutes: 20,
      predictedPricePerKg: price,
      estimatedNetRealization: netRealization,
      freshnessRisk: cropItem.perishability == 'High' ? 'Low (Quick Transit)' : 'Very Low',
      transportCostEstimate: '₹${(qty * 0.45).toStringAsFixed(0)}',
      overallScore: finalScore,
      rationaleEn:
          '• Erode Hub has lowest queue congestion (20 mins wait) in the 2:00 PM slot.\n'
          '• ${cropItem.nameEn} prices predicted to peak at ₹${price.toStringAsFixed(0)}/kg today.\n'
          '• Automated AI moisture grading and instant DBT bank transfer guarantee.',
      rationaleTa:
          '• ஈரோடு மையத்தில் மதியம் 2 மணிக்கு குறைந்த காத்திருப்பு நேரம் (20 நிமிடம்) உள்ளது.\n'
          '• ${cropItem.nameTa} விலை இன்று கிலோ ₹${price.toStringAsFixed(0)} உச்சம் பெற கணிக்கப்பட்டுள்ளது.\n'
          '• AI தானியங்கி ஈரப்பதம் மற்றும் தரம் சரிபார்ப்பு மூலம் 2 மணி நேரத்தில் வங்கிக்கு நேரடி DBT பணம்.',
      availableSlots: const [
        '10:00 AM - 11:00 AM',
        '12:00 PM - 1:00 PM',
        '2:00 PM - 3:00 PM (AI Recommended)',
        '4:00 PM - 5:00 PM',
      ],
      // BEST VALUE ALTERNATIVE
      bestValueAlternative: AlternativeCentre(
        name: 'Perundurai Regulated Agro Market',
        distanceKm: 8.4,
        waitingTimeMinutes: 35,
        predictedPrice: price + 1.5,
        demand: 'VERY HIGH',
        tradeoffTag: 'BEST VALUE',
        score: 92.0,
        reasonEn: 'Higher price realization (+₹1.50/kg) with moderate queue.',
        reasonTa: 'கூடுதல் லாப விலை (+₹1.50/கிலோ), மிதமான காத்திருப்பு நேரம்.',
      ),
      // FASTEST INTAKE ALTERNATIVE
      fastestAlternative: AlternativeCentre(
        name: 'Bhavani Sub-Centre Express Gate',
        distanceKm: 12.1,
        waitingTimeMinutes: 12,
        predictedPrice: price - 1.0,
        demand: 'HIGH',
        tradeoffTag: 'FASTEST INTAKE',
        score: 88.5,
        reasonEn: 'Quickest turnaround (12 mins wait) for immediate dispatch.',
        reasonTa: 'மிக விரைவான இறக்குமதி (12 நிமிடம் மட்டும்), உடனடி விற்பனை.',
      ),
      // SAFEST / LOW RISK ALTERNATIVE
      safestAlternative: AlternativeCentre(
        name: 'Modakkurichi Local Intake Point',
        distanceKm: 3.8,
        waitingTimeMinutes: 25,
        predictedPrice: price,
        demand: 'MODERATE',
        tradeoffTag: 'SAFEST / LOW RISK',
        score: 86.0,
        reasonEn: 'Nearest distance (3.8 km) with minimal spoilage and transport cost.',
        reasonTa: 'மிக அருகிலுள்ள மையம் (3.8 கி.மீ), குறைவான போக்குவரத்து செலவு.',
      ),
    );
  }

  // Pre-packaged 1-Click SIH Demo Scenario
  static ProduceRegistration getDemoScenarioRegistration() {
    return ProduceRegistration(
      farmerName: 'Ravi Kumar',
      crop: 'Tomato',
      quantityKg: 850.0,
      location: 'Erode',
      readyStatus: 'Harvested & Ready for Transport',
    );
  }

  // Slot Confirmation & Gate Token Pass
  static Future<SlotBooking> confirmBooking({
    required ProduceRegistration registration,
    required String centreName,
    required String centreAddress,
    required String timeSlot,
    required String vehicleType,
    String? vehicleNumber,
    required double predictedPricePerKg,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));

    final randomId = (1000 + Random().nextInt(9000)).toString();
    final bookingId = 'BK-F2H-$randomId';
    final tokenNumber = 'F2H-ERD-$randomId';

    return SlotBooking(
      bookingId: bookingId,
      tokenNumber: tokenNumber,
      farmerName: registration.farmerName,
      crop: registration.crop,
      quantityKg: registration.quantityKg,
      location: registration.location,
      centreName: centreName,
      centreAddress: centreAddress,
      timeSlot: timeSlot,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber ?? 'TN-33-AU-4521',
      predictedPricePerKg: predictedPricePerKg,
      estimatedTotalAmount: predictedPricePerKg * registration.quantityKg,
      bookingTime: DateTime.now(),
      milestones: [
        MilestoneItem(
          titleKey: 'step1Booked',
          descKey: 'step1BookedDesc',
          state: MilestoneState.completed,
          timestamp: 'Today, Just Now',
        ),
        const MilestoneItem(
          titleKey: 'step2Arrived',
          descKey: 'step2ArrivedDesc',
          state: MilestoneState.inProgress,
          timestamp: 'Scheduled for allocated slot',
        ),
        const MilestoneItem(
          titleKey: 'step3Quality',
          descKey: 'step3QualityDesc',
          state: MilestoneState.upcoming,
        ),
        const MilestoneItem(
          titleKey: 'step4Purchased',
          descKey: 'step4PurchasedDesc',
          state: MilestoneState.upcoming,
        ),
        const MilestoneItem(
          titleKey: 'step5Dispatched',
          descKey: 'step5DispatchedDesc',
          state: MilestoneState.upcoming,
        ),
      ],
    );
  }

  // Initial Sample Active Booking
  static SlotBooking getInitialSampleBooking() {
    return SlotBooking(
      bookingId: 'BK-F2H-8420',
      tokenNumber: 'F2H-ERD-8420',
      farmerName: 'Ravi Kumar',
      crop: 'Tomato',
      quantityKg: 850.0,
      location: 'Erode',
      centreName: 'Erode Central Regulated Hub',
      centreAddress: 'Gate 2, Perundurai Road Agro Complex, Erode',
      timeSlot: '2:00 PM - 3:00 PM',
      vehicleType: 'Mini Truck / Tata Ace (Up to 1.5 Tons)',
      vehicleNumber: 'TN-33-AU-4521',
      predictedPricePerKg: 28.0,
      estimatedTotalAmount: 23800.0,
      bookingTime: DateTime.now().subtract(const Duration(minutes: 35)),
      milestones: [
        MilestoneItem(
          titleKey: 'step1Booked',
          descKey: 'step1BookedDesc',
          state: MilestoneState.completed,
          timestamp: 'Today, 10:15 AM',
        ),
        const MilestoneItem(
          titleKey: 'step2Arrived',
          descKey: 'step2ArrivedDesc',
          state: MilestoneState.inProgress,
          timestamp: 'In Transit • Est. 1:45 PM',
        ),
        const MilestoneItem(
          titleKey: 'step3Quality',
          descKey: 'step3QualityDesc',
          state: MilestoneState.upcoming,
        ),
        const MilestoneItem(
          titleKey: 'step4Purchased',
          descKey: 'step4PurchasedDesc',
          state: MilestoneState.upcoming,
        ),
        const MilestoneItem(
          titleKey: 'step5Dispatched',
          descKey: 'step5DispatchedDesc',
          state: MilestoneState.upcoming,
        ),
      ],
    );
  }
}
