import 'package:flutter/material.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import 'crop_details_screen.dart';

// ============================================================
// SELECT CROP SCREEN — Screen 3 in Reference Design
// Features:
// - 3x4 grid of 12 primary crops:
//   1. Paddy / நெல்
//   2. Sugarcane / கரும்பு
//   3. Turmeric / மஞ்சள்
//   4. Tomato / தக்காளி
//   5. Onion / வெங்காயம்
//   6. Groundnut / நிலக்கடலை
//   7. Banana / வாழை
//   8. Coconut / தேங்காய்
//   9. Chilli / மிளகாய்
//   10. Brinjal / கத்தரிக்காய்
//   11. Okra / வெண்டைக்காய்
//   12. Potato / உருளைக்கிழங்கு
// - Real photography only (CropImageWidget)
// - Bilingual English + Tamil labels
// - Live Mandi Benchmark price tag
// - Interactive search and category filter chips
// - Return selected crop or open Crop Details
// ============================================================

class SelectCropScreen extends StatefulWidget {
  final bool returnOnSelect;

  const SelectCropScreen({
    super.key,
    this.returnOnSelect = false,
  });

  @override
  State<SelectCropScreen> createState() => _SelectCropScreenState();
}

class _SelectCropScreenState extends State<SelectCropScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Vegetables',
    'Grains & Cereals',
    'Spices & Plantation',
    'Oilseeds',
    'Fruits',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CropPhotoEntry> get _filteredCrops {
    final list = RealCropRepository.screen3TwelveCrops;
    return list.where((crop) {
      if (_selectedCategory != 'All') {
        if (_selectedCategory == 'Vegetables' && crop.category != 'Vegetables') return false;
        if (_selectedCategory == 'Grains & Cereals' && crop.category != 'Grains & Cereals') return false;
        if (_selectedCategory == 'Spices & Plantation' && crop.category != 'Spices & Plantation') return false;
        if (_selectedCategory == 'Oilseeds' && crop.category != 'Oilseeds') return false;
        if (_selectedCategory == 'Fruits' && crop.category != 'Fruits') return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final name = crop.cropName.toLowerCase();
        final local = crop.localName.toLowerCase();
        return name.contains(q) || local.contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final crops = _filteredCrops;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            Farm2HomeHeader(
              title: state.isTamil ? 'பயிர் தேர்வு' : 'Select Crop',
              subtitle: '12 Benchmark Tamil Nadu Crops',
              onBack: () => Navigator.of(context).maybePop(),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border, width: 0.8),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: state.isTamil ? 'பயிர் பெயரை ஆங்கிலம் அல்லது தமிழில் தேடுங்கள்...' : 'Search crop by English or Tamil name...',
                    hintStyle: TextStyle(fontSize: 12, color: textMuted),
                    prefixIcon: Icon(Icons.search, size: 20, color: primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            // Category Filter Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = cat),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF1B4D2E) : (isDark ? AppTheme.darkCardSurface : Colors.white),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF1B4D2E) : border,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            // 3x4 Grid of 12 Crops
            Expanded(
              child: crops.isEmpty
                  ? Center(
                      child: Text(
                        state.isTamil ? 'பயிர்கள் எதுவும் காணப்படவில்லை' : 'No crops found matching search',
                        style: TextStyle(color: textMuted, fontSize: 13),
                      ),
                    )
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: crops.length,
                      itemBuilder: (ctx, idx) {
                        final crop = crops[idx];
                        return _buildCropCard(context, state, crop, isDark, primary, cardBg, textPrimary, textMuted, border);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCropCard(
    BuildContext context,
    FarmFlowState state,
    CropPhotoEntry crop,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return InkWell(
      onTap: () {
        if (widget.returnOnSelect) {
          Navigator.pop(context, crop);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CropDetailsScreen(cropName: crop.cropName),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 0.8),
          boxShadow: isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Authentic Crop Photo
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
              child: SizedBox(
                width: double.infinity,
                height: 82,
                child: CropImageWidget(
                  cropName: crop.cropName,
                  borderRadius: 0,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Crop Details
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crop.cropName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    crop.localName,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '₹${crop.defaultPrice.toStringAsFixed(0)} / kg',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
