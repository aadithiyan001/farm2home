import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../services/ai_procurement_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'ai_recommendation_screen.dart';

class AiProcurementScreen extends StatefulWidget {
  final String? prefillCrop;
  final double? prefillQty;

  const AiProcurementScreen({
    super.key,
    this.prefillCrop,
    this.prefillQty,
  });

  @override
  State<AiProcurementScreen> createState() => _AiProcurementScreenState();
}

class _AiProcurementScreenState extends State<AiProcurementScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _farmerNameController;
  late final TextEditingController _cropController;
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;

  String _harvestStatus = 'Harvested & Ready for Transport';
  bool _isLoading = false;

  final List<String> _popularTamilCrops = [
    'Tomato',
    'Turmeric',
    'Banana',
    'Onion',
    'Tapioca',
    'Groundnut',
    'Paddy',
    'Dry Chilli',
    'Coconut',
  ];

  @override
  void initState() {
    super.initState();

    _farmerNameController =
        TextEditingController(text: 'Ravi Kumar');

    _cropController = TextEditingController(
      text: widget.prefillCrop ?? 'Tomato',
    );

    _quantityController = TextEditingController(
      text: widget.prefillQty != null
          ? widget.prefillQty!.toStringAsFixed(0)
          : '850',
    );

    _locationController =
        TextEditingController(text: 'Erode');
  }

  @override
  void dispose() {
    _farmerNameController.dispose();
    _cropController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _runAiRecommendation() async {
    if (!_formKey.currentState!.validate()) return;

    final qty =
        double.tryParse(_quantityController.text.trim()) ?? 850.0;

    final registration = ProduceRegistration(
      farmerName: _farmerNameController.text.trim(),
      crop: _cropController.text.trim(),
      quantityKg: qty,
      location: _locationController.text.trim(),
      readyStatus: _harvestStatus,
    );

    setState(() {
      _isLoading = true;
    });

    try {
      final recommendation =
      await AiProcurementService.computeRecommendation(
        registration,
      );

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AiRecommendationScreen(
            registration: registration,
            recommendation: recommendation,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primaryColor = isDark
        ? AppTheme.darkPrimaryGreen
        : AppTheme.lightPrimary;

    final accentColor = isDark
        ? AppTheme.darkLightGreenAccent
        : AppTheme.lightPrimary;

    final textPrimary = isDark
        ? AppTheme.darkTextPrimary
        : AppTheme.lightTextPrimary;

    final surfaceColor = isDark
        ? AppTheme.darkSecondarySurface
        : AppTheme.lightSecondarySurface;

    final borderColor = isDark
        ? AppTheme.darkBorder
        : AppTheme.lightBorder;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 14.0,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWhatWhereWhenBanner(
              state,
              isDark,
            ),

            const SizedBox(height: 18),

            // FARMER DETAILS
            _buildSectionTitle(
              Icons.person,
              state.tr('farmerDetails'),
              isDark,
            ),

            const SizedBox(height: 10),

            TextFormField(
              controller: _farmerNameController,
              style: TextStyle(
                color: textPrimary,
              ),
              cursorColor: accentColor,
              decoration: InputDecoration(
                labelText: state.tr('farmerNameLabel'),
                labelStyle: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                floatingLabelStyle: TextStyle(
                  color: accentColor,
                ),
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              validator: (v) =>
              v == null || v.trim().isEmpty
                  ? 'Enter farmer name'
                  : null,
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _locationController,
              style: TextStyle(
                color: textPrimary,
              ),
              cursorColor: accentColor,
              decoration: InputDecoration(
                labelText: state.tr('locationLabel'),
                labelStyle: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                floatingLabelStyle: TextStyle(
                  color: accentColor,
                ),
                prefixIcon: Icon(
                  Icons.location_on_outlined,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              validator: (v) =>
              v == null || v.trim().isEmpty
                  ? 'Enter farm location'
                  : null,
            ),

            const SizedBox(height: 20),

            // CROP DETAILS
            _buildSectionTitle(
              Icons.eco,
              state.tr('cropDetails'),
              isDark,
            ),

            const SizedBox(height: 10),

            TextFormField(
              controller: _cropController,
              style: TextStyle(
                color: textPrimary,
              ),
              cursorColor: accentColor,
              decoration: InputDecoration(
                labelText: state.tr('cropLabel'),
                labelStyle: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                floatingLabelStyle: TextStyle(
                  color: accentColor,
                ),
                prefixIcon: Icon(
                  Icons.grass,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                suffixIcon: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                  ),
                  color: surfaceColor,
                  onSelected: (val) {
                    setState(() {
                      _cropController.text = val;
                    });
                  },
                  itemBuilder: (ctx) {
                    return MasterCropCatalogue.allCrops
                        .take(20)
                        .map((crop) {
                      return PopupMenuItem<String>(
                        value: crop.nameEn,
                        child: Text(
                          state.isTamil
                              ? '${crop.nameTa} (${crop.nameEn})'
                              : '${crop.nameEn} (${crop.nameTa})',
                          style: TextStyle(
                            color: textPrimary,
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              validator: (v) =>
              v == null || v.trim().isEmpty
                  ? state.tr('validCropError')
                  : null,
            ),

            const SizedBox(height: 8),

            // QUICK CROP SELECTION
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _popularTamilCrops.map((cropName) {
                final crop =
                MasterCropCatalogue.findByName(cropName);

                final isSelected =
                    _cropController.text.toLowerCase() ==
                        cropName.toLowerCase();

                return ChoiceChip(
                  label: Text(
                    state.isTamil
                        ? crop.nameTa
                        : crop.nameEn,
                  ),
                  selected: isSelected,
                  selectedColor: primaryColor,
                  backgroundColor: isDark
                      ? AppTheme.darkSecondarySurface
                      : AppTheme.lightSecondarySurface,
                  side: BorderSide(
                    color: borderColor,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : textPrimary,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _cropController.text = cropName;
                      });
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 14),

            // QUANTITY
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              style: TextStyle(
                color: textPrimary,
              ),
              cursorColor: accentColor,
              decoration: InputDecoration(
                labelText: state.tr('quantityLabel'),
                labelStyle: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                floatingLabelStyle: TextStyle(
                  color: accentColor,
                ),
                prefixIcon: Icon(
                  Icons.scale_outlined,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                suffixText: 'kg',
                suffixStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return state.tr('validQuantityError');
                }

                final n = double.tryParse(v);

                if (n == null || n <= 0) {
                  return state.tr('validQuantityError');
                }

                return null;
              },
            ),

            const SizedBox(height: 8),

            // PRESET QUANTITIES
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [250, 500, 850, 1500].map((q) {
                  return Padding(
                    padding:
                    const EdgeInsets.only(right: 6.0),
                    child: ActionChip(
                      label: Text(
                        '$q kg',
                        style: TextStyle(
                          color: textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      backgroundColor: isDark
                          ? AppTheme.darkSecondarySurface
                          : AppTheme.lightSecondarySurface,
                      side: BorderSide(
                        color: borderColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _quantityController.text =
                              q.toString();
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // HARVEST READINESS
            _buildSectionTitle(
              Icons.access_time,
              state.tr('readyForHarvest'),
              isDark,
            ),

            const SizedBox(height: 10),

            Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                ),
              ),
              child: Column(
                children: [
                  // READY NOW
                  InkWell(
                    borderRadius:
                    const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    onTap: () {
                      setState(() {
                        _harvestStatus =
                        'Harvested & Ready for Transport';
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _harvestStatus ==
                                'Harvested & Ready for Transport'
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _harvestStatus ==
                                'Harvested & Ready for Transport'
                                ? accentColor
                                : (isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.lightTextPrimary),
                            size: 20,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              state.tr('readyNow'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Divider(
                    height: 1,
                    color: borderColor,
                  ),

                  // READY IN 2 DAYS
                  InkWell(
                    borderRadius:
                    const BorderRadius.vertical(
                      bottom: Radius.circular(14),
                    ),
                    onTap: () {
                      setState(() {
                        _harvestStatus =
                        'Harvesting in 2 Days';
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _harvestStatus ==
                                'Harvesting in 2 Days'
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _harvestStatus ==
                                'Harvesting in 2 Days'
                                ? accentColor
                                : (isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.lightTextPrimary),
                            size: 20,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              state.tr('readyIn2Days'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // AI BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                _isLoading ? null : _runAiRecommendation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  primaryColor.withAlpha(120),
                  disabledForegroundColor:
                  Colors.white70,
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                )
                    : Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      state.tr(
                        'getAiRecommendation',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatWhereWhenBanner(
      FarmFlowState state,
      bool isDark,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [
            Color(0xFF1B2A1E),
            Color(0xFF2E3D32),
          ]
              : const [
            Color(0xFF2E6B34),
            Color(0xFF1B5E20),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color:
                  Colors.white.withAlpha(40),
                  borderRadius:
                  BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 18,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  state.tr('whatWhereWhen'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            state.isTamil
                ? 'விவசாயிகளுக்கு அதிக நிகர லாபம், குறைந்த காத்திருப்பு நேரம் மற்றும் நேரடி DBT பணப்பரிமாற்றத்தை AI உறுதி செய்கிறது.'
                : 'AI analyzes regional arrivals, buyer demand & transport costs to determine the optimal centre, peak price slot, and minimal wait queue.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      IconData icon,
      String title,
      bool isDark,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: isDark
              ? AppTheme.darkLightGreenAccent
              : AppTheme.lightPrimary,
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : AppTheme.lightTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}