import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../services/demand_forecast_service.dart';
import '../services/market_data_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import 'demand_forecast_screen.dart';

class CropComparisonScreen extends StatefulWidget {
  final List<String>? initialCrops;

  const CropComparisonScreen({
    super.key,
    this.initialCrops,
  });

  @override
  State<CropComparisonScreen> createState() => _CropComparisonScreenState();
}

class _CropComparisonScreenState extends State<CropComparisonScreen> {
  final List<String> _selectedCrops = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialCrops != null && widget.initialCrops!.isNotEmpty) {
      for (final crop in widget.initialCrops!) {
        if (!_selectedCrops.contains(crop) && _selectedCrops.length < 3) {
          _selectedCrops.add(crop);
        }
      }
    } else {
      _selectedCrops.addAll(['Tomato', 'Onion']);
    }
  }

  void _addCrop(String cropName) {
    if (_selectedCrops.contains(cropName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$cropName is already added to comparison.')),
      );
      return;
    }
    if (_selectedCrops.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 3 crops can be compared simultaneously.')),
      );
      return;
    }
    setState(() {
      _selectedCrops.add(cropName);
    });
  }

  void _removeCrop(int index) {
    if (_selectedCrops.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one crop must remain in comparison.')),
      );
      return;
    }
    setState(() {
      _selectedCrops.removeAt(index);
    });
  }

  void _showAddCropPicker(BuildContext context, FarmFlowState state, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final availableCrops = MasterCropCatalogue.allCrops.where((c) {
              final q = query.toLowerCase();
              final matchesQuery = c.nameEn.toLowerCase().contains(q) || c.nameTa.toLowerCase().contains(q);
              final notAlreadySelected = !_selectedCrops.any((sc) => sc.toLowerCase() == c.nameEn.toLowerCase());
              return matchesQuery && notAlreadySelected;
            }).toList();

            return Container(
              padding: const EdgeInsets.all(20),
              height: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.isTamil ? 'ஒப்பிட பயிரைத் தேர்வு செய்க' : 'Select Crop to Compare',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      hintText: state.isTamil ? 'பயிரைத் தேடுக...' : 'Search crop name...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (val) => setModalState(() => query = val),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: availableCrops.length,
                      itemBuilder: (context, idx) {
                        final crop = availableCrops[idx];
                        return ListTile(
                          leading: CropImageWidget(cropName: crop.nameEn, size: 36),
                          title: Text(
                            state.isTamil ? crop.nameTa : crop.nameEn,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('₹${crop.basePricePerKg.toStringAsFixed(0)}/kg • ${crop.demandLevel} Demand'),
                          trailing: const Icon(Icons.add_circle_outline, color: Colors.green),
                          onTap: () {
                            Navigator.pop(ctx);
                            _addCrop(crop.nameEn);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    // Load comparison data from centralized MarketDataService and DemandForecastService
    final List<_ComparisonData> cropData = _selectedCrops.map((cropName) {
      final entry = MarketDataService.findByNameOrDefault(cropName);
      final forecast = DemandForecastService.getForecast(cropName: cropName, location: state.selectedDistrict);
      return _ComparisonData(
        nameEn: entry.nameEn,
        nameTa: entry.nameTa,
        directHubPrice: entry.directHubPrice,
        localMandiPrice: entry.localMandiPrice,
        regionalMandiPrice: entry.regionalMandiPrice,
        demandLevel: entry.demandLevel,
        trend: forecast.trend,
        peakDay: forecast.peakDayLabel,
        peakScore: forecast.peakScore,
        aiConfidence: forecast.aiConfidence,
        perishability: MasterCropCatalogue.findByName(cropName).perishability,
        season: MasterCropCatalogue.findByName(cropName).season,
        net500kg: entry.directHubPrice * 500.0,
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('cropComparisonTitle')),
        actions: [
          if (_selectedCrops.length < 3)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add Crop (Max 3)',
              onPressed: () => _showAddCropPicker(context, state, isDark),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header explanation
            Text(
              state.isTamil ? 'சந்தை விலை & தேவை ஒப்பீடு (அதிகபட்சம் 3 பயிர்கள்)' : 'Multi-Crop Realization & Demand Comparison',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textMuted),
            ),
            const SizedBox(height: 14),

            // Crop Headers Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 120), // Left column header space
                ...List.generate(cropData.length, (i) {
                  final c = cropData[i];
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: InkWell(
                              onTap: () => _removeCrop(i),
                              child: const Icon(Icons.close, size: 16, color: Colors.grey),
                            ),
                          ),
                          CropImageWidget(cropName: c.nameEn, size: 40),
                          const SizedBox(height: 6),
                          Text(
                            state.isTamil ? c.nameTa : c.nameEn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textPrimary),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => DemandForecastScreen(initialCrop: c.nameEn)),
                              );
                            },
                            child: Text(
                              'Forecast →',
                              style: TextStyle(fontSize: 10, color: primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (_selectedCrops.length < 3)
                  Expanded(
                    child: InkWell(
                      onTap: () => _showAddCropPicker(context, state, isDark),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 110,
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSecondarySurface : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border, style: BorderStyle.solid),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_circle_outline, color: primary, size: 28),
                            const SizedBox(height: 4),
                            Text('Add Crop', style: TextStyle(fontSize: 11, color: textMuted)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // Comparison Metrics Table
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _buildRow('Hub Spot Realization', cropData.map((c) => '₹${c.directHubPrice.toStringAsFixed(0)}/kg').toList(), primary, isBold: true),
                    const Divider(height: 1),
                    _buildRow('Regional Mandi (est.)', cropData.map((c) => '₹${c.regionalMandiPrice.toStringAsFixed(0)}/kg').toList(), textPrimary),
                    const Divider(height: 1),
                    _buildRow('Local Mandi (middleman)', cropData.map((c) => '₹${c.localMandiPrice.toStringAsFixed(0)}/kg').toList(), textMuted),
                    const Divider(height: 1),
                    _buildRow('Demand Level', cropData.map((c) => c.demandLevel).toList(), Colors.green, isBold: true),
                    const Divider(height: 1),
                    _buildRow('7-Day Trend', cropData.map((c) => c.trend).toList(), textPrimary),
                    const Divider(height: 1),
                    _buildRow('Peak Demand Date', cropData.map((c) => c.peakDay).toList(), Colors.purple.shade700),
                    const Divider(height: 1),
                    _buildRow('AI Confidence', cropData.map((c) => '${c.aiConfidence.toInt()}%').toList(), textPrimary),
                    const Divider(height: 1),
                    _buildRow('Perishability', cropData.map((c) => c.perishability).toList(), textPrimary),
                    const Divider(height: 1),
                    _buildRow('Est. Payout on 500kg', cropData.map((c) => '₹${c.net500kg.toStringAsFixed(0)}').toList(), AppTheme.success, isBold: true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String metric, List<String> values, Color valueColor, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              metric,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          ...values.map((v) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                v,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: valueColor,
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _ComparisonData {
  final String nameEn;
  final String nameTa;
  final double directHubPrice;
  final double localMandiPrice;
  final double regionalMandiPrice;
  final String demandLevel;
  final String trend;
  final String peakDay;
  final double peakScore;
  final double aiConfidence;
  final String perishability;
  final String season;
  final double net500kg;

  const _ComparisonData({
    required this.nameEn,
    required this.nameTa,
    required this.directHubPrice,
    required this.localMandiPrice,
    required this.regionalMandiPrice,
    required this.demandLevel,
    required this.trend,
    required this.peakDay,
    required this.peakScore,
    required this.aiConfidence,
    required this.perishability,
    required this.season,
    required this.net500kg,
  });
}
