import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_sheet.dart';
import '../screens/farmer_home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/farmer_public_profile_screen.dart';
import '../screens/my_harvest_screen.dart';
import '../screens/register_produce_screen.dart';
import '../screens/crop_lifecycle_screen.dart';
import '../screens/crop_analysis_screen.dart';
import '../screens/marketplace_screen.dart';
import '../screens/price_insights_screen.dart';
import '../screens/compare_centres_screen.dart';
import '../screens/regional_intelligence_screen.dart';
import '../screens/maps_tracking_screen.dart';
import '../screens/slot_booking_screen.dart';
import '../screens/procurement_tracking_screen.dart';
import '../screens/smart_transportation_screen.dart';
import '../screens/my_bookings_screen.dart';
import '../screens/payment_status_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/select_crop_screen.dart';
import '../screens/select_vehicle_screen.dart';

// ============================================================
// FARM2HOME GLOBAL NAVIGATION DRAWER
// Matches Screen 1 in media_1789889792728.jpg:
// - Header with Farm2Home leaf brand logo, tagline, close 'X'
// - Farmer card: Murugan Velu, Erode, TN, Verified Farmer
// - Highlighted active 'Home' pill
// - Categorized sections: FARM, MARKET, PROCUREMENT, TRANSPORT,
//   SERVICES, and ACCOUNT.
// ============================================================

class Farm2HomeAppDrawer extends StatelessWidget {
  final String activeRoute;

  const Farm2HomeAppDrawer({
    super.key,
    this.activeRoute = 'Home',
  });

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final user = state.currentUser;

    final primary = isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E);
    final bg = isDark ? AppTheme.darkSecondarySurface : Colors.white;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : const Color(0xFF1B2E1E);
    final textMuted = isDark ? AppTheme.darkTextMuted : const Color(0xFF5A6E5D);
    final sectionTitleColor = isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF2E7D32);
    final border = isDark ? AppTheme.darkBorder : const Color(0xFFE5EAE5);

    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // 1. BRAND HEADER & CLOSE BUTTON
            // ====================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B4D2E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.eco, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Farm2Home',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF1B4D2E),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          state.isTamil ? 'விவசாயத்திலிருந்து எதிர்காலத்திற்கு' : 'From Farm to Future',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: textPrimary, size: 22),
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            Divider(color: border, height: 1, thickness: 0.8),

            // ====================================================
            // 2. SCROLLABLE NAVIGATION LIST
            // ====================================================
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                children: [
                  // Farmer Profile Card
                  _buildFarmerCard(context, state, user, isDark, primary, textPrimary, textMuted, border),

                  const SizedBox(height: 14),

                  // HOME (Active highlighted pill)
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.home_rounded,
                    title: state.isTamil ? 'முகப்பு' : 'Home',
                    isActive: activeRoute == 'Home',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () {
                      Navigator.of(context).pop();
                      if (activeRoute != 'Home') {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const FarmerHomeScreen()),
                          (route) => false,
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // FARM SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'விவசாயம்' : 'FARM', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    title: state.isTamil ? 'விவசாயி சுயவிவரம்' : 'Farmer Profile',
                    isActive: activeRoute == 'Farmer Profile',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const ProfileScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.landscape_outlined,
                    title: state.isTamil ? 'என் பண்ணை' : 'My Farm',
                    isActive: activeRoute == 'My Farm',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const FarmerPublicProfileScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.eco_outlined,
                    title: state.isTamil ? 'என் பயிர்கள்' : 'My Crops',
                    isActive: activeRoute == 'My Crops',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MyHarvestScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.add_circle_outline_rounded,
                    title: state.isTamil ? 'விளைபொருள் சேர்க்க' : 'Add Farm Produce',
                    isActive: activeRoute == 'Add Farm Produce',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const RegisterProduceScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.assignment_outlined,
                    title: state.isTamil ? 'பயிர் பதிவுகள்' : 'Crop Records',
                    isActive: activeRoute == 'Crop Records',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MyHarvestScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.calendar_month_outlined,
                    title: state.isTamil ? 'அறுவடை பதிவுகள்' : 'Harvest Records',
                    isActive: activeRoute == 'Harvest Records',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MyHarvestScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.timelapse_outlined,
                    title: state.isTamil ? 'பயிர் வளர்ச்சி சுழற்சி' : 'Crop Lifecycle',
                    isActive: activeRoute == 'Crop Lifecycle',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const CropLifecycleScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.grid_view_outlined,
                    title: state.isTamil ? '12 முக்கிய பயிர்கள்' : '12 Benchmark Crops',
                    isActive: activeRoute == 'Benchmark Crops',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SelectCropScreen()),
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // MARKET SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'சந்தை' : 'MARKET', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.storefront_outlined,
                    title: state.isTamil ? 'சந்தை விலைகள்' : 'Market Prices',
                    isActive: activeRoute == 'Market Prices',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MarketplaceScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.location_city_outlined,
                    title: state.isTamil ? 'அருகிலுள்ள சந்தைகள்' : 'Nearby Markets',
                    isActive: activeRoute == 'Nearby Markets',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const CompareCentresScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.info_outline_rounded,
                    title: state.isTamil ? 'மண்டி விவரங்கள்' : 'Mandi Information',
                    isActive: activeRoute == 'Mandi Information',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const RegionalIntelligenceScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.insights_rounded,
                    title: state.isTamil ? 'விலை நிலவர ஆய்வு' : 'Price Insights',
                    isActive: activeRoute == 'Price Insights',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const PriceInsightsScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.trending_up_rounded,
                    title: state.isTamil ? 'தேவை & போக்குகள்' : 'Demand & Trends',
                    isActive: activeRoute == 'Demand & Trends',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const PriceInsightsScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.history_rounded,
                    title: state.isTamil ? 'வரலாற்று விலைகள்' : 'Historical Prices',
                    isActive: activeRoute == 'Historical Prices',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const PriceInsightsScreen()),
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // PROCUREMENT SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'கொள்முதல்' : 'PROCUREMENT', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.hub_outlined,
                    title: state.isTamil ? 'கொள்முதல் மையங்கள் வரைபடம்' : 'Procurement Hubs',
                    isActive: activeRoute == 'Procurement Hubs',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MapsTrackingScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.event_available_outlined,
                    title: state.isTamil ? 'கொள்முதல் முன்பதிவு' : 'Book Slot',
                    isActive: activeRoute == 'Book Slot',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SlotBookingScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.timeline_outlined,
                    title: state.isTamil ? 'கொள்முதல் கண்காணிப்பு' : 'Procurement Tracking',
                    isActive: activeRoute == 'Procurement Tracking',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const ProcurementTrackingScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.qr_code_2_rounded,
                    title: state.isTamil ? 'நுழைவு அனுமதி அட்டை' : 'Gate Pass',
                    isActive: activeRoute == 'Gate Pass',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const ProcurementTrackingScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.verified_outlined,
                    title: state.isTamil ? 'கொள்முதல் நிலை' : 'Purchase Status',
                    isActive: activeRoute == 'Purchase Status',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const PaymentStatusScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.science_outlined,
                    title: state.isTamil ? 'தரம் & ஈரப்பதம் சோதனை' : 'Quality & Moisture Check',
                    isActive: activeRoute == 'Quality Check',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const CropAnalysisScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.account_balance_outlined,
                    title: state.isTamil ? 'நேரடி வங்கி பரிமாற்றம்' : 'DBT Payment Status',
                    isActive: activeRoute == 'DBT Payment',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const PaymentStatusScreen()),
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // TRANSPORT SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'போக்குவரத்து' : 'TRANSPORT', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.local_shipping_outlined,
                    title: state.isTamil ? 'ஸ்மார்ட் போக்குவரத்து' : 'Smart Transportation',
                    isActive: activeRoute == 'Smart Transportation',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SmartTransportationScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.search_outlined,
                    title: state.isTamil ? 'வாகனம் தேடுங்கள்' : 'Find Vehicle',
                    isActive: activeRoute == 'Find Vehicle',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SelectVehicleScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.directions_car_outlined,
                    title: state.isTamil ? 'வாகனம் முன்பதிவு' : 'Book Vehicle',
                    isActive: activeRoute == 'Book Vehicle',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SmartTransportationScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.navigation_outlined,
                    title: state.isTamil ? 'செயலில் உள்ள போக்குவரத்து' : 'Active Delivery',
                    isActive: activeRoute == 'Active Delivery',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const SmartTransportationScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.gps_fixed_outlined,
                    title: state.isTamil ? 'வாகன கண்காணிப்பு' : 'Track Delivery',
                    isActive: activeRoute == 'Track Delivery',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MapsTrackingScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.history_outlined,
                    title: state.isTamil ? 'போக்குவரத்து வரலாறு' : 'Transport History',
                    isActive: activeRoute == 'Transport History',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const MyBookingsScreen()),
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // SERVICES & SUPPORT SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'சேவைகள்' : 'SERVICES', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.psychology_alt_outlined,
                    title: state.isTamil ? 'பயிர் மருத்துவர் (AI)' : 'Crop Care (AI Analysis)',
                    isActive: activeRoute == 'Crop Care',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const CropAnalysisScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.notifications_outlined,
                    title: state.isTamil ? 'அறிவிப்புகள்' : 'Notifications',
                    isActive: activeRoute == 'Notifications',
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _navigateTo(context, const NotificationsScreen()),
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.support_agent_rounded,
                    title: state.isTamil ? 'உழவர் உதவி எண் (1800-180-1551)' : 'Farmer Helpline (1800-180-1551)',
                    isActive: false,
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () => _launchHelpDesk(),
                  ),

                  const SizedBox(height: 16),

                  // ====================================================
                  // ACCOUNT SECTION
                  // ====================================================
                  _buildSectionHeader(state.isTamil ? 'கணக்கு' : 'ACCOUNT', sectionTitleColor),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.translate_rounded,
                    title: state.isTamil ? 'மொழி / Language' : 'Language / மொழி',
                    isActive: false,
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () {
                      Navigator.of(context).pop();
                      LanguagePickerSheet.show(context);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    title: state.isTamil ? 'இரவுப் பார்வை / தீம்' : (isDark ? 'Light Theme' : 'Dark Theme'),
                    isActive: false,
                    primary: primary,
                    textPrimary: textPrimary,
                    isDark: isDark,
                    onTap: () {
                      state.toggleTheme();
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.logout_rounded,
                    title: state.isTamil ? 'வெளியேறு' : 'Logout',
                    isActive: false,
                    primary: const Color(0xFFE53935),
                    textPrimary: const Color(0xFFE53935),
                    isDark: isDark,
                    onTap: () {
                      Navigator.of(context).pop();
                      state.logout();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                        (route) => false,
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // FARMER PROFILE CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildFarmerCard(
    BuildContext context,
    FarmFlowState state,
    dynamic user,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        children: [
          // Circular Farmer Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              RealCropRepository.farmerProfilePath,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stackTrace) => CircleAvatar(
                radius: 24,
                backgroundColor: primary.withValues(alpha: 0.15),
                child: Icon(Icons.person, color: primary, size: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name & District & Verification Badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.isTamil ? user.nameTa : user.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.district ?? state.selectedDistrict}, Tamil Nadu',
                  style: TextStyle(
                    fontSize: 12,
                    color: textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF2E7D32)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          state.isTamil ? 'உறுதிப்படுத்தப்பட்டது' : 'Verified Farmer',
                          style: const TextStyle(
                            color: Color(0xFF1B4D2E),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded, color: textMuted),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // SECTION TITLE HEADER
  // ────────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6, top: 4),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // DRAWER TILE ITEM
  // ────────────────────────────────────────────────────────────
  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isActive,
    required Color primary,
    required Color textPrimary,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final activeBg = isDark ? primary.withValues(alpha: 0.18) : const Color(0xFFE8F5E9);
    final activeTextColor = isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isActive ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? activeTextColor : (isDark ? Colors.white70 : const Color(0xFF4A5D4E)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      color: isActive ? activeTextColor : textPrimary,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: activeTextColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _navigateTo(BuildContext context, Widget targetScreen) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => targetScreen),
    );
  }

  static Future<void> _launchHelpDesk() async {
    final Uri uri = Uri(scheme: 'tel', path: '18001801551');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {}
  }
}
