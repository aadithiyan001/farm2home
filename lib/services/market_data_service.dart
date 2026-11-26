// ============================================================
// MARKET DATA SERVICE — Farm2Home
// Single source of truth for ALL crop market prices.
//
// All prices are derived from MasterCropCatalogue.basePricePerKg.
// DATA IS NOT REAL-TIME. Clearly labeled as prototype/reference data.
//
// Usage:
//   MarketDataService.allEntries        — full catalogue as market entries
//   MarketDataService.featuredEntries   — market pulse strip entries
//   MarketDataService.findByName(name)  — lookup by English/Tamil name
//   MarketDataService.findByCropId(id)  — lookup by crop ID
//   MarketDataService.getPriceHistory() — derived price trend
// ============================================================

import '../models/crop_catalogue.dart';

/// A single market data record with explicit pricing tiers.
/// Distinguishes:
/// - Local Mandi price (with middleman commission deductions)
/// - Regional Mandi price (with transit/handling overheads)
/// - Farm2Home Direct Hub price (full transparent direct realization)
class MarketDataEntry {
  final String cropId;
  final String nameEn;
  final String nameTa;
  final String region;
  final String market;
  final double pricePerKg; // Farm2Home Direct Hub realization price
  final String unit;

  /// 'up' | 'stable' | 'down'
  final String trend;

  /// 'VERY HIGH' | 'HIGH' | 'MODERATE' | 'STABLE'
  final String demandLevel;

  /// Human-readable source shown on every price display.
  final String dataSource;

  /// Timestamp of when this data was last refreshed.
  final DateTime lastUpdated;

  /// True when serving from local cache (no connectivity).
  final bool isCached;

  const MarketDataEntry({
    required this.cropId,
    required this.nameEn,
    required this.nameTa,
    required this.region,
    required this.market,
    required this.pricePerKg,
    required this.unit,
    required this.trend,
    required this.demandLevel,
    required this.dataSource,
    required this.lastUpdated,
    this.isCached = false,
  });

  /// Local APMC Mandi price (typically 15-20% lower due to trader commissions)
  double get localMandiPrice => (pricePerKg * 0.82).roundToDouble();

  /// Regional APMC Mandi price (e.g. Coimbatore/Chennai, ~10-15% lower after transport costs)
  double get regionalMandiPrice => (pricePerKg * 0.88).roundToDouble();

  /// Farm2Home Direct Hub realization price (100% full value, zero middlemen)
  double get directHubPrice => pricePerKg;

  MarketDataEntry copyWith({bool? isCached, DateTime? lastUpdated}) =>
      MarketDataEntry(
        cropId: cropId,
        nameEn: nameEn,
        nameTa: nameTa,
        region: region,
        market: market,
        pricePerKg: pricePerKg,
        unit: unit,
        trend: trend,
        demandLevel: demandLevel,
        dataSource: dataSource,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        isCached: isCached ?? this.isCached,
      );
}

class MarketDataService {
  MarketDataService._();

  // ──────────────────────────────────────────────
  // Constants & Session State
  // ──────────────────────────────────────────────

  /// Mandatory label: Never claim data is real-time without genuine external API.
  static const String kDataSourceLabel =
      'Farm2Home Prototype \u2022 APMC Reference Price \u2022 Not real-time';

  /// Session timestamp
  static DateTime _lastRefreshTime = DateTime.now();

  static DateTime get lastRefreshTime => _lastRefreshTime;

  static void recordRefresh() {
    _lastRefreshTime = DateTime.now();
  }

  // ──────────────────────────────────────────────
  // Internal helpers
  // ──────────────────────────────────────────────

  static String _trendFor(CropItem crop) {
    switch (crop.demandLevel) {
      case 'VERY HIGH':
        return 'up';
      case 'HIGH':
        return 'up';
      case 'MODERATE':
        return 'stable';
      default:
        return 'stable';
    }
  }

  // ──────────────────────────────────────────────
  // ALL ENTRIES — single canonical source of truth
  // ──────────────────────────────────────────────

  static List<MarketDataEntry> get allEntries {
    return MasterCropCatalogue.allCrops
        .map(
          (crop) => MarketDataEntry(
            cropId: crop.id,
            nameEn: crop.nameEn,
            nameTa: crop.nameTa,
            region: crop.preferredRegion,
            market: '${crop.preferredRegion} APMC',
            pricePerKg: crop.basePricePerKg,
            unit: 'kg',
            trend: _trendFor(crop),
            demandLevel: crop.demandLevel,
            dataSource: kDataSourceLabel,
            lastUpdated: _lastRefreshTime,
          ),
        )
        .toList();
  }

  // ──────────────────────────────────────────────
  // FEATURED ENTRIES — shown in Market Pulse strip
  // ──────────────────────────────────────────────

  static const List<String> _featuredNames = [
    'Tomato',
    'Onion',
    'Turmeric',
    'Banana',
    'Tapioca',
    'Groundnut',
    'Coconut',
    'Green Chilli',
    'Carrot',
    'Shallots',
  ];

  static List<MarketDataEntry> get featuredEntries {
    final all = allEntries;
    final result = <MarketDataEntry>[];

    for (final name in _featuredNames) {
      try {
        result.add(all.firstWhere(
          (e) => e.nameEn.toLowerCase() == name.toLowerCase(),
        ));
      } catch (_) {}
    }

    if (result.length < 6) {
      for (final e in all) {
        if (result.length >= 10) break;
        if (!result.any((r) => r.cropId == e.cropId) &&
            e.demandLevel == 'VERY HIGH') {
          result.add(e);
        }
      }
    }

    return result;
  }

  // ──────────────────────────────────────────────
  // FIND METHODS
  // ──────────────────────────────────────────────

  static MarketDataEntry? findByCropId(String cropId) {
    try {
      return allEntries.firstWhere((e) => e.cropId == cropId);
    } catch (_) {
      return null;
    }
  }

  static MarketDataEntry? findByName(String name) {
    try {
      final q = name.trim().toLowerCase();
      return allEntries.firstWhere(
        (e) =>
            e.nameEn.toLowerCase() == q ||
            e.nameTa.toLowerCase() == q ||
            e.cropId.toLowerCase() == q,
      );
    } catch (_) {
      return null;
    }
  }

  /// Always returns a valid entry (falls back to Tomato)
  static MarketDataEntry findByNameOrDefault(String name) {
    return findByName(name) ?? allEntries.first;
  }

  // ──────────────────────────────────────────────
  // PRICE HISTORY
  // Derived consistently from basePricePerKg.
  // ──────────────────────────────────────────────

  static List<double> getPriceHistory(String nameEn, {int days = 14}) {
    final entry = findByName(nameEn);
    final base = entry?.pricePerKg ?? 28.0;
    final start = base * 0.88;

    final List<double> history = [];
    for (int i = 0; i < days; i++) {
      final progress = days <= 1 ? 1.0 : i / (days - 1);
      final price = start + (base - start) * progress;
      final noise = (i % 3 == 0) ? base * 0.012 : -(base * 0.008);
      history.add(double.parse((price + noise).toStringAsFixed(1)));
    }

    // Ensure last point is exactly basePricePerKg
    if (history.isNotEmpty) {
      history[history.length - 1] = base;
    }

    return history;
  }

  // ──────────────────────────────────────────────
  // FORMATTED TIMESTAMPS
  // ──────────────────────────────────────────────

  static String get formattedLastUpdated {
    final d = _lastRefreshTime;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year} $h:$m';
  }

  static String get shortLastUpdated {
    final d = _lastRefreshTime;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m today';
  }
}
