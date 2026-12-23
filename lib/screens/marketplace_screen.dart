import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/marketplace_listing_model.dart';
import '../models/real_crop_repository.dart';
import '../models/tamil_nadu_districts.dart';
import '../services/market_data_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/demo_mode_widgets.dart';
import 'crop_details_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedDistrictFilter;
  final Set<String> _favoriteCrops = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreateListingSheet(BuildContext context, FarmFlowState state, bool isDark) {
    String selectedCrop = 'Tomato';
    final qtyController = TextEditingController(text: '500');
    final priceController = TextEditingController(
      text: MarketDataService.findByNameOrDefault('Tomato').pricePerKg.toStringAsFixed(0),
    );
    String selectedGrade = 'Grade A';
    DateTime availableDate = DateTime.now();
    String selectedDistrict = state.selectedDistrict;
    final descriptionController = TextEditingController(text: 'Farm-fresh quality harvest from certified fields');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.isTamil ? 'விளைபொருள் விற்பனைக்கு பதிவு' : 'Post Produce Lot for Sale',
                          style: TextStyle(
                            fontSize: 18,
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
                    const SizedBox(height: 14),

                    // Crop Selection with Real Photo Thumbnail
                    Row(
                      children: [
                        CropImageWidget(cropName: selectedCrop, size: 50, borderRadius: 10),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCrop,
                            decoration: const InputDecoration(
                              labelText: 'Select Crop',
                              isDense: true,
                            ),
                            items: MasterCropCatalogue.allCrops.map((c) {
                              return DropdownMenuItem(
                                value: c.nameEn,
                                child: Text(state.isTamil ? c.nameTa : c.nameEn),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() {
                                  selectedCrop = val;
                                  priceController.text =
                                      MarketDataService.findByNameOrDefault(val).pricePerKg.toStringAsFixed(0);
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Quantity & Price
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity (kg)',
                              prefixIcon: Icon(Icons.scale, size: 18),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Offered Price (₹/kg)',
                              prefixIcon: Icon(Icons.currency_rupee, size: 18),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // District Selection (38 Tamil Nadu Districts)
                    DropdownButtonFormField<String>(
                      initialValue: selectedDistrict,
                      decoration: const InputDecoration(
                        labelText: 'Tamil Nadu District',
                        prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                        isDense: true,
                      ),
                      items: TamilNaduDistricts.all.map((d) {
                        return DropdownMenuItem(
                          value: d.nameEn,
                          child: Text(state.isTamil ? '${d.nameTa} (${d.nameEn})' : d.nameEn),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedDistrict = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Grade & Date
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedGrade,
                            decoration: const InputDecoration(
                              labelText: 'Quality Grade',
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Grade A+', child: Text('Grade A+')),
                              DropdownMenuItem(value: 'Grade A', child: Text('Grade A')),
                              DropdownMenuItem(value: 'Grade B', child: Text('Grade B')),
                            ],
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedGrade = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: availableDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 30)),
                              );
                              if (picked != null) {
                                setModalState(() => availableDate = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Available Date',
                                isDense: true,
                                suffixIcon: Icon(Icons.calendar_today, size: 16),
                              ),
                              child: Text(
                                '${availableDate.day}/${availableDate.month}/${availableDate.year}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Description
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: state.isTamil ? 'விளைபொருள் விவரம்' : 'Produce Notes',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final qty = double.tryParse(qtyController.text) ?? 500.0;
                          final price = double.tryParse(priceController.text) ?? 30.0;

                          final newListing = MarketplaceListing(
                            id: 'LST-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                            cropName: selectedCrop,
                            cropNameTa: MasterCropCatalogue.findByName(selectedCrop).nameTa,
                            quantityKg: qty,
                            pricePerKg: price,
                            qualityGrade: selectedGrade,
                            availableDate: availableDate,
                            location: '$selectedDistrict Hub Cluster',
                            farmerName: '${state.currentUser.name} (You)',
                            contactPhone: state.currentUser.phone,
                            description: descriptionController.text.trim(),
                            isFarmerListing: true,
                            createdAt: DateTime.now(),
                          );

                          state.addMarketplaceListing(newListing);
                          Navigator.pop(ctx);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                state.isTamil
                                    ? '$selectedCrop விற்பனை பட்டியல் வெற்றிகரமாக சேர்க்கப்பட்டது!'
                                    : '$selectedCrop listing published to marketplace!',
                              ),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        },
                        child: Text(
                          state.isTamil ? 'பட்டியலை வெளியிடுக' : 'Publish Produce Lot',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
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
    final primaryBtnBg = isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    // Filter crops by search query and category
    var crops = state.getFilteredCrops();

    // Apply District filter if selected
    if (_selectedDistrictFilter != null && _selectedDistrictFilter!.isNotEmpty) {
      crops = crops.where((c) =>
          c.preferredRegion.toLowerCase() == _selectedDistrictFilter!.toLowerCase()).toList();
    }

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Produce Action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr('marketplaceTitle'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.isTamil
                              ? '${crops.length} விளைபொருட்கள் கிடைக்கின்றன'
                              : '${crops.length} Tamil Nadu produce lots available',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!state.isCustomer)
                    ElevatedButton.icon(
                      onPressed: () {
                        if (state.isGuest) {
                          showGuestLoginPrompt(
                            context,
                            state,
                            actionName: state.isTamil
                                ? 'விளைபொருள் பதிவிட'
                                : 'post a produce listing',
                          );
                          return;
                        }
                        _showCreateListingSheet(context, state, isDark);
                      },
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        state.isTamil ? 'விற்க' : 'Post Lot',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBtnBg,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Search Field (Supports Tamil + English Search)
              TextField(
                controller: _searchController,
                onChanged: (val) => state.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: state.tr('searchPlaceholder'),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            state.setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border, width: 0.8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primary, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // District Filter (38 Tamil Nadu Districts)
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: primary),
                  const SizedBox(width: 6),
                  Text(
                    state.isTamil ? 'மாவட்டம்:' : 'District:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border, width: 0.8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _selectedDistrictFilter,
                          isExpanded: true,
                          hint: Text(
                            state.isTamil ? 'அனைத்து 38 மாவட்டங்கள்' : 'All 38 TN Districts',
                            style: TextStyle(fontSize: 12, color: textMuted),
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                state.isTamil ? 'அனைத்து மாவட்டங்கள்' : 'All Districts',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            ...TamilNaduDistricts.all.map((d) {
                              return DropdownMenuItem<String?>(
                                value: d.nameEn,
                                child: Text(
                                  state.isTamil ? d.nameTa : d.nameEn,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictFilter = val;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildCategoryChip(
                      label: state.tr('catAll'),
                      category: null,
                      isSelected: state.selectedCategory == null,
                      onSelected: () => state.setSelectedCategory(null),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catVegetables'),
                      category: CropCategory.vegetables,
                      isSelected: state.selectedCategory == CropCategory.vegetables,
                      onSelected: () => state.setSelectedCategory(CropCategory.vegetables),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catFruits'),
                      category: CropCategory.fruits,
                      isSelected: state.selectedCategory == CropCategory.fruits,
                      onSelected: () => state.setSelectedCategory(CropCategory.fruits),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catGrains'),
                      category: CropCategory.grains,
                      isSelected: state.selectedCategory == CropCategory.grains,
                      onSelected: () => state.setSelectedCategory(CropCategory.grains),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catPulses'),
                      category: CropCategory.pulses,
                      isSelected: state.selectedCategory == CropCategory.pulses,
                      onSelected: () => state.setSelectedCategory(CropCategory.pulses),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catOilseeds'),
                      category: CropCategory.oilseeds,
                      isSelected: state.selectedCategory == CropCategory.oilseeds,
                      onSelected: () => state.setSelectedCategory(CropCategory.oilseeds),
                      isDark: isDark,
                    ),
                    _buildCategoryChip(
                      label: state.tr('catSpices'),
                      category: CropCategory.spices,
                      isSelected: state.selectedCategory == CropCategory.spices,
                      onSelected: () => state.setSelectedCategory(CropCategory.spices),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Custom Farmer Listings (If any added)
              if (state.customListings.isNotEmpty) ...[
                _buildFarmerListingsSection(context, state, isDark, primary, textPrimary, textMuted, border),
                const SizedBox(height: 16),
              ],

              // Clean Crop Cards Grid with Real Photographs
              if (crops.isEmpty)
                _buildEmptyState(state, isDark, textMuted)
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: crops.length,
                  itemBuilder: (context, index) {
                    final crop = crops[index];
                    return _buildModernCropCard(context, crop, state, isDark, primary, textPrimary, textMuted, border);
                  },
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required CropCategory? category,
    required bool isSelected,
    required VoidCallback onSelected,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
        backgroundColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightSecondarySurface,
        labelStyle: TextStyle(
          color: isSelected
              ? Colors.white
              : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 12,
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }

  // Modern Agricultural Crop Card with Real Photography
  Widget _buildModernCropCard(
    BuildContext context,
    CropItem crop,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final photoEntry = RealCropRepository.getCropEntry(crop.nameEn);
    final isFav = _favoriteCrops.contains(crop.id);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: 0.8),
      ),
      color: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CropDetailsScreen(
                cropItem: crop,
                cropName: crop.nameEn,
                customPrice: crop.basePricePerKg,
                availableQuantity: photoEntry.defaultAvailableQuantity,
                district: crop.preferredRegion,
                farmerName: crop.farmerName,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Real Crop Photograph Banner
            Stack(
              children: [
                CropImageWidget(
                  cropName: crop.nameEn,
                  width: double.infinity,
                  height: 105,
                  borderRadius: 14,
                  fit: BoxFit.cover,
                ),
                // Favorite Button
                Positioned(
                  top: 6,
                  right: 6,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isFav) {
                          _favoriteCrops.remove(crop.id);
                        } else {
                          _favoriteCrops.add(crop.id);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.black45,
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: isFav ? Colors.redAccent : Colors.white,
                      ),
                    ),
                  ),
                ),
                // Demand Level Badge
                Positioned(
                  bottom: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xBF000000),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      crop.demandLevel,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFA0F399),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Card Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? crop.nameTa : crop.nameEn,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 11, color: primary),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                '${crop.preferredRegion}, TN',
                                style: TextStyle(fontSize: 11, color: textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Quantity & Farmer Info
                    Row(
                      children: [
                        Icon(Icons.verified, size: 12, color: primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            crop.farmerName,
                            style: TextStyle(fontSize: 10, color: textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    // Price & available quantity
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '₹${crop.basePricePerKg.toStringAsFixed(0)}/kg',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${photoEntry.defaultAvailableQuantity.toStringAsFixed(0)} kg avl',
                                style: TextStyle(fontSize: 9, color: textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_forward, size: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Farmer listings section
  Widget _buildFarmerListingsSection(
    BuildContext context,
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
        Text(
          state.isTamil ? 'உங்கள் நேரடி விற்பனை தொகுதிகள்' : 'Your Active Produce Lots',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
        ),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.customListings.length,
          itemBuilder: (context, idx) {
            final item = state.customListings[idx];

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: border, width: 0.8),
              ),
              child: ListTile(
                leading: CropImageWidget(cropName: item.cropName, size: 44, borderRadius: 10),
                title: Text(
                  '${item.cropName} • ${item.quantityKg.toStringAsFixed(0)} kg',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                ),
                subtitle: Text(
                  '₹${item.pricePerKg.toStringAsFixed(0)}/kg • ${item.location}',
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.qualityGrade,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CropDetailsScreen(
                        cropName: item.cropName,
                        customPrice: item.pricePerKg,
                        availableQuantity: item.quantityKg,
                        district: item.location,
                        farmerName: item.farmerName,
                        qualityGrade: item.qualityGrade,
                        description: item.description,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(FarmFlowState state, bool isDark, Color textMuted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48, color: textMuted),
          const SizedBox(height: 12),
          Text(
            state.tr('noCropsFound'),
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            state.isTamil
                ? 'வடிப்பான்களை மாற்றி மீண்டும் முயற்சிக்கவும்'
                : 'Try adjusting your search query or district filter',
            style: TextStyle(fontSize: 12, color: textMuted),
          ),
        ],
      ),
    );
  }
}
