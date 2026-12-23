import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/customer_demo_model.dart';
import '../models/produce_model.dart';
import '../models/real_crop_repository.dart';
import '../services/ai_procurement_service.dart';
import '../services/market_data_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/demo_mode_widgets.dart';
import 'ai_recommendation_screen.dart';
import 'slot_booking_screen.dart';
import 'farmer_public_profile_screen.dart';

class CropDetailsScreen extends StatefulWidget {
  final CropItem? cropItem;
  final String? cropName;
  final double? customPrice;
  final double? availableQuantity;
  final String? district;
  final String? farmerName;
  final bool isVerified;
  final String? customImageUrl;
  final String? harvestDateStr;
  final String? qualityGrade;
  final String? description;

  const CropDetailsScreen({
    super.key,
    this.cropItem,
    this.cropName,
    this.customPrice,
    this.availableQuantity,
    this.district,
    this.farmerName,
    this.isVerified = true,
    this.customImageUrl,
    this.harvestDateStr,
    this.qualityGrade,
    this.description,
  });

  @override
  State<CropDetailsScreen> createState() => _CropDetailsScreenState();
}

class _CropDetailsScreenState extends State<CropDetailsScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final primaryBtnBg = isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final effectiveCropName = widget.cropName ?? widget.cropItem?.nameEn ?? 'Tomato';
    final photoEntry = RealCropRepository.getCropEntry(effectiveCropName);
    final marketEntry = MarketDataService.findByName(effectiveCropName);

    final double price = widget.customPrice ?? widget.cropItem?.basePricePerKg ?? photoEntry.defaultPrice;
    final double quantity = widget.availableQuantity ?? photoEntry.defaultAvailableQuantity;
    final String district = widget.district ?? widget.cropItem?.preferredRegion ?? photoEntry.defaultDistrict;
    final String farmer = widget.farmerName ?? widget.cropItem?.farmerName ?? photoEntry.defaultFarmerName;
    final String quality = widget.qualityGrade ?? 'Grade A (APMC Certified)';
    final String harvestDate = widget.harvestDateStr ?? 'Today Morning (இன்று காலை)';
    final String desc = widget.description ??
        'Direct farm-gate produce from certified growers in $district cluster. Hand-picked, moisture-regulated, and ready for immediate APMC intake or bulk direct procurement.';

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar with Large Real Crop Photograph
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            backgroundColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightPrimary,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.isTamil
                                ? '$effectiveCropName விருப்பப்பட்டியலில் சேர்க்கப்பட்டது'
                                : '$effectiveCropName added to saved watchlist',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CropImageWidget(
                    cropName: effectiveCropName,
                    imageUrl: widget.customImageUrl,
                    borderRadius: 0,
                    fit: BoxFit.cover,
                  ),
                  // Subtle gradient overlay for readability
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.45),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.75),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.lightPrimary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            photoEntry.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                state.isTamil
                                    ? '${photoEntry.localName} ($effectiveCropName)'
                                    : '$effectiveCropName (${photoEntry.localName})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            Text(
                              '₹${price.toStringAsFixed(0)}/kg',
                              style: const TextStyle(
                                color: Color(0xFFA0F399),
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content body with smooth slide animation
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price & Quantity Metrics Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildMetricItem(
                                title: state.isTamil ? 'கிடைக்கும் அளவு' : 'Available Qty',
                                value: '${quantity.toStringAsFixed(0)} kg',
                                icon: Icons.scale_outlined,
                                iconColor: primary,
                                textPrimary: textPrimary,
                                textMuted: textMuted,
                              ),
                            ),
                            Container(width: 1, height: 40, color: border),
                            Expanded(
                              child: _buildMetricItem(
                                title: state.isTamil ? 'விலை நகர்வு' : 'Price Trend',
                                value: marketEntry?.trend == 'up' ? '+₹2.50 (Rising)' : 'Stable',
                                icon: marketEntry?.trend == 'up' ? Icons.trending_up : Icons.trending_flat,
                                iconColor: marketEntry?.trend == 'up' ? Colors.green : Colors.blue,
                                textPrimary: textPrimary,
                                textMuted: textMuted,
                              ),
                            ),
                            Container(width: 1, height: 40, color: border),
                            Expanded(
                              child: _buildMetricItem(
                                title: state.isTamil ? 'மாவட்டம்' : 'District',
                                value: district,
                                icon: Icons.location_on_outlined,
                                iconColor: Colors.orange,
                                textPrimary: textPrimary,
                                textMuted: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Farmer Profile Row Card
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FarmerPublicProfileScreen(
                                farmerName: farmer,
                                district: district,
                                primaryCrop: effectiveCropName,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset(
                                  RealCropRepository.farmerProfilePath,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => CircleAvatar(
                                    radius: 24,
                                    backgroundColor: primary.withAlpha(30),
                                    child: Icon(Icons.person, color: primary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          farmer,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: textPrimary,
                                          ),
                                        ),
                                        if (widget.isVerified) ...[
                                          const SizedBox(width: 6),
                                          Icon(Icons.verified, size: 16, color: primary),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$district Cluster • Certified Mandi Farmer',
                                      style: TextStyle(fontSize: 12, color: textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: textMuted, size: 20),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Quality & Harvest Information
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
                              state.isTamil ? 'விளைபொருள் விவரங்கள்' : 'Produce Quality & Specs',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildSpecRow(
                              state.isTamil ? 'தரம்' : 'Quality Grade',
                              quality,
                              textPrimary,
                              textMuted,
                            ),
                            Divider(height: 18, color: border),
                            _buildSpecRow(
                              state.isTamil ? 'அறுவடை நேரம்' : 'Harvest Timing',
                              harvestDate,
                              textPrimary,
                              textMuted,
                            ),
                            Divider(height: 18, color: border),
                            _buildSpecRow(
                              state.isTamil ? 'சேமிப்பு நிபந்தனை' : 'Storage Condition',
                              'Naturally Aerated Storage (இயற்கை சேமிப்பு)',
                              textPrimary,
                              textMuted,
                            ),
                            Divider(height: 18, color: border),
                            _buildSpecRow(
                              state.isTamil ? 'சான்றிதழ்' : 'Certification',
                              'TN APMC Quality Inspected • 100% Traceable',
                              textPrimary,
                              textMuted,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Description
                      Container(
                        width: double.infinity,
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
                              state.isTamil ? 'விளக்கம்' : 'Farmer Description',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              desc,
                              style: TextStyle(fontSize: 13, height: 1.45, color: textMuted),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Primary Call to Actions: Book Slot & AI Procurement
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final reg = ProduceRegistration(
                                  farmerName: state.currentUser.name,
                                  crop: effectiveCropName,
                                  quantityKg: quantity > 0 ? quantity : 500.0,
                                  location: district,
                                );
                                final rec = await AiProcurementService.computeRecommendation(reg);
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AiRecommendationScreen(
                                      registration: reg,
                                      recommendation: rec,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.auto_awesome, size: 18),
                              label: Text(
                                state.isTamil ? 'AI பரிந்துரை' : 'AI Match',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (state.isGuest) {
                                  showGuestLoginPrompt(
                                    context,
                                    state,
                                    actionName: state.isTamil
                                        ? 'ஆர்டர் அல்லது முன்பதிவு'
                                        : 'place an order or book a pickup slot',
                                  );
                                  return;
                                }
                                if (state.isCustomer) {
                                  final order = CustomerDemoOrder(
                                    id: 'ORD-DEMO-${DateTime.now().millisecondsSinceEpoch % 10000}',
                                    cropName: effectiveCropName,
                                    cropNameTa: effectiveCropName,
                                    quantityKg: 5,
                                    pricePerKg: price,
                                    status: 'Confirmed (Demo)',
                                    sellerName: widget.farmerName ?? 'Demo Farmer',
                                    district: district,
                                    orderDate: DateTime.now(),
                                  );
                                  state.placeDemoOrder(order);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Sample order added for $effectiveCropName (5 kg • ₹${order.totalAmount.toStringAsFixed(0)}).',
                                      ),
                                      backgroundColor: AppTheme.success,
                                    ),
                                  );
                                  return;
                                }
                                final reg = ProduceRegistration(
                                  farmerName: state.currentUser.name,
                                  crop: effectiveCropName,
                                  quantityKg: quantity > 0 ? quantity : 500.0,
                                  location: district,
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SlotBookingScreen(
                                      registration: reg,
                                      centreName: '$district Regulated Agro Hub',
                                      centreAddress: 'Gate 1, Main Market Yard, $district, Tamil Nadu',
                                      predictedPricePerKg: price,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBtnBg,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: Icon(
                                state.isCustomer
                                    ? Icons.shopping_bag_outlined
                                    : Icons.calendar_today,
                                size: 18,
                              ),
                              label: Text(
                                state.isCustomer
                                    ? (state.isTamil ? 'மாதிரி ஆர்டர்' : 'Order Sample (5 kg)')
                                    : (state.isTamil ? 'கொள்முதல் முன்பதிவு' : 'Book Pickup Slot'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: TextStyle(fontSize: 10, color: textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSpecRow(String label, String value, Color textPrimary, Color textMuted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: textMuted)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
          ),
        ),
      ],
    );
  }
}
