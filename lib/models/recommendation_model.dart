class CentreInfo {
  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final String operatingHours;
  final String contactPhone;

  const CentreInfo({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.operatingHours,
    required this.contactPhone,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'distance_km': distanceKm,
    'operating_hours': operatingHours,
    'contact_phone': contactPhone,
  };

  factory CentreInfo.fromJson(Map<String, dynamic> json) => CentreInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    distanceKm: (json['distance_km'] as num).toDouble(),
    operatingHours: json['operating_hours'] as String,
    contactPhone: json['contact_phone'] as String,
  );
}

class AlternativeCentre {
  final String name;
  final double distanceKm;
  final int waitingTimeMinutes;
  final double predictedPrice;
  final String demand;
  final String tradeoffTag; // 'BEST VALUE', 'FASTEST INTAKE', 'SAFEST / LOW RISK'
  final double score;
  final String reasonEn;
  final String reasonTa;

  const AlternativeCentre({
    required this.name,
    required this.distanceKm,
    required this.waitingTimeMinutes,
    required this.predictedPrice,
    required this.demand,
    this.tradeoffTag = 'ALTERNATIVE',
    this.score = 8.5,
    this.reasonEn = 'Alternative procurement centre option with competitive pricing.',
    this.reasonTa = 'போட்டி விலையுடன் கூடிய மாற்று கொள்முதல் மையம்.',
  });

  String get centreName => name;

  Map<String, dynamic> toJson() => {
    'name': name,
    'distance_km': distanceKm,
    'waiting_time_minutes': waitingTimeMinutes,
    'predicted_price': predictedPrice,
    'demand': demand,
    'tradeoff_tag': tradeoffTag,
    'score': score,
    'reason_en': reasonEn,
    'reason_ta': reasonTa,
  };

  factory AlternativeCentre.fromJson(Map<String, dynamic> json) => AlternativeCentre(
    name: json['name'] as String,
    distanceKm: (json['distance_km'] as num).toDouble(),
    waitingTimeMinutes: json['waiting_time_minutes'] as int,
    predictedPrice: (json['predicted_price'] as num).toDouble(),
    demand: json['demand'] as String,
    tradeoffTag: json['tradeoff_tag'] as String? ?? 'ALTERNATIVE',
    score: (json['score'] as num?)?.toDouble() ?? 8.5,
    reasonEn: json['reason_en'] as String? ?? 'Alternative centre with good intake rate.',
    reasonTa: json['reason_ta'] as String? ?? 'நல்ல கொள்முதல் வசதியுள்ள மாற்று மையம்.',
  );
}

class ProcurementRecommendation {
  final CentreInfo recommendedCentre;
  final String recommendedSlot;
  final int expectedWaitingTimeMinutes;
  final String demandLevel; // 'HIGH', 'MEDIUM', 'MODERATE'
  final double predictedPricePerKg;
  final double estimatedTotalPayout;
  final String rationale;
  final List<String> availableSlots;
  final List<AlternativeCentre> alternativeCentres;

  ProcurementRecommendation({
    required this.recommendedCentre,
    required this.recommendedSlot,
    required this.expectedWaitingTimeMinutes,
    required this.demandLevel,
    required this.predictedPricePerKg,
    required this.estimatedTotalPayout,
    required this.rationale,
    required this.availableSlots,
    required this.alternativeCentres,
  });

  Map<String, dynamic> toJson() => {
    'recommended_centre': recommendedCentre.toJson(),
    'recommended_slot': recommendedSlot,
    'expected_waiting_time_minutes': expectedWaitingTimeMinutes,
    'demand_level': demandLevel,
    'predicted_price_per_kg': predictedPricePerKg,
    'estimated_total_payout': estimatedTotalPayout,
    'rationale': rationale,
    'available_slots': availableSlots,
    'alternative_centres': alternativeCentres.map((c) => c.toJson()).toList(),
  };

  factory ProcurementRecommendation.fromJson(Map<String, dynamic> json) =>
      ProcurementRecommendation(
        recommendedCentre: CentreInfo.fromJson(
          json['recommended_centre'] as Map<String, dynamic>,
        ),
        recommendedSlot: json['recommended_slot'] as String,
        expectedWaitingTimeMinutes: json['expected_waiting_time_minutes'] as int,
        demandLevel: json['demand_level'] as String,
        predictedPricePerKg: (json['predicted_price_per_kg'] as num).toDouble(),
        estimatedTotalPayout: (json['estimated_total_payout'] as num).toDouble(),
        rationale: json['rationale'] as String,
        availableSlots: (json['available_slots'] as List).map((e) => e.toString()).toList(),
        alternativeCentres: (json['alternative_centres'] as List)
            .map((e) => AlternativeCentre.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
