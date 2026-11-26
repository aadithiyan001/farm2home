import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../services/demand_forecast_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/crop_image_widget.dart';

class DemandForecastScreen extends StatefulWidget {
  final String initialCrop;
  final String? initialCropId;

  const DemandForecastScreen({
    super.key,
    this.initialCrop = 'Tomato',
    this.initialCropId,
  });

  @override
  State<DemandForecastScreen> createState() => _DemandForecastScreenState();
}

class _DemandForecastScreenState extends State<DemandForecastScreen> {
  late String _selectedCrop;
  final TextEditingController _searchController = TextEditingController();
  ForecastDateFilter _dateFilter = ForecastDateFilter.next7Days;
  DateTime? _customDate;

  final List<String> _popularCrops = [
    'Tomato',
    'Onion',
    'Coconut',
    'Shallots',
    'Chilli',
    'Banana',
    'Tapioca',
    'Turmeric',
    'Carrot',
    'Potato',
    'Brinjal',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCropId != null && widget.initialCropId!.isNotEmpty) {
      final item = MasterCropCatalogue.findById(widget.initialCropId!);
      _selectedCrop = item?.nameEn ?? widget.initialCrop;
    } else {
      _selectedCrop = widget.initialCrop;
    }
    if (!_popularCrops.any((c) => c.toLowerCase() == _selectedCrop.toLowerCase())) {
      _popularCrops.insert(0, _selectedCrop);
    }
    // Ensure absolute uniqueness in popular crops list
    final seen = <String>{};
    _popularCrops.retainWhere((c) => seen.add(c.toLowerCase()));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final forecast = DemandForecastService.getForecast(
      cropName: _selectedCrop,
      location: state.selectedDistrict,
    );

    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final cardBg = isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: Text(state.isTamil ? 'AI தேவை முன்னறிவிப்பு' : 'AI Demand Forecast'),
        actions: [
          IconButton(
            tooltip: state.tr('selectLanguage'),
            icon: const Icon(Icons.language),
            onPressed: () => LanguagePickerSheet.show(context),
          ),
          IconButton(
            tooltip: state.tr('switchTheme'),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => state.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Prototype Notice Banner
            _buildPrototypeBanner(isDark),
            const SizedBox(height: 14),

            // Crop Selector Section
            _buildCropSelector(state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 14),

            // Date Filter Bar (Today / Tomorrow / Next 7 Days / Custom)
            _buildDateFilterBar(forecast, state, isDark, primary, textPrimary, textMuted, border),
            const SizedBox(height: 16),

            // Current Demand & KPI Overview Card
            _buildCurrentDemandCard(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 20),

            // 7-Day Demand Line Graph
            _buildDemandGraphCard(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 20),

            // 7-Day Forecast Daily Timeline Cards
            _buildDailyTimeline(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 20),

            // AI Insight & Advisory Card
            _buildAiInsightCard(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 24),

            // Multi-Crop Comparative Demand Graph
            _buildComparativeGraphCard(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 20),

            // Best Alternative Recommendation Card
            _buildBestAlternativeCard(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 20),

            // AI Alternatives List
            _buildAlternativesList(forecast, state, isDark, primary, textPrimary, textMuted, border, cardBg),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PROTOTYPE BANNER
  // ============================================================
  Widget _buildPrototypeBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkAiPurpleBg : Colors.purple.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppTheme.darkAiPurple.withValues(alpha: 0.5) : Colors.purple.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome,
            size: 18,
            color: isDark ? AppTheme.darkAiPurple : Colors.purple.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Prototype AI Demand Model • Predictive estimates based on regional APMC trends & buyer orders.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : Colors.purple.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CROP SELECTOR
  // ============================================================
  Widget _buildCropSelector(
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              state.isTamil ? 'பயிரைத் தேர்ந்தெடுக்கவும்' : 'Select Crop for Forecast',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showCropSearchDialog(context, state, isDark),
              icon: const Icon(Icons.search, size: 16),
              label: Text(
                state.isTamil ? 'அனைத்து பயிர்கள் (${MasterCropCatalogue.allCrops.length})' : 'All Crops (${MasterCropCatalogue.allCrops.length})',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _popularCrops.map((cropName) {
              final isSelected = _selectedCrop.toLowerCase() == cropName.toLowerCase();
              final cropItem = MasterCropCatalogue.findByName(cropName);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    state.isTamil ? cropItem.nameTa : cropItem.nameEn,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                  backgroundColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightSecondarySurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: isSelected
                          ? (isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary)
                          : border,
                    ),
                  ),
                  onSelected: (val) {
                    if (val) {
                      setState(() {
                        _selectedCrop = cropName;
                      });
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _showCropSearchDialog(BuildContext context, FarmFlowState state, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) {
        String filter = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filtered = MasterCropCatalogue.allCrops.where((c) {
              final q = filter.toLowerCase();
              return c.nameEn.toLowerCase().contains(q) ||
                  c.nameTa.toLowerCase().contains(q) ||
                  c.categoryNameEn.toLowerCase().contains(q);
            }).toList();

            return AlertDialog(
              backgroundColor: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
              title: Text(
                state.isTamil ? 'பயிரைத் தேடுக' : 'Search Crop for Forecast',
                style: TextStyle(color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
              ),
              content: SizedBox(
                width: 360,
                height: 420,
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: state.isTamil ? 'பயிர் பெயரை தட்டச்சு செய்க...' : 'Type crop name...',
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (val) {
                        setDialogState(() => filter = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final c = filtered[i];
                          return ListTile(
                            dense: true,
                            leading: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: c.iconBgColor.withAlpha(isDark ? 40 : 25),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(c.icon, size: 18, color: c.iconBgColor),
                            ),
                            title: Text(
                              state.isTamil ? c.nameTa : c.nameEn,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${c.categoryNameEn} • ₹${c.basePricePerKg.toStringAsFixed(0)}/kg',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _selectedCrop = c.nameEn;
                                if (!_popularCrops.any((p) => p.toLowerCase() == c.nameEn.toLowerCase())) {
                                  _popularCrops.insert(0, c.nameEn);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(state.isTamil ? 'மூடுக' : 'Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // DATE FILTER BAR
  // ============================================================
  Widget _buildDateFilterBar(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              state.isTamil ? 'முன்னறிவிப்பு காலம்' : 'Forecast Horizon',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            if (_dateFilter == ForecastDateFilter.custom && _customDate != null)
              Text(
                '${_customDate!.day}/${_customDate!.month}/${_customDate!.year}',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primary),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildDateFilterChip(
                label: state.isTamil ? 'இன்று' : 'Today',
                selected: _dateFilter == ForecastDateFilter.today,
                onSelected: () => setState(() => _dateFilter = ForecastDateFilter.today),
                isDark: isDark,
                primary: primary,
                border: border,
              ),
              const SizedBox(width: 8),
              _buildDateFilterChip(
                label: state.isTamil ? 'நாளை' : 'Tomorrow',
                selected: _dateFilter == ForecastDateFilter.tomorrow,
                onSelected: () => setState(() => _dateFilter = ForecastDateFilter.tomorrow),
                isDark: isDark,
                primary: primary,
                border: border,
              ),
              const SizedBox(width: 8),
              _buildDateFilterChip(
                label: state.isTamil ? 'அடுத்த 7 நாட்கள்' : 'Next 7 Days',
                selected: _dateFilter == ForecastDateFilter.next7Days,
                onSelected: () => setState(() => _dateFilter = ForecastDateFilter.next7Days),
                isDark: isDark,
                primary: primary,
                border: border,
              ),
              const SizedBox(width: 8),
              _buildDateFilterChip(
                label: _customDate != null
                    ? '${_customDate!.day}/${_customDate!.month}/${_customDate!.year}'
                    : (state.isTamil ? 'தேதியைத் தேர்ந்தெடுக்க 📅' : 'Custom Date 📅'),
                selected: _dateFilter == ForecastDateFilter.custom,
                onSelected: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _customDate ?? now.add(const Duration(days: 3)),
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 30)),
                  );
                  if (picked != null) {
                    setState(() {
                      _customDate = picked;
                      _dateFilter = ForecastDateFilter.custom;
                    });
                  }
                },
                isDark: isDark,
                primary: primary,
                border: border,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
    required bool isDark,
    required Color primary,
    required Color border,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          color: selected
              ? Colors.white
              : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
        ),
      ),
      selected: selected,
      selectedColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
      backgroundColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightSecondarySurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? primary : border,
        ),
      ),
      onSelected: (_) => onSelected(),
    );
  }

  // ============================================================
  // CURRENT DEMAND & KPI CARD
  // ============================================================
  Widget _buildCurrentDemandCard(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    final focusDay = forecast.getDayForFilter(_dateFilter, customDate: _customDate);

    String horizonSubtitle;
    switch (_dateFilter) {
      case ForecastDateFilter.today:
        horizonSubtitle = state.isTamil ? 'இன்றைய நேரடி மண்டி தேவை & விலை' : 'Today\'s Spot Demand & Hub Realization';
        break;
      case ForecastDateFilter.tomorrow:
        horizonSubtitle = state.isTamil ? 'நாளைய எதிர்பார்க்கப்படும் தேவை' : 'Tomorrow\'s Projected Intake Outlook';
        break;
      case ForecastDateFilter.next7Days:
        horizonSubtitle = state.isTamil ? '7-நாள் ஒட்டுமொத்த தேவை கண்ணோட்டம்' : '7-Day Regional Demand Outlook';
        break;
      case ForecastDateFilter.custom:
        horizonSubtitle = '${focusDay.dayLabel} (${focusDay.formattedDate}) Projected Realization';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.isTamil ? forecast.cropNameTa : forecast.cropName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    horizonSubtitle,
                    style: TextStyle(fontSize: 12, color: textMuted),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified, size: 14, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(
                      '${forecast.aiConfidence.toInt()}% Confidence',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildKpiItem(
                'Demand (${focusDay.dayLabel})',
                focusDay.demandLevel,
                Icons.whatshot,
                Colors.orange.shade700,
                isDark,
                subvalue: 'Score ${focusDay.demandScore.toInt()}/100',
              ),
              _buildKpiItem(
                'Price (${focusDay.dayLabel})',
                '₹${focusDay.projectedPrice.toStringAsFixed(0)}/kg',
                Icons.currency_rupee,
                isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
                isDark,
                subvalue: 'Hub Direct Rate',
              ),
              _buildKpiItem(
                '7-Day Peak Window',
                forecast.peakDayLabel,
                Icons.calendar_month,
                AppTheme.primaryColor,
                isDark,
                subvalue: 'Score ${forecast.peakScore.toInt()}/100',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiItem(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark, {
    String? subvalue,
  }) {
    return Column(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        if (subvalue != null)
          Text(
            subvalue,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 7-DAY DEMAND GRAPH
  // ============================================================
  Widget _buildDemandGraphCard(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '7-Day Demand Score Curve',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    'Predicted score index (0–100)',
                    style: TextStyle(fontSize: 11, color: textMuted),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkPrimaryGreen.withValues(alpha: 0.4) : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primary),
                ),
                child: Text(
                  'Peak: ${forecast.peakDayLabel} (${forecast.peakScore.toInt()}/100)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: DemandGraphPainter(
                days: forecast.forecastDays,
                peakDate: forecast.peakDate,
                isDark: isDark,
                lineColor: isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: forecast.forecastDays.map((d) {
              final isPeak = d.date.day == forecast.peakDate.day;
              return Text(
                d.dayLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isPeak ? FontWeight.bold : FontWeight.normal,
                  color: isPeak ? (isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary) : textMuted,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 7-DAY FORECAST DAILY TIMELINE
  // ============================================================
  Widget _buildDailyTimeline(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    final focusDay = forecast.getDayForFilter(_dateFilter, customDate: _customDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              state.isTamil ? '7-நாள் தினசரி தேவை நிலை' : 'Day-by-Day Forecast Details',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            Text(
              state.isTamil ? 'தேதியைத் தட்டவும்' : 'Tap any day to focus',
              style: TextStyle(fontSize: 11, color: textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: forecast.forecastDays.length,
            separatorBuilder: (_, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final d = forecast.forecastDays[index];
              final isPeak = d.date.day == forecast.peakDate.day;
              final isSelected = d.date.day == focusDay.date.day;

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    if (index == 0) {
                      _dateFilter = ForecastDateFilter.today;
                    } else if (index == 1) {
                      _dateFilter = ForecastDateFilter.tomorrow;
                    } else {
                      _dateFilter = ForecastDateFilter.custom;
                      _customDate = d.date;
                    }
                  });
                },
                child: Container(
                  width: 118,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? AppTheme.darkPrimaryGreen.withAlpha(80) : Colors.green.shade100)
                        : (isPeak
                            ? (isDark ? AppTheme.darkPrimaryGreen.withAlpha(40) : Colors.green.shade50)
                            : (isDark ? AppTheme.darkSecondarySurface : AppTheme.lightSecondarySurface)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? (isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary)
                          : (isPeak ? primary : border),
                      width: isSelected ? 2.0 : (isPeak ? 1.5 : 0.8),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            d.dayLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? (isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary)
                                  : textPrimary,
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            )
                          else if (isPeak)
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                        ],
                      ),
                      Text(
                        d.formattedDate,
                        style: TextStyle(fontSize: 10, color: textMuted),
                      ),
                      Text(
                        d.demandLevel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: d.demandLevel == 'VERY HIGH'
                              ? Colors.purple
                              : (d.demandLevel == 'HIGH' ? Colors.green.shade700 : Colors.orange.shade700),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '₹${d.projectedPrice.toStringAsFixed(0)}/kg',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            '${d.demandScore.toInt()} pt',
                            style: TextStyle(fontSize: 10, color: textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // AI INSIGHT & ADVISORY CARD
  // ============================================================
  Widget _buildAiInsightCard(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : Colors.green.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: isDark ? AppTheme.darkLightGreenAccent : Colors.green.shade800),
              const SizedBox(width: 8),
              Text(
                'AI Demand Interpretation & Action',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkLightGreenAccent : Colors.green.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            forecast.insightText,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCardSurface : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : Colors.green.shade100,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.tips_and_updates, size: 16, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    forecast.actionAdvice,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.darkTextPrimary : Colors.green.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MULTI-CROP COMPARATIVE GRAPH
  // ============================================================
  Widget _buildComparativeGraphCard(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    final colors = [
      Colors.green,
      Colors.orange,
      Colors.blue,
      Colors.purple,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '7-Day Multi-Crop Comparison',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                'Comparative Curves',
                style: TextStyle(fontSize: 11, color: textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(
              painter: AlternativeComparisonPainter(
                selectedCropName: forecast.cropName,
                selectedScores: forecast.forecastDays.map((d) => d.demandScore).toList(),
                alternatives: forecast.alternatives,
                colors: colors,
                isDark: isDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegendItem(forecast.cropName, colors[0]),
              ...List.generate(forecast.alternatives.length, (i) {
                return _buildLegendItem(forecast.alternatives[i].cropName, colors[(i + 1) % colors.length]);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String name, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ============================================================
  // BEST ALTERNATIVE HIGHLIGHT CARD
  // ============================================================
  Widget _buildBestAlternativeCard(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    final best = forecast.bestAlternative;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1B3B24), const Color(0xFF182D20)]
              : [const Color(0xFFE8F5E9), const Color(0xFFF1F8E9)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkLightGreenAccent.withValues(alpha: 0.5) : Colors.green.shade400,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'RECOMMENDED ALTERNATIVE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: isDark ? AppTheme.darkLightGreenAccent : Colors.green.shade900,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${best.recommendationScore.toInt()}% Match',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            state.isTamil ? best.cropNameTa : best.cropName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          Text(
            'Demand: ${best.demandLevel} • Trend: ${best.trend} • Rate: ₹${best.indicativePrice.toStringAsFixed(0)}/kg',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextMuted : Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 10),
          _buildCheckBullet('High projected 7-day buyer demand', textPrimary),
          _buildCheckBullet('Sustained upward price trend across regional mandis', textPrimary),
          _buildCheckBullet(best.keyAdvantage, textPrimary),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                setState(() {
                  _selectedCrop = best.cropName;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Switched forecast to ${best.cropName}')),
                );
              },
              child: Text('View Forecast for ${best.cropName}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckBullet(String text, Color textPrimary) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 15, color: Colors.green),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // AI ALTERNATIVES LIST
  // ============================================================
  Widget _buildAlternativesList(
    DemandForecastResult forecast,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
    Color cardBg,
  ) {
    // Filter out the currently selected crop and remove duplicates
    final seen = <String>{};
    final uniqueAlts = forecast.alternatives.where((alt) {
      final nameLower = alt.cropName.toLowerCase();
      if (nameLower == _selectedCrop.toLowerCase()) return false;
      return seen.add(nameLower);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          state.isTamil ? 'அண்டை மண்டல அதிக தேவை பயிர்கள்' : 'Other Regional High-Demand Crops',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ...uniqueAlts.map((alt) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                setState(() {
                  _selectedCrop = alt.cropName;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Switched demand forecast to ${alt.cropName}')),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CropImageWidget(cropName: alt.cropName, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                state.isTamil ? alt.cropNameTa : alt.cropName,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                '₹${alt.indicativePrice.toStringAsFixed(0)}/kg',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Demand: ${alt.demandLevel} • Trend: ${alt.trend}',
                            style: TextStyle(fontSize: 12, color: textMuted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            alt.keyAdvantage,
                            style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedCrop = alt.cropName;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing forecast for ${alt.cropName}')),
                        );
                      },
                      child: const Text('View', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ============================================================
// SINGLE CROP DEMAND GRAPH PAINTER
// ============================================================
class DemandGraphPainter extends CustomPainter {
  final List<DemandForecastDay> days;
  final DateTime peakDate;
  final bool isDark;
  final Color lineColor;

  DemandGraphPainter({
    required this.days,
    required this.peakDate,
    required this.isDark,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;

    final gridPaint = Paint()
      ..color = isDark ? Colors.white12 : Colors.black12
      ..strokeWidth = 1;

    // Draw horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    final fillPath = Path();

    const minScore = 50.0;
    const maxScore = 100.0;
    final range = maxScore - minScore;

    final stepX = size.width / (days.length - 1);

    Offset? peakOffset;

    for (int i = 0; i < days.length; i++) {
      final x = i * stepX;
      final normalized = ((days[i].demandScore - minScore) / range).clamp(0.0, 1.0);
      final y = size.height - (normalized * (size.height - 24)) - 12;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      if (days[i].date.day == peakDate.day) {
        peakOffset = Offset(x, y);
      }

      if (i == days.length - 1) {
        fillPath.lineTo(x, size.height);
        fillPath.close();
      }
    }

    // Gradient fill
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.35),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Line
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Points
    final pointPaint = Paint()
      ..color = isDark ? Colors.white : Colors.black87
      ..style = PaintingStyle.fill;

    for (int i = 0; i < days.length; i++) {
      final x = i * stepX;
      final normalized = ((days[i].demandScore - minScore) / range).clamp(0.0, 1.0);
      final y = size.height - (normalized * (size.height - 24)) - 12;
      canvas.drawCircle(Offset(x, y), 3.5, pointPaint);
    }

    // Highlight Peak Day
    if (peakOffset != null) {
      final peakOuter = Paint()
        ..color = Colors.amber.withValues(alpha: 0.4)
        ..style = PaintingStyle.fill;
      final peakInner = Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.fill;

      canvas.drawCircle(peakOffset, 9, peakOuter);
      canvas.drawCircle(peakOffset, 5, peakInner);
    }
  }

  @override
  bool shouldRepaint(covariant DemandGraphPainter oldDelegate) => true;
}

// ============================================================
// MULTI-CROP COMPARISON PAINTER
// ============================================================
class AlternativeComparisonPainter extends CustomPainter {
  final String selectedCropName;
  final List<double> selectedScores;
  final List<CropAlternativeDemand> alternatives;
  final List<Color> colors;
  final bool isDark;

  AlternativeComparisonPainter({
    required this.selectedCropName,
    required this.selectedScores,
    required this.alternatives,
    required this.colors,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDark ? Colors.white12 : Colors.black12
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const minScore = 50.0;
    const maxScore = 100.0;
    final range = maxScore - minScore;

    // Draw selected crop
    _drawLine(canvas, size, selectedScores, colors[0], 3.5, minScore, range);

    // Draw alternatives
    for (int i = 0; i < alternatives.length; i++) {
      final color = colors[(i + 1) % colors.length];
      _drawLine(canvas, size, alternatives[i].sevenDayScores, color, 2.0, minScore, range);
    }
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> scores,
    Color color,
    double strokeWidth,
    double minScore,
    double range,
  ) {
    if (scores.isEmpty) return;

    final stepX = size.width / (scores.length - 1);
    final path = Path();

    for (int i = 0; i < scores.length; i++) {
      final x = i * stepX;
      final normalized = ((scores[i] - minScore) / range).clamp(0.0, 1.0);
      final y = size.height - (normalized * (size.height - 20)) - 10;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant AlternativeComparisonPainter oldDelegate) => true;
}
