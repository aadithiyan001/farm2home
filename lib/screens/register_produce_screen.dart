import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../models/tamil_nadu_districts.dart';
import '../services/device_permission_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import 'review_produce_screen.dart';

// ============================================================
// REGISTER PRODUCE SCREEN — Farm2Home
// Matches Screenshot 5: Stepper (Details -> Photos -> Review),
// Robust crop selection (no Dropdown assertion crashes),
// Real photo upload with Camera / Gallery permissions,
// Location & APMC reference pricing.
// ============================================================

class ProduceCropItem {
  final String id;
  final String nameEn;
  final String nameTa;
  final double referencePrice;

  const ProduceCropItem({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.referencePrice,
  });
}

class RegisterProduceScreen extends StatefulWidget {
  final ProduceRegistration? initialRegistration;

  const RegisterProduceScreen({
    super.key,
    this.initialRegistration,
  });

  @override
  State<RegisterProduceScreen> createState() => _RegisterProduceScreenState();
}

class _RegisterProduceScreenState extends State<RegisterProduceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Canonical list of registration crops — guaranteed unique IDs & values
  static const List<ProduceCropItem> kAvailableCrops = [
    ProduceCropItem(id: 'Tomato', nameEn: 'Tomato', nameTa: 'தக்காளி', referencePrice: 46.0),
    ProduceCropItem(id: 'Onion', nameEn: 'Onion', nameTa: 'வெங்காயம்', referencePrice: 35.0),
    ProduceCropItem(id: 'Chilli', nameEn: 'Chilli', nameTa: 'மிளகாய்', referencePrice: 60.0),
    ProduceCropItem(id: 'Brinjal', nameEn: 'Brinjal', nameTa: 'கத்தரிக்காய்', referencePrice: 28.0),
    ProduceCropItem(id: 'Coconut', nameEn: 'Coconut', nameTa: 'தேங்காய்', referencePrice: 25.0),
    ProduceCropItem(id: 'Paddy', nameEn: 'Paddy / Rice', nameTa: 'நெல்', referencePrice: 24.0),
    ProduceCropItem(id: 'Turmeric', nameEn: 'Turmeric', nameTa: 'மஞ்சள்', referencePrice: 120.0),
    ProduceCropItem(id: 'Banana', nameEn: 'Banana', nameTa: 'வாழைப்பழம்', referencePrice: 35.0),
    ProduceCropItem(id: 'Potato', nameEn: 'Potato', nameTa: 'உருளைக்கிழங்கு', referencePrice: 30.0),
    ProduceCropItem(id: 'Groundnut', nameEn: 'Groundnut', nameTa: 'நிலக்கடலை', referencePrice: 65.0),
    ProduceCropItem(id: 'Sugarcane', nameEn: 'Sugarcane', nameTa: 'கரும்பு', referencePrice: 38.0),
    ProduceCropItem(id: 'Drumstick', nameEn: 'Drumstick', nameTa: 'முருங்கை', referencePrice: 45.0),
    ProduceCropItem(id: 'Carrot', nameEn: 'Carrot', nameTa: 'கேரட்', referencePrice: 42.0),
    ProduceCropItem(id: 'Okra', nameEn: 'Okra (Lady Finger)', nameTa: 'வெண்டைக்காய்', referencePrice: 32.0),
    ProduceCropItem(id: 'Cabbage', nameEn: 'Cabbage', nameTa: 'முட்டைக்கோஸ்', referencePrice: 22.0),
    ProduceCropItem(id: 'Maize', nameEn: 'Maize', nameTa: 'மக்காச்சோளம்', referencePrice: 22.0),
    ProduceCropItem(id: 'Cotton', nameEn: 'Cotton', nameTa: 'பருத்தி', referencePrice: 72.0),
  ];

  late String _farmerName;
  late String _selectedCropId;
  late double _quantityKg;
  late String _selectedDistrict;
  late double _expectedPrice;
  late DateTime _harvestDate;
  late String _qualityGrade;
  String? _customPhotoPath;

  final List<String> _quickSelectCrops = const [
    'Tomato',
    'Onion',
    'Chilli',
    'Brinjal',
    'Coconut',
  ];

  final List<String> _qualityOptions = const [
    'Grade A (Premium Mandi Quality)',
    'Grade B (Standard Commercial)',
    'Organic Certified (100% இயற்கை)',
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialRegistration;
    _farmerName = init?.farmerName ?? 'Murugan Velu';

    // Normalize initial crop to guaranteed existing item
    final initialCrop = init?.crop ?? 'Tomato';
    final matched = kAvailableCrops.firstWhere(
      (c) =>
          c.id.toLowerCase() == initialCrop.toLowerCase() ||
          c.nameEn.toLowerCase().contains(initialCrop.toLowerCase()),
      orElse: () => kAvailableCrops[0],
    );
    _selectedCropId = matched.id;

    _quantityKg = init?.quantityKg ?? 500.0;
    _selectedDistrict = init?.location ?? 'Erode';
    _harvestDate = DateTime.now();
    _qualityGrade = init?.qualityGrade ?? 'Grade A (Premium Mandi Quality)';
    _expectedPrice = matched.referencePrice;
  }

  void _onCropSelected(String cropId) {
    final matched = kAvailableCrops.firstWhere(
      (c) => c.id == cropId,
      orElse: () => kAvailableCrops[0],
    );
    setState(() {
      _selectedCropId = matched.id;
      _expectedPrice = matched.referencePrice;
    });
  }

  Future<void> _handlePhotoUpload(bool isCamera) async {
    final file = isCamera
        ? await DevicePermissionService.capturePhoto(context)
        : await DevicePermissionService.pickImageFromGallery(context);

    if (file == null || !mounted) return;

    setState(() {
      _customPhotoPath = file.path;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCamera
            ? 'Produce photo captured via Camera!'
            : 'Produce photo selected from Gallery!'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  Future<void> _handleUseMyLocation() async {
    final pos = await DevicePermissionService.getCurrentPosition(context);
    if (!mounted) return;
    if (pos != null) {
      // Find closest district from Tamil Nadu districts
      final districtCoords = <String, List<double>>{
        'Erode': [11.3410, 77.7172],
        'Coimbatore': [11.0168, 76.9558],
        'Tiruppur': [11.1085, 77.3411],
        'Salem': [11.6643, 78.1460],
        'Namakkal': [11.2197, 78.1678],
        'Karur': [10.9601, 78.0766],
        'Tiruchirappalli': [10.7905, 78.7048],
        'Thanjavur': [10.7870, 79.1378],
        'Madurai': [9.9252, 78.1198],
        'Dindigul': [10.3673, 77.9803],
        'Chennai': [13.0827, 80.2707],
        'Vellore': [12.9165, 79.1325],
        'Tirunelveli': [8.7139, 77.7567],
        'Cuddalore': [11.7480, 79.7680],
        'Krishnagiri': [12.5186, 78.2137],
        'Nagapattinam': [10.7672, 79.8449],
      };

      String closest = 'Erode';
      double minD = double.infinity;
      for (final entry in districtCoords.entries) {
        final d = DevicePermissionService.calculateDistanceKm(
          userLat: pos.latitude,
          userLon: pos.longitude,
          targetLat: entry.value[0],
          targetLon: entry.value[1],
        );
        if (d != null && d < minD) {
          minD = d;
          closest = entry.key;
        }
      }

      setState(() {
        _selectedDistrict = closest;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('GPS Location: ${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)} • $closest region'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  void _onContinue(FarmFlowState state) {
    if (!_formKey.currentState!.validate()) return;

    final registration = ProduceRegistration(
      farmerName: _farmerName.trim(),
      crop: _selectedCropId,
      quantityKg: _quantityKg,
      location: _selectedDistrict,
      readyStatus: 'Harvested & Ready for Transport',
      harvestTime: '${_harvestDate.day}/${_harvestDate.month}/${_harvestDate.year}',
      qualityGrade: _qualityGrade,
    );

    state.setCurrentProduce(registration);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReviewProduceScreen(
          registration: registration,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final currentCrop = kAvailableCrops.firstWhere(
      (c) => c.id == _selectedCropId,
      orElse: () => kAvailableCrops[0],
    );

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'விளைபொருள் பதிவு' : 'Add Farm Produce',
            subtitle: 'List your produce to reach more buyers',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  // ==================================================
                  // 1. STEPPER (1 Details • 2 Photos • 3 Review)
                  // ==================================================
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStepPill(step: '1', label: 'Details', isActive: true),
                        _buildStepLine(),
                        _buildStepPill(step: '2', label: 'Photos', isActive: false),
                        _buildStepLine(),
                        _buildStepPill(step: '3', label: 'Review', isActive: false),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ==================================================
                  // 2. CROP SELECTOR (Dropdown + Visual Pills)
                  // ==================================================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'பயிரைத் தேர்வு செய்யவும்' : 'Select Crop',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 12),

                        // Dropdown with guaranteed unique value matching
                        DropdownButtonFormField<String>(
                          key: ValueKey(_selectedCropId),
                          initialValue: _selectedCropId,
                          isExpanded: true,
                          selectedItemBuilder: (context) {
                            return kAvailableCrops.map((c) {
                              return Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: CropImageWidget(
                                      cropName: c.id,
                                      size: 26,
                                      borderRadius: 6,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      state.isTamil ? '${c.nameTa} (${c.nameEn})' : '${c.nameEn} (${c.nameTa})',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              );
                            }).toList();
                          },
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'பயிர்' : 'Produce Crop',
                            prefixIcon: const Icon(Icons.eco_rounded, size: 20, color: Color(0xFF1B4D2E)),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: kAvailableCrops.map((c) {
                            return DropdownMenuItem<String>(
                              value: c.id,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: CropImageWidget(
                                      cropName: c.id,
                                      size: 26,
                                      borderRadius: 6,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    state.isTamil ? '${c.nameTa} (${c.nameEn})' : '${c.nameEn} (${c.nameTa})',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) _onCropSelected(val);
                          },
                        ),

                        const SizedBox(height: 14),

                        // Quick Selection Chips with round crop thumbnails
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: _quickSelectCrops.map((cropName) {
                              final isSelected = _selectedCropId == cropName;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: InkWell(
                                  onTap: () => _onCropSelected(cropName),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF1B4D2E)
                                          : (isDark ? AppTheme.darkCardSurface : const Color(0xFFF0E7DD)),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected ? const Color(0xFF1B4D2E) : border,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: CropImageWidget(
                                            cropName: cropName,
                                            size: 20,
                                            borderRadius: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          cropName,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                            color: isSelected ? Colors.white : textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // 3. UPLOAD REAL PHOTOS (Authentic Photo Required)
                  // ==================================================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                state.isTamil ? 'உண்மையான புகைப்படங்கள்' : 'Upload Real Photos',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Authentic Photo Required',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            // Reference / Uploaded crop photo preview
                            Expanded(
                              flex: 3,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CropImageWidget(
                                  cropName: _selectedCropId,
                                  imageUrl: _customPhotoPath,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  borderRadius: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Action buttons: Take Photo & Gallery
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _handlePhotoUpload(true),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      side: BorderSide(color: border),
                                    ),
                                    icon: const Icon(Icons.camera_alt, size: 16, color: Color(0xFF1B4D2E)),
                                    label: Text(
                                      state.isTamil ? 'கேமரா (Take Photo)' : 'Take Photo',
                                      style: TextStyle(fontSize: 12, color: textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: () => _handlePhotoUpload(false),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      side: BorderSide(color: border),
                                    ),
                                    icon: const Icon(Icons.photo_library, size: 16, color: Color(0xFF1B4D2E)),
                                    label: Text(
                                      state.isTamil ? 'கேலரி (Gallery)' : 'Gallery',
                                      style: TextStyle(fontSize: 12, color: textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // 4. QUANTITY & TARGET PRICE
                  // ==================================================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'அளவு & எதிர்பார்க்கும் விலை' : 'Quantity & Target Price',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: _quantityKg.toStringAsFixed(0),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: state.isTamil ? 'அளவு (கிலோ)' : 'Quantity (kg)',
                                  prefixIcon: const Icon(Icons.scale_outlined, size: 18),
                                  isDense: true,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onChanged: (val) {
                                  final num = double.tryParse(val);
                                  if (num != null) _quantityKg = num;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                initialValue: _expectedPrice.toStringAsFixed(0),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: state.isTamil ? 'விலை (₹/கிலோ)' : 'Expected Price (₹/kg)',
                                  prefixIcon: const Icon(Icons.currency_rupee, size: 18),
                                  isDense: true,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onChanged: (val) {
                                  final num = double.tryParse(val);
                                  if (num != null) _expectedPrice = num;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Current APMC reference: ₹${currentCrop.referencePrice.toStringAsFixed(0)}/kg',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D32), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // 5. LOCATION & HARVEST DATE
                  // ==================================================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                state.isTamil ? 'அமைவிடம் & அறுவடை தேதி' : 'Location & Harvest Date',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: _handleUseMyLocation,
                              icon: const Icon(Icons.my_location, size: 14, color: Color(0xFF1B4D2E)),
                              label: const Text(
                                'Use My Location',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                backgroundColor: const Color(0xFFE8F5E9),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Tamil Nadu District Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDistrict,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'மாவட்டம்' : 'Tamil Nadu District',
                            prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: TamilNaduDistricts.all.map((d) {
                            return DropdownMenuItem(
                              value: d.nameEn,
                              child: Text(state.isTamil ? '${d.nameTa} (${d.nameEn})' : d.nameEn),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedDistrict = val);
                          },
                        ),

                        const SizedBox(height: 12),

                        // Harvest Date Picker
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _harvestDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 7)),
                              lastDate: DateTime.now().add(const Duration(days: 21)),
                            );
                            if (picked != null) setState(() => _harvestDate = picked);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: state.isTamil ? 'அறுவடை தேதி' : 'Harvest Date',
                              prefixIcon: const Icon(Icons.calendar_today, size: 18),
                              isDense: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              '${_harvestDate.day}/${_harvestDate.month}/${_harvestDate.year}',
                              style: TextStyle(fontSize: 14, color: textPrimary),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Quality Grade Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: _qualityGrade,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'விளைபொருள் தரம்' : 'Quality Grade',
                            prefixIcon: const Icon(Icons.verified_outlined, size: 18),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: _qualityOptions.map((q) {
                            return DropdownMenuItem(value: q, child: Text(q, style: const TextStyle(fontSize: 13)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _qualityGrade = val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // 6. CONTINUE BUTTON
                  // ==================================================
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B4D2E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _onContinue(state),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.isTamil ? 'தொடர்க' : 'Continue',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildStepPill({
    required String step,
    required String label,
    required bool isActive,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF1B4D2E) : Colors.grey.shade400,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? const Color(0xFF1B4D2E) : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  static Widget _buildStepLine() {
    return Container(
      width: 28,
      height: 1.5,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: Colors.grey.shade300,
    );
  }
}
