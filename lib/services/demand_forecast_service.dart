import '../models/crop_catalogue.dart';
import 'market_data_service.dart';

enum ForecastDateFilter {
  today,
  tomorrow,
  next7Days,
  custom,
}

class DemandForecastDay {
  final DateTime date;
  final String dayLabel;
  final String formattedDate;
  final double demandScore; // 0 - 100
  final String demandLevel; // LOW, MEDIUM, HIGH, VERY HIGH
  final double projectedPrice;

  const DemandForecastDay({
    required this.date,
    required this.dayLabel,
    required this.formattedDate,
    required this.demandScore,
    required this.demandLevel,
    required this.projectedPrice,
  });
}

class CropAlternativeDemand {
  final String cropId;
  final String cropName;
  final String cropNameTa;
  final String demandLevel;
  final String trend; // 'Rising ↑', 'Stable →', 'Falling ↓'
  final double indicativePrice;
  final double recommendationScore; // 0 - 100
  final List<double> sevenDayScores;
  final String keyAdvantage;

  const CropAlternativeDemand({
    required this.cropId,
    required this.cropName,
    required this.cropNameTa,
    required this.demandLevel,
    required this.trend,
    required this.indicativePrice,
    required this.recommendationScore,
    required this.sevenDayScores,
    required this.keyAdvantage,
  });
}

class DemandForecastResult {
  final String cropId;
  final String cropName;
  final String cropNameTa;
  final String currentDemandLevel;
  final String trend;
  final double aiConfidence;
  final DateTime peakDate;
  final String peakDayLabel;
  final double peakScore;
  final List<DemandForecastDay> forecastDays;
  final String insightText;
  final String actionAdvice;
  final List<CropAlternativeDemand> alternatives;
  final CropAlternativeDemand bestAlternative;
  final bool isPrototype;

  const DemandForecastResult({
    required this.cropId,
    required this.cropName,
    required this.cropNameTa,
    required this.currentDemandLevel,
    required this.trend,
    required this.aiConfidence,
    required this.peakDate,
    required this.peakDayLabel,
    required this.peakScore,
    required this.forecastDays,
    required this.insightText,
    required this.actionAdvice,
    required this.alternatives,
    required this.bestAlternative,
    this.isPrototype = true,
  });

  /// Base price for Today (grounded in the catalogue)
  double get todayPrice => forecastDays.isNotEmpty ? forecastDays.first.projectedPrice : 28.0;

  /// Get forecast day for a given date filter
  DemandForecastDay getDayForFilter(ForecastDateFilter filter, {DateTime? customDate}) {
    if (forecastDays.isEmpty) {
      return DemandForecastDay(
        date: DateTime.now(),
        dayLabel: 'Today',
        formattedDate: 'Today',
        demandScore: 80,
        demandLevel: currentDemandLevel,
        projectedPrice: todayPrice,
      );
    }

    switch (filter) {
      case ForecastDateFilter.today:
        return forecastDays[0];
      case ForecastDateFilter.tomorrow:
        return forecastDays.length > 1 ? forecastDays[1] : forecastDays[0];
      case ForecastDateFilter.next7Days:
        // Return peak day as the representative day
        return forecastDays.firstWhere(
          (d) => d.date.day == peakDate.day,
          orElse: () => forecastDays[0],
        );
      case ForecastDateFilter.custom:
        if (customDate != null) {
          try {
            return forecastDays.firstWhere(
              (d) =>
                  d.date.year == customDate.year &&
                  d.date.month == customDate.month &&
                  d.date.day == customDate.day,
            );
          } catch (_) {
            // Projected extrapolation for custom date
            final diff = customDate.difference(DateTime.now()).inDays;
            final score = (peakScore - (diff * 0.8)).clamp(50.0, 95.0);
            return DemandForecastDay(
              date: customDate,
              dayLabel: '${customDate.day}/${customDate.month}',
              formattedDate: '${customDate.day}/${customDate.month}/${customDate.year}',
              demandScore: score,
              demandLevel: score >= 80 ? 'HIGH' : 'MODERATE',
              projectedPrice: (todayPrice * (1.0 + (score - 70) / 200)).roundToDouble(),
            );
          }
        }
        return forecastDays[0];
    }
  }
}

class DemandForecastService {
  DemandForecastService._();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  static String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
  static String _formatDay(DateTime d) => _weekdays[d.weekday - 1];

  /// Generate a dynamic 7-day AI demand forecast for any crop.
  /// Price is strictly derived from MasterCropCatalogue.basePricePerKg.
  static DemandForecastResult getForecast({
    required String cropName,
    String location = 'Erode',
  }) {
    // Lookup via MarketDataService / MasterCropCatalogue
    final marketEntry = MarketDataService.findByName(cropName);
    final cropItem = marketEntry != null
        ? (MasterCropCatalogue.findById(marketEntry.cropId) ?? MasterCropCatalogue.findByName(cropName))
        : MasterCropCatalogue.findByName(cropName);

    final now = DateTime.now();
    final nameLower = cropItem.nameEn.toLowerCase();
    final basePrice = cropItem.basePricePerKg;

    List<double> scoreOffsets;
    String trend;
    String currentLevel;
    double confidence;
    String insight;
    String advice;

    if (nameLower.contains('tomato') || nameLower.contains('தக்காளி')) {
      scoreOffsets = [72.0, 76.0, 79.0, 84.0, 91.0, 87.0, 81.0];
      trend = 'Rising ↑';
      currentLevel = 'HIGH';
      confidence = 88.0;
      insight = 'Tomato urban demand from Chennai and Bengaluru retail channels is projected to peak within the next 4-5 days, driven by weekend consumer uptake.';
      advice = 'Consider scheduling harvest and booking procurement slot for the peak window to lock in premium realization.';
    } else if (nameLower.contains('onion') || nameLower.contains('வெங்காயம்')) {
      scoreOffsets = [68.0, 72.0, 76.0, 80.0, 85.0, 88.0, 92.0];
      trend = 'Rising ↑';
      currentLevel = 'HIGH';
      confidence = 91.0;
      insight = 'Steady institutional procurement and low regional arrivals are creating sustained demand momentum across Western Tamil Nadu.';
      advice = 'Excellent window for graded produce. Bulk aggregation can capture direct wholesale premium.';
    } else if (nameLower.contains('coconut') || nameLower.contains('தேங்காய்')) {
      scoreOffsets = [78.0, 80.0, 82.0, 85.0, 87.0, 89.0, 91.0];
      trend = 'Rising ↑';
      currentLevel = 'VERY HIGH';
      confidence = 94.0;
      insight = 'Copra oil mill demand and fresh kernel industrial processing demand remain exceptionally high and stable over the 7-day forecast.';
      advice = 'Low perishability gives you pricing leverage. No rush dispatch needed.';
    } else if (nameLower.contains('shallot') || nameLower.contains('சின்ன வெங்காயம்')) {
      scoreOffsets = [70.0, 73.0, 75.0, 77.0, 76.0, 75.0, 74.0];
      trend = 'Stable →';
      currentLevel = 'HIGH';
      confidence = 85.0;
      insight = 'Local culinary and hotel consumption shows consistent demand without major price volatility across Erode-Coimbatore corridors.';
      advice = 'Maintain normal dispatch schedules. Grade A grading yields consistent margins.';
    } else if (nameLower.contains('chilli') || nameLower.contains('மிளகாய்')) {
      scoreOffsets = [75.0, 79.0, 83.0, 88.0, 90.0, 86.0, 82.0];
      trend = 'Rising ↑';
      currentLevel = 'HIGH';
      confidence = 87.0;
      insight = 'High spice processing demand and interstate buyers seeking green chillies for northern distribution.';
      advice = 'Harvest in early morning hours to preserve capsaicin and moisture before dispatch.';
    } else if (nameLower.contains('turmeric') || nameLower.contains('மஞ்சள்')) {
      scoreOffsets = [85.0, 88.0, 91.0, 94.0, 96.0, 93.0, 90.0];
      trend = 'Rising ↑';
      currentLevel = 'VERY HIGH';
      confidence = 93.0;
      insight = 'Turmeric export contracts and pharmaceutical extraction orders are driving exceptional spot realization at Erode regulated hub.';
      advice = 'Grade A+ quality (curcumin > 4.5%) captures up to +18% premium over standard mandi rates.';
    } else if (nameLower.contains('banana') || nameLower.contains('வாழை')) {
      scoreOffsets = [65.0, 68.0, 70.0, 72.0, 75.0, 73.0, 70.0];
      trend = 'Stable →';
      currentLevel = 'MODERATE';
      confidence = 86.0;
      insight = 'Institutional consumption across schools and hospitality sectors maintains steady daily intake with low volatility.';
      advice = 'Dispatch in refrigerated / ventilated crates to prevent pre-ripening in transit.';
    } else {
      final base = cropItem.demandLevel == 'VERY HIGH'
          ? 82.0
          : (cropItem.demandLevel == 'HIGH' ? 74.0 : 62.0);
      scoreOffsets = [
        base,
        base + 3.0,
        base + 6.0,
        base + 10.0,
        base + 12.0,
        base + 8.0,
        base + 4.0,
      ];
      trend = 'Rising ↑';
      currentLevel = cropItem.demandLevel;
      confidence = 86.0;
      insight = '${cropItem.nameEn} exhibits steady market interest with projected peak procurement demand mid-week.';
      advice = 'Monitor weighbridge queue times and book slot 24 hours prior to dispatch.';
    }

    final forecastDays = <DemandForecastDay>[];
    double peakScore = -1.0;
    DateTime peakDate = now;
    String peakDayLabel = '';

    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      final score = scoreOffsets[i].clamp(20.0, 99.0);

      // CRITICAL: Day 0 price MUST match basePricePerKg exactly so it is 100% consistent!
      final double projPrice;
      if (i == 0) {
        projPrice = basePrice;
      } else {
        final priceMultiplier = 1.0 + ((score - scoreOffsets[0]) / 100.0) * 0.22;
        projPrice = (basePrice * priceMultiplier).roundToDouble();
      }

      String dayLabel;
      if (i == 0) {
        dayLabel = 'Today';
      } else if (i == 1) {
        dayLabel = 'Tomorrow';
      } else {
        dayLabel = _formatDay(date);
      }

      final formattedDate = _formatDate(date);

      String level;
      if (score >= 88) {
        level = 'VERY HIGH';
      } else if (score >= 75) {
        level = 'HIGH';
      } else if (score >= 55) {
        level = 'MEDIUM';
      } else {
        level = 'MODERATE';
      }

      if (score > peakScore) {
        peakScore = score;
        peakDate = date;
        peakDayLabel = formattedDate;
      }

      forecastDays.add(
        DemandForecastDay(
          date: date,
          dayLabel: dayLabel,
          formattedDate: formattedDate,
          demandScore: score,
          demandLevel: level,
          projectedPrice: projPrice,
        ),
      );
    }

    final alternatives = _generateAlternatives(cropItem);
    final bestAlternative = alternatives.isNotEmpty
        ? alternatives.first
        : CropAlternativeDemand(
            cropId: 'veg-02',
            cropName: 'Onion',
            cropNameTa: 'வெங்காயம்',
            demandLevel: 'HIGH',
            trend: 'Rising ↑',
            indicativePrice: 34.0,
            recommendationScore: 92.0,
            sevenDayScores: [68, 72, 76, 80, 85, 88, 92],
            keyAdvantage: 'High institutional procurement demand and stable shelf-life.',
          );

    return DemandForecastResult(
      cropId: cropItem.id,
      cropName: cropItem.nameEn,
      cropNameTa: cropItem.nameTa,
      currentDemandLevel: currentLevel,
      trend: trend,
      aiConfidence: confidence,
      peakDate: peakDate,
      peakDayLabel: peakDayLabel,
      peakScore: peakScore,
      forecastDays: forecastDays,
      insightText: insight,
      actionAdvice: advice,
      alternatives: alternatives,
      bestAlternative: bestAlternative,
    );
  }

  /// Dynamically generates alternatives from MasterCropCatalogue.
  /// Uses ACTUAL basePricePerKg for each alternative crop — never hardcoded!
  static List<CropAlternativeDemand> _generateAlternatives(CropItem selectedCrop) {
    // Prefer crops with HIGH or VERY HIGH demand that are different from the selected crop
    final candidateCrops = MasterCropCatalogue.allCrops
        .where((c) =>
            c.id != selectedCrop.id &&
            c.nameEn.toLowerCase() != selectedCrop.nameEn.toLowerCase())
        .toList();

    // Sort by demand level and rating
    candidateCrops.sort((a, b) {
      final aDemandVal = a.demandLevel == 'VERY HIGH' ? 2 : (a.demandLevel == 'HIGH' ? 1 : 0);
      final bDemandVal = b.demandLevel == 'VERY HIGH' ? 2 : (b.demandLevel == 'HIGH' ? 1 : 0);
      if (aDemandVal != bDemandVal) return bDemandVal.compareTo(aDemandVal);
      return b.rating.compareTo(a.rating);
    });

    final keyAdvantages = {
      'onion': 'High institutional procurement demand & long post-harvest shelf life.',
      'shallots': 'Consistently high local mandi realization and strong hotel chain demand.',
      'coconut': 'Near zero storage perishability risk and booming copra mill buyer interest.',
      'green chilli': 'High per-kg realization with direct spice processor contracting.',
      'tomato': 'Fast 24-hour turnaround at local procurement hub with verified buyer match.',
      'turmeric': 'Strong export contracts and medicinal extraction industry orders.',
      'banana': 'Steady year-round retail uptake across urban supermarkets.',
      'potato': 'Minimal price fluctuation and excellent cold storage longevity.',
      'carrot': 'High demand in urban juice bars and salad distribution networks.',
      'groundnut': 'Heavy industrial demand from regional oil extraction facilities.',
    };

    final result = <CropAlternativeDemand>[];
    final selectedCropsAdded = <String>{};

    for (final crop in candidateCrops) {
      if (result.length >= 4) break;
      if (selectedCropsAdded.contains(crop.nameEn.toLowerCase())) continue;
      selectedCropsAdded.add(crop.nameEn.toLowerCase());

      final double baseScore = crop.demandLevel == 'VERY HIGH' ? 88.0 : 78.0;
      final scores = [
        baseScore - 6,
        baseScore - 3,
        baseScore,
        baseScore + 4,
        baseScore + 8,
        baseScore + 6,
        baseScore + 2,
      ].map((s) => s.clamp(50.0, 98.0).toDouble()).toList();

      final key = crop.nameEn.toLowerCase();
      final advantage = keyAdvantages.entries
          .firstWhere((e) => key.contains(e.key), orElse: () => MapEntry(key, 'High buyer interest in ${crop.preferredRegion} APMC with verified direct settlement.'))
          .value;

      result.add(
        CropAlternativeDemand(
          cropId: crop.id,
          cropName: crop.nameEn,
          cropNameTa: crop.nameTa,
          demandLevel: crop.demandLevel,
          trend: 'Rising ↑',
          indicativePrice: crop.basePricePerKg, // ACTUAL price from catalogue!
          recommendationScore: (baseScore + 5.0).clamp(60.0, 99.0),
          sevenDayScores: scores,
          keyAdvantage: advantage,
        ),
      );
    }

    result.sort((a, b) => b.recommendationScore.compareTo(a.recommendationScore));
    return result;
  }
}
