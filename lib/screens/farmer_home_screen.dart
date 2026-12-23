import 'package:flutter/material.dart';
import '../models/real_crop_repository.dart';
import '../models/produce_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_drawer.dart';
import 'crop_details_screen.dart';
import 'marketplace_screen.dart';
import 'maps_tracking_screen.dart';
import 'notifications_screen.dart';
import 'price_insights_screen.dart';
import 'procurement_tracking_screen.dart';
import 'register_produce_screen.dart';
import 'slot_booking_screen.dart';
import 'smart_transportation_screen.dart';
import 'crop_analysis_screen.dart';
import 'crop_lifecycle_screen.dart';
import 'compare_centres_screen.dart';
import 'regional_intelligence_screen.dart';
import 'farmer_public_profile_screen.dart';
import 'payment_status_screen.dart';
import 'my_harvest_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class FarmerHomeScreen extends StatelessWidget {
  const FarmerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final user = state.currentUser;
    final popularCrops = RealCropRepository.popularCrops;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      drawer: const Farm2HomeAppDrawer(activeRoute: 'Home'),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ====================================================
              // 1. TOP HEADER (Farm2Home Logo, Vanakkam Greeting, Bell, Avatar)
              // ====================================================
              _buildTopHeader(context, state, user, isDark, primary, textPrimary, textMuted, border),

              const SizedBox(height: 14),

              // ====================================================
              // 2. HERO SECTION (Real Agri Photo + Inspiring Headline + CTA)
              // ====================================================
              _buildHeroSection(context, state, isDark, primary),

              const SizedBox(height: 14),

              // ====================================================
              // 2B. SEARCH BAR (Crops, Markets, Hubs)
              // ====================================================
              _buildSearchBar(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 16),

              // ====================================================
              // 3. QUICK ACTIONS (8-Item 2x4 Grid)
              // ====================================================
              _buildQuickActions(context, state, isDark, primary, textPrimary, textMuted, border),

              const SizedBox(height: 18),

              // ====================================================
              // 4. WEATHER & HARVESTING CONDITIONS CARD
              // ====================================================
              _buildWeatherCard(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 20),

              // ====================================================
              // 5. ACTIVE BOOKINGS / RECENT INTAKE (If active booking exists)
              // ====================================================
              if (state.currentActiveBooking != null) ...[
                _buildActiveBookingSection(context, state, isDark, primary, textPrimary, textMuted, border),
                const SizedBox(height: 20),
              ],

              // ====================================================
              // 6. POPULAR CROPS (Real-Photo Cards with Live Price Tags)
              // ====================================================
              _buildPopularCropsSection(context, state, popularCrops, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 18),

              // ====================================================
              // 7. PROMO BANNER (Get best price for produce)
              // ====================================================
              _buildPromoBanner(context, state, isDark, primary, textPrimary, textMuted),

              const SizedBox(height: 20),

              // ====================================================
              // 8. NEARBY PROCUREMENT HUBS (Real APMC Photos, Distance, Vehicles)
              // ====================================================
              _buildNearbyHubsSection(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 20),

              // ====================================================
              // 9. MARKET INSIGHTS (Crop Photo, Trend, Canvas Sparkline)
              // ====================================================
              _buildMarketInsightsSection(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 20),

              // ====================================================
              // 10. TODAY'S UPDATES (Live Mandi Pulse & Logistics Feed)
              // ====================================================
              _buildTodaysUpdatesSection(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 20),

              // ====================================================
              // 11. AGRICULTURAL PRIDE BANNER
              // ====================================================
              _buildPrideBanner(context, state, isDark, primary),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 1. TOP HEADER
  // ────────────────────────────────────────────────────────────
  Widget _buildTopHeader(
    BuildContext context,
    FarmFlowState state,
    dynamic user,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Row(
      children: [
        // Drawer Menu Button
        Builder(
          builder: (bCtx) => InkWell(
            onTap: () => Scaffold.of(bCtx).openDrawer(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkSecondarySurface : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border, width: 0.8),
              ),
              child: Icon(
                Icons.menu_rounded,
                color: textPrimary,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Farm2Home Stylized Leaf Brand Icon
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF1B4D2E),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.eco, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        // Branding Title + Farmer Greeting
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Farm2Home',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF1B4D2E),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.verified,
                    size: 14,
                    color: isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF2E7D32),
                  ),
                ],
              ),
              Text(
                state.isTamil ? 'வணக்கம், ${user.nameTa}' : 'Vanakkam, ${user.name}',
                style: TextStyle(
                  fontSize: 12,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Notification Bell with Unread Red Badge
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, size: 24),
              color: textPrimary,
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                );
              },
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 4),
        // Circular Farmer Avatar with Tap to Profile Modal
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: border, width: 1.2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                RealCropRepository.farmerProfilePath,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => CircleAvatar(
                  radius: 18,
                  backgroundColor: primary.withAlpha(30),
                  child: Icon(Icons.person, color: primary, size: 20),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 2. HERO SECTION (Real Agri Photo + Typography + CTA)
  // ────────────────────────────────────────────────────────────
  Widget _buildHeroSection(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Real Agricultural Photograph
            Image.asset(
              RealCropRepository.heroBannerPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.network(
                RealCropRepository.heroBannerUrl,
                fit: BoxFit.cover,
              ),
            ),
            // High-contrast gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            // Hero Content
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    state.isTamil
                        ? 'தமிழ்நாட்டு\nவிவசாயிகளை\nவலுவூட்டுதல்'
                        : 'Empowering\nTamil Nadu\'s\nFarmers',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.isTamil
                        ? 'சிறந்த சந்தை. நியாயமான விலை. வலுவான எதிர்காலம்.'
                        : 'Better markets. Fairer prices. A stronger tomorrow.',
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w400),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RegisterProduceScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1B4D2E),
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          minimumSize: const Size(0, 36),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.isTamil ? 'விளைபொருள் விற்க' : 'List Your Produce',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward, size: 14),
                          ],
                        ),
                      ),
                      // Cultural pride caption on bottom right
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.eco, size: 12, color: Colors.white70),
                              SizedBox(width: 3),
                              Text(
                                'Namma Vivasayam',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'Namma Ethirkaalam',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 2B. SEARCH BAR (Crops, Markets, Hubs)
  // ────────────────────────────────────────────────────────────
  Widget _buildSearchBar(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MarketplaceScreen()),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 0.8),
          boxShadow: isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.isTamil
                    ? 'பயிர்கள், சந்தைகள், மையங்களைத் தேடுங்கள்...'
                    : 'Search crops, mandis, procurement hubs...',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.tune_rounded, color: primary, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 3. QUICK ACTIONS (8-item 2x4 grid matching target design)
  // ────────────────────────────────────────────────────────────
  Widget _buildQuickActions(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final actions = [
      {
        'title': state.isTamil ? 'சந்தை' : 'Marketplace',
        'icon': Icons.storefront_outlined,
        'color': const Color(0xFF2E7D32),
        'bgColor': const Color(0xFFE8F5E9),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const MarketplaceScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'வாகனம்' : 'Book Vehicle',
        'icon': Icons.local_shipping_outlined,
        'color': const Color(0xFF1976D2),
        'bgColor': const Color(0xFFE3F2FD),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const SmartTransportationScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'மையங்கள்' : 'Hubs & Map',
        'icon': Icons.location_on_outlined,
        'color': const Color(0xFF00897B),
        'bgColor': const Color(0xFFE0F2F1),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const MapsTrackingScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'விலை நிலவரம்' : 'Market Pulse',
        'icon': Icons.bar_chart_rounded,
        'color': const Color(0xFFF57C00),
        'bgColor': const Color(0xFFFFF3E0),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const PriceInsightsScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'என் விளைச்சல்' : 'My Produce',
        'icon': Icons.inventory_2_outlined,
        'color': const Color(0xFF43A047),
        'bgColor': const Color(0xFFE8F8F5),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const MyHarvestScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'பதிவுகள்' : 'My Bookings',
        'icon': Icons.receipt_long_outlined,
        'color': const Color(0xFF7B1FA2),
        'bgColor': const Color(0xFFF3E5F5),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'பயிர் மருத்துவர்' : 'Crop Care',
        'icon': Icons.psychology_alt_outlined,
        'color': const Color(0xFF00ACC1),
        'bgColor': const Color(0xFFE0F7FA),
        'onTap': (BuildContext ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const CropAnalysisScreen()),
            ),
      },
      {
        'title': state.isTamil ? 'மேலும்' : 'More',
        'icon': Icons.grid_view_rounded,
        'color': const Color(0xFF546E7A),
        'bgColor': const Color(0xFFECEFF1),
        'onTap': (BuildContext ctx) => _showAllServicesSheet(ctx, state, isDark),
      },
    ];

    Widget buildItem(Map<String, dynamic> a) {
      final iconColor = a['color'] as Color;
      final iconBg = isDark ? iconColor.withValues(alpha: 0.18) : (a['bgColor'] as Color);

      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          child: Builder(
            builder: (bCtx) => InkWell(
              onTap: () => (a['onTap'] as Function(BuildContext))(bCtx),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(a['icon'] as IconData, size: 20, color: iconColor),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      a['title'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final row1 = actions.sublist(0, 4);
    final row2 = actions.sublist(4, 8);

    return Column(
      children: [
        Row(children: row1.map(buildItem).toList()),
        const SizedBox(height: 8),
        Row(children: row2.map(buildItem).toList()),
      ],
    );
  }

  void _showAllServicesSheet(BuildContext context, FarmFlowState state, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bSheetCtx) {
        final cardBg = isDark ? AppTheme.darkSecondarySurface : Colors.white;
        final textPrimary = isDark ? AppTheme.darkTextPrimary : const Color(0xFF1B2E1E);
        final textMuted = isDark ? AppTheme.darkTextMuted : const Color(0xFF5A6E5D);
        final primary = isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E);
        final border = isDark ? AppTheme.darkBorder : const Color(0xFFE5EAE5);

        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkBg : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.grid_view_rounded, size: 20, color: primary),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              state.isTamil ? 'அனைத்து சேவைகள்' : 'All Services & Features',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(bSheetCtx),
                          icon: const Icon(Icons.close_rounded, size: 20),
                          color: textMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    _buildSheetCategory(
                      title: state.isTamil ? 'பண்ணை சேவைகள்' : 'FARM & PRODUCE',
                      items: [
                        _SheetItem(
                          title: state.isTamil ? 'என் விளைச்சல்' : 'My Harvest',
                          subtitle: state.isTamil ? 'பதிவு செய்யப்பட்ட பயிர்கள்' : 'Registered crop batches',
                          icon: Icons.inventory_2_outlined,
                          color: const Color(0xFF43A047),
                          bgColor: const Color(0xFFE8F8F5),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const MyHarvestScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'விளைச்சல் பதிவு' : 'Register Produce',
                          subtitle: state.isTamil ? 'புதிய பயிர் சேர்க்க' : 'Add new produce for sale',
                          icon: Icons.add_circle_outline_rounded,
                          color: const Color(0xFF2E7D32),
                          bgColor: const Color(0xFFE8F5E9),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterProduceScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'வளர்ச்சி சுழற்சி' : 'Crop Lifecycle',
                          subtitle: state.isTamil ? 'விதைப்பு முதல் அறுவடை வரை' : 'Planting to harvest guide',
                          icon: Icons.timelapse_outlined,
                          color: const Color(0xFF00897B),
                          bgColor: const Color(0xFFE0F2F1),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const CropLifecycleScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'பயிர் மருத்துவர் AI' : 'Crop Doctor AI',
                          subtitle: state.isTamil ? 'நோய் கண்டறிதல் மற்றும் தீர்வு' : 'Disease detection & care',
                          icon: Icons.psychology_alt_outlined,
                          color: const Color(0xFF00ACC1),
                          bgColor: const Color(0xFFE0F7FA),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const CropAnalysisScreen()));
                          },
                        ),
                      ],
                      isDark: isDark,
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      border: border,
                    ),
                    const SizedBox(height: 16),
                    _buildSheetCategory(
                      title: state.isTamil ? 'சந்தை & விலைகள்' : 'MARKET & COMMODITY',
                      items: [
                        _SheetItem(
                          title: state.isTamil ? 'நேரடி சந்தை' : 'Marketplace',
                          subtitle: state.isTamil ? 'நேரடி வாங்குபவர்கள்' : 'Live buyer crop listings',
                          icon: Icons.storefront_outlined,
                          color: const Color(0xFF2E7D32),
                          bgColor: const Color(0xFFE8F5E9),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketplaceScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'விலை நிலவர ஆய்வு' : 'Price Insights',
                          subtitle: state.isTamil ? 'நேரடி விலை & போக்குகள்' : 'Live rates & trend forecasts',
                          icon: Icons.bar_chart_rounded,
                          color: const Color(0xFFF57C00),
                          bgColor: const Color(0xFFFFF3E0),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceInsightsScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'மண்டிகள் ஒப்பீடு' : 'Compare Centrals',
                          subtitle: state.isTamil ? 'அருகிலுள்ள 5 APMC மண்டிகள்' : 'Compare nearby APMC mandis',
                          icon: Icons.compare_arrows_rounded,
                          color: const Color(0xFF3949AB),
                          bgColor: const Color(0xFFE8EAF6),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const CompareCentresScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'மண்டல தகவல் மையம்' : 'Regional Intelligence',
                          subtitle: state.isTamil ? 'மழை, தேவைகள் & வரத்து' : 'District harvest & arrivals',
                          icon: Icons.public_rounded,
                          color: const Color(0xFF6D4C41),
                          bgColor: const Color(0xFFEFEBE9),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const RegionalIntelligenceScreen()));
                          },
                        ),
                      ],
                      isDark: isDark,
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      border: border,
                    ),
                    const SizedBox(height: 16),
                    _buildSheetCategory(
                      title: state.isTamil ? 'கொள்முதல் & போக்குவரத்து' : 'PROCUREMENT & LOGISTICS',
                      items: [
                        _SheetItem(
                          title: state.isTamil ? 'வாகனம் முன்பதிவு' : 'Book Vehicle',
                          subtitle: state.isTamil ? 'மண்டி வரை சரக்கு போக்குவரத்து' : 'Guaranteed farm pickup',
                          icon: Icons.local_shipping_outlined,
                          color: const Color(0xFF1976D2),
                          bgColor: const Color(0xFFE3F2FD),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const SmartTransportationScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'மையங்கள் வரைபடம்' : 'Hubs & Mandis Map',
                          subtitle: state.isTamil ? 'தமிழ்நாடு முழு வரைபடம்' : 'Full Tamil Nadu interactive map',
                          icon: Icons.map_outlined,
                          color: const Color(0xFF00897B),
                          bgColor: const Color(0xFFE0F2F1),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const MapsTrackingScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'கொள்முதல் முன்பதிவு' : 'Slot Booking',
                          subtitle: state.isTamil ? 'வரிசையில்லா அனுமதி' : 'Direct mandi intake slot',
                          icon: Icons.event_available_outlined,
                          color: const Color(0xFF7B1FA2),
                          bgColor: const Color(0xFFF3E5F5),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const SlotBookingScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'கொள்முதல் கண்காணிப்பு' : 'Procurement Tracking',
                          subtitle: state.isTamil ? '9-நிலை நேரலை கண்காணிப்பு' : '9-stage digital gate pass',
                          icon: Icons.timeline_outlined,
                          color: const Color(0xFFD81B60),
                          bgColor: const Color(0xFFFCE4EC),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProcurementTrackingScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'என் முன்பதிவுகள்' : 'My Bookings',
                          subtitle: state.isTamil ? 'நடப்பு மற்றும் முந்தைய பதிவுகள்' : 'Active and history orders',
                          icon: Icons.receipt_long_outlined,
                          color: const Color(0xFF5E35B1),
                          bgColor: const Color(0xFFEDE7F6),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBookingsScreen()));
                          },
                        ),
                      ],
                      isDark: isDark,
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      border: border,
                    ),
                    const SizedBox(height: 16),
                    _buildSheetCategory(
                      title: state.isTamil ? 'பணம் & கணக்கு' : 'FINANCE & PROFILE',
                      items: [
                        _SheetItem(
                          title: state.isTamil ? 'வங்கி வரவு நிலை (DBT)' : 'Payment Status & DBT',
                          subtitle: state.isTamil ? 'நேரடி வங்கி பரிமாற்ற நிலவரம்' : 'Settlements & subsidy history',
                          icon: Icons.account_balance_wallet_outlined,
                          color: const Color(0xFF2E7D32),
                          bgColor: const Color(0xFFE8F5E9),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentStatusScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'விவசாயி சுயவிவரம்' : 'Farmer Profile',
                          subtitle: state.isTamil ? 'தனிப்பட்ட & நில விவரங்கள்' : 'Manage account & farm land',
                          icon: Icons.person_outline_rounded,
                          color: const Color(0xFF1565C0),
                          bgColor: const Color(0xFFE3F2FD),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                          },
                        ),
                        _SheetItem(
                          title: state.isTamil ? 'பொது சுயவிவர அட்டை' : 'Public Profile',
                          subtitle: state.isTamil ? 'வாங்குபவர்கள் பார்க்கும் பக்கம்' : 'Public verification badge',
                          icon: Icons.badge_outlined,
                          color: const Color(0xFFE65100),
                          bgColor: const Color(0xFFFFF3E0),
                          onTap: () {
                            Navigator.pop(bSheetCtx);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const FarmerPublicProfileScreen()));
                          },
                        ),
                      ],
                      isDark: isDark,
                      cardBg: cardBg,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                      border: border,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSheetCategory({
    required String title,
    required List<_SheetItem> items,
    required bool isDark,
    required Color cardBg,
    required Color textPrimary,
    required Color textMuted,
    required Color border,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (ctx, idx) => Divider(height: 1, indent: 56, color: border.withValues(alpha: 0.5)),
            itemBuilder: (ctx, idx) {
              final item = items[idx];
              final iconBg = isDark ? item.color.withValues(alpha: 0.2) : item.bgColor;
              return ListTile(
                onTap: item.onTap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, size: 20, color: item.color),
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                subtitle: Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: textMuted,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: textMuted.withValues(alpha: 0.7),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 4. WEATHER & HARVESTING CONDITIONS CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildWeatherCard(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 0.8),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x05000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          // Weather summary
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.wb_sunny_rounded, color: Color(0xFFF59E0B), size: 34),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.selectedDistrict,
                        style: TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '29°C',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: textPrimary),
                      ),
                      Text(
                        state.isTamil ? 'தெளிவான வானிலை' : 'Clear skies',
                        style: TextStyle(fontSize: 10, color: textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 46, color: border),
          const SizedBox(width: 12),
          // Farm harvesting advisory
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco, size: 14, color: isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF2E7D32)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        state.isTamil ? 'அறுவடைக்கு உகந்தது' : 'Good day for harvesting',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF2E7D32),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.water_drop_outlined, size: 12, color: textMuted),
                    const SizedBox(width: 4),
                    Text('Humidity 62%', style: TextStyle(fontSize: 10, color: textMuted)),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.umbrella_outlined, size: 12, color: textMuted),
                    const SizedBox(width: 4),
                    Text('Rain chance 10%', style: TextStyle(fontSize: 10, color: textMuted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 5. ACTIVE BOOKING SECTION (If active intake slot exists)
  // ────────────────────────────────────────────────────────────
  Widget _buildActiveBookingSection(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final booking = state.currentActiveBooking!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2A1E) : const Color(0xFFEBF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.isTamil ? 'செயலில் உள்ள முன்பதிவு' : 'Active Intake Slot',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  booking.tokenNumber,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CropImageWidget(
                cropName: booking.crop,
                size: 44,
                borderRadius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${booking.crop} • ${booking.quantityKg.toStringAsFixed(0)} kg',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${booking.centreName} • ${booking.timeSlot}',
                      style: TextStyle(fontSize: 11, color: textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProcurementTrackingScreen(booking: booking),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  state.isTamil ? 'கண்காணி' : 'Track',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 6. POPULAR CROPS (Horizontal Real-Photo Cards with Live Prices)
  // ────────────────────────────────────────────────────────────
  Widget _buildPopularCropsSection(
    BuildContext context,
    FarmFlowState state,
    List<CropPhotoEntry> crops,
    bool isDark,
    Color primary,
    Color cardBg,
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
              state.isTamil ? 'பிரபல பயிர்கள்' : 'Popular Crops',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MarketplaceScreen()),
              ),
              child: Row(
                children: [
                  Text(
                    state.isTamil ? 'அனைத்தும் காண்க' : 'See all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward, size: 13, color: primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 155,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: crops.length,
            itemBuilder: (context, index) {
              final crop = crops[index];

              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CropDetailsScreen(
                          cropName: crop.cropName,
                          customPrice: crop.defaultPrice,
                          availableQuantity: crop.defaultAvailableQuantity,
                          district: crop.defaultDistrict,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Square rounded authentic photograph
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CropImageWidget(
                          cropName: crop.cropName,
                          width: 120,
                          height: 95,
                          borderRadius: 14,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.isTamil ? crop.localName : crop.cropName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '₹${crop.defaultPrice.toStringAsFixed(0)}/kg',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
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

  // ────────────────────────────────────────────────────────────
  // 7. PROMO BANNER (Check live market rates and nearby demand)
  // ────────────────────────────────────────────────────────────
  Widget _buildPromoBanner(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
  ) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PriceInsightsScreen()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF162B1D) : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF264C33) : const Color(0xFFC8E6C9),
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bar_chart_rounded, color: Color(0xFF2E7D32), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.isTamil ? 'விளைபொருளுக்கு சிறந்த விலை' : 'Get the best price for your produce',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1B4D2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.isTamil ? 'நேரடி சந்தை விலை & தேவை நிலவரம்' : 'Check live market rates and nearby demand',
                    style: TextStyle(fontSize: 11, color: textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF1B4D2E),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 8. NEARBY PROCUREMENT HUBS (Real APMC Hub Photos & Status)
  // ────────────────────────────────────────────────────────────
  Widget _buildNearbyHubsSection(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final hubs = [
      {
        'name': 'Erode Procurement Hub',
        'address': 'Perundurai Road, Erode',
        'distance': '12.4 km',
        'region': 'Erode, TN',
        'status': 'Open • Closes 6:00 PM',
        'vehicles': '4 vehicles available',
        'photoKey': 'erode',
      },
      {
        'name': 'Coimbatore Agri Hub',
        'address': 'Avinashi Road, Coimbatore',
        'distance': '18.7 km',
        'region': 'Coimbatore, TN',
        'status': 'Open • Closes 6:00 PM',
        'vehicles': '6 vehicles available',
        'photoKey': 'coimbatore',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              state.isTamil ? 'அருகிலுள்ள மையங்கள்' : 'Nearby Procurement Hubs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MapsTrackingScreen()),
              ),
              child: Row(
                children: [
                  Text(
                    state.isTamil ? 'அனைத்தும் காண்க' : 'See all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward, size: 13, color: primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: hubs.length,
          itemBuilder: (context, idx) {
            final h = hubs[idx];
            final photoUrl = RealCropRepository.hubPhotos[h['photoKey']] ?? RealCropRepository.hubPhotos['erode']!;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border, width: 0.8),
                boxShadow: isDark
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x04000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: InkWell(
                onTap: () {
                  final reg = ProduceRegistration(
                    farmerName: state.currentUser.name,
                    crop: 'Tomato',
                    quantityKg: 500.0,
                    location: state.selectedDistrict,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SlotBookingScreen(
                        registration: reg,
                        centreName: h['name'] as String,
                        centreAddress: h['address'] as String,
                        predictedPricePerKg: 32.0,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      // Real Hub Building Photograph
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          photoUrl,
                          width: 80,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 80,
                            height: 64,
                            color: primary.withAlpha(30),
                            child: Icon(Icons.storefront, color: primary, size: 28),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h['name'] as String,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${h['distance']} • ${h['region']}',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  h['status'] as String,
                                  style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(Icons.local_shipping_outlined, size: 12, color: textMuted),
                                const SizedBox(width: 3),
                                Text(
                                  h['vehicles'] as String,
                                  style: TextStyle(fontSize: 10, color: textMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : const Color(0xFFF1F3F2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 9. MARKET INSIGHTS (Real Photo, Price Trend & Canvas Sparkline)
  // ────────────────────────────────────────────────────────────
  Widget _buildMarketInsightsSection(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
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
              state.isTamil ? 'சந்தை நிலவரம்' : 'Market Insights',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PriceInsightsScreen()),
              ),
              child: Row(
                children: [
                  Text(
                    state.isTamil ? 'அனைத்தும் காண்க' : 'See all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward, size: 13, color: primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
            boxShadow: isDark
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x05000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              // Real Crop Photo (Tomato)
              CropImageWidget(
                cropName: 'tomato',
                size: 56,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              // Crop Details & Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isTamil ? 'தக்காளி' : 'Tomato',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          '₹48/kg',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textPrimary),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '↑ 12%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'vs last week',
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ),
              // Upward Green Sparkline Custom Painter
              SizedBox(
                width: 90,
                height: 48,
                child: CustomPaint(
                  painter: SparklinePainter(
                    lineColor: const Color(0xFF2E7D32),
                    fillColor: const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 10. TODAY'S UPDATES (Live Logistics & Market Bulletins)
  // ────────────────────────────────────────────────────────────
  Widget _buildTodaysUpdatesSection(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final updates = [
      {
        'title': 'Tomato prices up by 12%',
        'titleTa': 'தக்காளி விலை 12% அதிகரித்துள்ளது',
        'subtitle': 'in Erode market',
        'subtitleTa': 'ஈரோடு ஒழுங்குமுறை விற்பனைக்கூடத்தில்',
        'time': '2h ago',
        'icon': Icons.bar_chart_rounded,
        'color': const Color(0xFFF57C00),
        'bgColor': const Color(0xFFFFF3E0),
      },
      {
        'title': 'New vehicles available',
        'titleTa': 'புதிய வாகனங்கள் கிடைக்கின்றன',
        'subtitle': 'at Coimbatore hub',
        'subtitleTa': 'கோயம்புத்தூர் மையத்தில்',
        'time': '4h ago',
        'icon': Icons.local_shipping_outlined,
        'color': const Color(0xFF2E7D32),
        'bgColor': const Color(0xFFE8F5E9),
      },
      {
        'title': 'High demand for Groundnut',
        'titleTa': 'வேர்க்கடலைக்கு அதிக தேவை',
        'subtitle': 'in nearby markets',
        'subtitleTa': 'அருகிலுள்ள சந்தைகளில்',
        'time': '6h ago',
        'icon': Icons.eco_outlined,
        'color': const Color(0xFF2E7D32),
        'bgColor': const Color(0xFFE8F5E9),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              state.isTamil ? 'இன்றைய செய்திகள்' : 'Today\'s Updates',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              child: Row(
                children: [
                  Text(
                    state.isTamil ? 'அனைத்தும் காண்க' : 'See all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward, size: 13, color: primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
          ),
          child: Column(
            children: updates.asMap().entries.map((entry) {
              final idx = entry.key;
              final u = entry.value;
              final iconColor = u['color'] as Color;
              final iconBg = isDark ? iconColor.withValues(alpha: 0.18) : (u['bgColor'] as Color);

              return Column(
                children: [
                  if (idx > 0) Divider(height: 18, color: border),
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: iconBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(u['icon'] as IconData, size: 20, color: iconColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil ? (u['titleTa'] as String) : (u['title'] as String),
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.isTamil ? (u['subtitleTa'] as String) : (u['subtitle'] as String),
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        u['time'] as String,
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ],
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 11. AGRICULTURAL PRIDE BANNER
  // ────────────────────────────────────────────────────────────
  Widget _buildPrideBanner(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              RealCropRepository.heroBannerPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.network(
                RealCropRepository.heroBannerUrl,
                fit: BoxFit.cover,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.black.withValues(alpha: 0.82),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.isTamil
                        ? '“வலுவான உழவரே வளமான எதிர்காலத்தை உருவாக்குகிறார்.”'
                        : '“A stronger farmer builds a stronger tomorrow.”',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '~ உழவர் பெருமை',
                        style: TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.eco, color: Color(0xFFA0F399), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Farm2Home',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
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

// ────────────────────────────────────────────────────────────
// SPARKLINE CUSTOM PAINTER (Smooth upward green trendline)
// ────────────────────────────────────────────────────────────
class SparklinePainter extends CustomPainter {
  final Color lineColor;
  final Color fillColor;

  SparklinePainter({
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      Offset(0, size.height * 0.78),
      Offset(size.width * 0.18, size.height * 0.70),
      Offset(size.width * 0.35, size.height * 0.82),
      Offset(size.width * 0.52, size.height * 0.45),
      Offset(size.width * 0.68, size.height * 0.55),
      Offset(size.width * 0.84, size.height * 0.28),
      Offset(size.width, size.height * 0.12),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    // Paint line
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    // Fill under path
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withValues(alpha: 0.22),
          fillColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SheetItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _SheetItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });
}