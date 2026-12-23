import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

import 'farmer_home_screen.dart';
import 'customer_home_screen.dart';
import 'marketplace_screen.dart';
import 'select_crop_screen.dart';
import 'regional_intelligence_screen.dart';
import 'ai_procurement_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/booking_model.dart';
import 'compare_centres_screen.dart';
import 'hub_dashboard_screen.dart';
import 'how_to_use_screen.dart';
import 'profile_screen.dart';
import 'my_harvest_screen.dart';
import 'price_insights_screen.dart';
import 'payment_status_screen.dart';
import 'notifications_screen.dart';
import 'profit_calculator_screen.dart';
import 'maps_tracking_screen.dart';
import 'register_produce_screen.dart';
import 'smart_transportation_screen.dart';
import 'crop_analysis_screen.dart';
import 'crop_lifecycle_screen.dart';
import 'procurement_tracking_screen.dart';
import 'my_bookings_screen.dart';
import '../models/real_crop_repository.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/demo_mode_widgets.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onSelectTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildBody(FarmFlowState state) {
    switch (_currentIndex) {
      case 0:
        if (state.isHubManager) {
          return const HubDashboardScreen();
        }
        if (state.isCustomer || state.isGuest) {
          return const CustomerHomeScreen();
        }
        return const FarmerHomeScreen();

      case 1:
        return const MarketplaceScreen();

      case 2:
        return const RegionalIntelligenceScreen();

      case 3:
        return const AiProcurementScreen();

      case 4:
        return const CompareCentresScreen();

      case 5:
        return const HowToUseScreen();

      case 6:
        return ProfileScreen(onClose: () => _onSelectTab(0));

      case 7:
        return const MapsTrackingScreen();

      default:
        return const FarmerHomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= 900;

        if (isWideScreen) {
          return Scaffold(
            body: Row(
              children: [
                _buildSidebar(
                  context,
                  state,
                  isDark,
                ),

                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: isDark
                      ? AppTheme.darkBorder
                      : AppTheme.lightBorder,
                ),

                Expanded(
                  child: Column(
                    children: [
                      DemoModeBanner(state: state),
                      _buildTopBar(
                        context,
                        state,
                        isDark,
                      ),

                      Expanded(
                        child: _buildBody(state),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: (_currentIndex == 0 && !state.isHubManager)
              ? null
              : _buildTopAppBar(
                  context,
                  state,
                  isDark,
                ),

          drawer: _buildMobileDrawer(
            context,
            state,
            isDark,
          ),

          body: Column(
            children: [
              DemoModeBanner(state: state),
              Expanded(child: _buildBody(state)),
            ],
          ),

          bottomNavigationBar: _buildBottomBar(
            context,
            state,
            isDark,
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context, FarmFlowState state, bool isDark) {
    final primary = isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E);
    final border = isDark ? AppTheme.darkBorder : const Color(0xFFE8ECE8);
    final barBg = isDark ? AppTheme.darkSecondarySurface : Colors.white;
    final textMuted = isDark ? AppTheme.darkTextMuted : const Color(0xFF6B7280);

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        border: Border(top: BorderSide(color: border, width: 0.8)),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // 1. Home Tab
              _buildBottomNavItem(
                index: 0,
                icon: Icons.home_rounded,
                label: state.isHubManager ? 'Hub' : state.tr('navHome'),
                isActive: _currentIndex == 0,
                isDark: isDark,
                primary: primary,
                textMuted: textMuted,
              ),

              // 2. Marketplace Tab
              _buildBottomNavItem(
                index: 1,
                icon: Icons.storefront_outlined,
                label: state.tr('navMarketplace'),
                isActive: _currentIndex == 1,
                isDark: isDark,
                primary: primary,
                textMuted: textMuted,
              ),

              // 3. Center Action Button: Sell (Farmer/Hub) or Crops (Customer/Guest)
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (state.isCustomer || state.isGuest) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SelectCropScreen()),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegisterProduceScreen()),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B4D2E),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1B4D2E).withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          (state.isCustomer || state.isGuest)
                              ? Icons.eco_rounded
                              : Icons.add,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (state.isCustomer || state.isGuest)
                            ? (state.isTamil ? 'பயிர்கள்' : 'Crops')
                            : (state.isTamil ? 'விற்பனை' : 'Sell'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white70 : const Color(0xFF1B4D2E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Map Tab
              _buildBottomNavItem(
                index: 7,
                icon: Icons.location_on_outlined,
                label: state.isTamil ? 'வரைபடம்' : 'Map',
                isActive: _currentIndex == 7,
                isDark: isDark,
                primary: primary,
                textMuted: textMuted,
              ),

              // 5. Profile Tab
              _buildBottomNavItem(
                index: 6,
                icon: Icons.person_outline_rounded,
                label: state.tr('profileTitle'),
                isActive: _currentIndex == 6,
                isDark: isDark,
                primary: primary,
                textMuted: textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isDark,
    required Color primary,
    required Color textMuted,
  }) {
    final activeBg = isDark ? primary.withValues(alpha: 0.18) : const Color(0xFFE8F5E9);
    final activeColor = isDark ? primary : const Color(0xFF1B4D2E);

    return Expanded(
      child: InkWell(
        onTap: () => _onSelectTab(index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: isActive
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 2)
                  : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isActive ? activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 21,
                color: isActive ? activeColor : textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? activeColor : textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar(
      BuildContext context,
      FarmFlowState state,
      bool isDark,
      ) {
    return AppBar(
      titleSpacing: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkPrimaryGreen
                  : AppTheme.lightPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.eco,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              state.tr('appName'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.3,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(
            vertical: 12,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: state.isHubManager
                ? Colors.amber.shade900.withAlpha(200)
                : (isDark
                ? AppTheme.darkPrimaryGreen
                : AppTheme.lightPrimary),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                state.isHubManager
                    ? Icons.admin_panel_settings
                    : Icons.agriculture,
                size: 13,
                color: Colors.white,
              ),
              const SizedBox(width: 3),
              Text(
                state.isHubManager ? 'Hub' : 'Farmer',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: state.tr('switchTheme'),
          icon: Icon(
            isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            size: 20,
          ),
          onPressed: () {
            state.toggleTheme();
          },
        ),
        IconButton(
          tooltip: state.tr('selectLanguage'),
          icon: const Icon(
            Icons.language,
            size: 20,
          ),
          onPressed: () {
            LanguagePickerSheet.show(context);
          },
        ),
        IconButton(
          tooltip: 'Notifications',
          icon: const Icon(
            Icons.notifications_outlined,
            size: 20,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            );
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildTopBar(
      BuildContext context,
      FarmFlowState state,
      bool isDark,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkSecondarySurface
            : AppTheme.lightCardSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppTheme.darkBorder
                : AppTheme.lightBorder,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                state.tr('appName'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: state.isHubManager
                      ? Colors.amber.shade900.withAlpha(50)
                      : (isDark
                      ? AppTheme.darkPrimaryGreen.withAlpha(60)
                      : Colors.green.shade50),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: state.isHubManager
                        ? Colors.amber.shade700
                        : (isDark
                        ? AppTheme.darkLightGreenAccent
                        : AppTheme.lightPrimary),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  state.isHubManager
                      ? 'Hub Officer View'
                      : 'Farmer Portal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: state.isHubManager
                        ? Colors.amber.shade600
                        : (isDark
                        ? AppTheme.darkLightGreenAccent
                        : AppTheme.lightPrimary),
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: state.tr('switchTheme'),
                icon: Icon(
                  isDark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
                onPressed: () {
                  state.toggleTheme();
                },
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(
                  Icons.language,
                  size: 16,
                ),
                label: Text(
                  state.currentLanguageDisplayName,
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () {
                  LanguagePickerSheet.show(context);
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(
                    90,
                    38,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: Icon(
                  state.isHubManager
                      ? Icons.swap_horiz
                      : Icons.manage_accounts,
                  size: 16,
                ),
                label: Text(
                  state.isHubManager
                      ? 'Switch to Farmer'
                      : 'Hub Login',
                  style: const TextStyle(
                    fontSize: 13,
                  ),
                ),
                onPressed: () async {
                  await performAppLogout(context, state);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(
                    140,
                    38,
                  ),
                  backgroundColor: isDark
                      ? AppTheme.darkPrimaryGreen
                      : AppTheme.lightPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(
      BuildContext context,
      FarmFlowState state,
      bool isDark,
      ) {
    return Container(
      width: 260,
      color: isDark
          ? AppTheme.darkSecondarySurface
          : AppTheme.lightSecondarySurface,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkPrimaryGreen
                        : AppTheme.lightPrimary,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.tr('appName'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                      ),
                    ),
                    Text(
                      'Procurement AI',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 10,
              ),
              children: [
                _buildSidebarItem(
                  icon: Icons.dashboard,
                  title: state.isHubManager
                      ? state.tr('navHubDashboard')
                      : state.tr('navHome'),
                  index: 0,
                  isDark: isDark,
                ),
                _buildSidebarItem(
                  icon: Icons.storefront,
                  title: state.tr('navMarketplace'),
                  index: 1,
                  isDark: isDark,
                ),
                _buildSidebarItem(
                  icon: Icons.insights,
                  title: state.tr('navRegional'),
                  index: 2,
                  isDark: isDark,
                ),
                _buildSidebarItem(
                  icon: Icons.auto_awesome,
                  title: state.tr('navAiProcurement'),
                  index: 3,
                  isDark: isDark,
                  isAi: true,
                ),
                _buildSidebarItem(
                  icon: Icons.compare_arrows,
                  title: state.tr('navCompareCentres'),
                  index: 4,
                  isDark: isDark,
                ),
                _buildSidebarItem(
                  icon: Icons.menu_book,
                  title: state.tr('navHowToUse'),
                  index: 5,
                  isDark: isDark,
                ),
                _buildSidebarItem(
                  icon: Icons.person_outline,
                  title: state.tr('navProfile'),
                  index: 6,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  state.tr('sihTag'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppTheme.darkTextMuted
                        : AppTheme.lightTextMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Farm2Home v2.0 • SIH 2024',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.darkLightGreenAccent
                        : AppTheme.lightPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required int index,
    required bool isDark,
    bool isAi = false,
  }) {
    final isSelected = _currentIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        selected: isSelected,
        selectedTileColor: isAi
            ? (isDark
            ? AppTheme.darkAiPurple.withAlpha(40)
            : Colors.purple.shade50)
            : (isDark
            ? AppTheme.darkPrimaryGreen.withAlpha(60)
            : AppTheme.lightPrimary.withAlpha(30)),
        leading: Icon(
          icon,
          color: isSelected
              ? (isAi
              ? (isDark
              ? AppTheme.darkAiPurple
              : Colors.purple)
              : (isDark
              ? AppTheme.darkLightGreenAccent
              : AppTheme.lightPrimary))
              : (isDark
              ? AppTheme.darkTextMuted
              : AppTheme.lightTextMuted),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected
                ? FontWeight.bold
                : FontWeight.w500,
            color: isSelected
                ? (isDark
                ? AppTheme.darkTextPrimary
                : AppTheme.lightTextPrimary)
                : (isDark
                ? AppTheme.darkTextMuted
                : AppTheme.lightTextMuted),
          ),
        ),
        onTap: () {
          _onSelectTab(index);
        },
      ),
    );
  }

  Widget _buildMobileDrawer(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
  ) {
    final user = state.currentUser;
    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Drawer(
      backgroundColor: isDark ? AppTheme.darkBg : const Color(0xFFF9F6F0),
      child: SafeArea(
        child: Column(
          children: [
            // 1. TOP PROFILE HEADER (Avatar, Verified Badge, Name, Location)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: border, width: 0.8)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(
                      RealCropRepository.farmerProfilePath,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stackTrace) => CircleAvatar(
                        radius: 26,
                        backgroundColor: primary.withAlpha(30),
                        child: Icon(Icons.person, color: primary, size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? user.nameTa : user.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: const [
                            Icon(Icons.check_circle, size: 12, color: Color(0xFF2E7D32)),
                            SizedBox(width: 4),
                            Text(
                              'Verified Farmer',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 11, color: textMuted),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                '${user.district.isNotEmpty ? user.district : state.selectedDistrict}, Tamil Nadu',
                                style: TextStyle(fontSize: 11, color: textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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

            // 2. SCROLLABLE CATEGORIZED NAVIGATION ITEMS
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  // SECTION: FARM2HOME
                  _buildDrawerSectionHeader('FARM2HOME', textMuted),
                  _buildDrawerTile(
                    icon: Icons.home_outlined,
                    title: state.tr('navHome'),
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(0);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.storefront_outlined,
                    title: state.tr('navMarketplace'),
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(1);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.add_circle_outline,
                    title: state.isTamil ? 'விளைபொருள் விற்க' : 'Sell Produce',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterProduceScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.shopping_bag_outlined,
                    title: state.isTamil ? 'என் விளைபொருட்கள்' : 'My Produce',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyHarvestScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.calendar_today_outlined,
                    title: state.isTamil ? 'என் முன்பதிவுகள்' : 'My Bookings',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: state.isTamil ? 'வருமானம் & பட்டுவாடா' : 'Payments & Earnings',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),

                  const Divider(height: 20),

                  // SECTION: SERVICES
                  _buildDrawerSectionHeader('SERVICES', textMuted),
                  _buildDrawerTile(
                    icon: Icons.local_shipping_outlined,
                    title: state.isTamil ? 'ஸ்மார்ட் போக்குவரத்து' : 'Book Vehicle (Smart Logistics)',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SmartTransportationScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.store_mall_directory_outlined,
                    title: state.isTamil ? 'கொள்முதல் மையங்கள்' : 'Procurement Hubs',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HubDashboardScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.map_outlined,
                    title: state.isTamil ? 'வரைபடம் & மையங்கள்' : 'Hubs & Map',
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(7);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.timeline_outlined,
                    title: state.isTamil ? 'கொள்முதல் கண்காணிப்பு' : 'Procurement Tracking',
                    onTap: () {
                      Navigator.pop(context);
                      final activeBooking = state.currentActiveBooking ??
                          (state.bookings.isNotEmpty ? state.bookings.first : null) ??
                          SlotBooking(
                            bookingId: 'F2H-DEFAULT',
                            tokenNumber: '#TN-742',
                            farmerName: state.currentUser.name,
                            crop: 'Tomato',
                            quantityKg: 850,
                            location: '${state.currentUser.district} Hub',
                            centreName: 'APMC Market Yard',
                            centreAddress: 'Market Committee Complex, Main Road',
                            timeSlot: '09:00 AM - 11:00 AM',
                            vehicleType: 'Pickup Van (750kg - 1T)',
                            predictedPricePerKg: 34.0,
                            estimatedTotalAmount: 28900.0,
                            status: 'Confirmed',
                          );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProcurementTrackingScreen(booking: activeBooking)),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.bar_chart_rounded,
                    title: state.isTamil ? 'சந்தை விலை துடிப்பு' : 'Market Pulse & Prices',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PriceInsightsScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.nature_outlined,
                    title: state.isTamil ? 'பயிர் வாழ்க்கை சுழற்சி' : 'Crop Lifecycle',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CropLifecycleScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.camera_alt_outlined,
                    title: state.isTamil ? 'பயிர் நுண்ணறிவு ஆய்வு' : 'Crop Image Analysis',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CropAnalysisScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.auto_awesome,
                    title: state.tr('navAiProcurement'),
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(3);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.compare_arrows,
                    title: state.tr('navCompareCentres'),
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(4);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.calculate_outlined,
                    title: state.tr('profitCalculatorTitle'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfitCalculatorScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.menu_book_outlined,
                    title: state.tr('navHowToUse'),
                    onTap: () {
                      Navigator.pop(context);
                      _onSelectTab(5);
                    },
                    textPrimary: textPrimary,
                  ),

                  const Divider(height: 20),

                  // SECTION: SUPPORT
                  _buildDrawerSectionHeader('SUPPORT', textMuted),
                  _buildDrawerTile(
                    icon: Icons.notifications_none_rounded,
                    title: state.isTamil ? 'அறிவிப்புகள்' : 'Notifications',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      );
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.language,
                    title: state.tr('selectLanguage'),
                    onTap: () {
                      Navigator.pop(context);
                      LanguagePickerSheet.show(context);
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    title: state.isTamil ? 'இரவுப் பார்வை' : 'Dark Mode',
                    onTap: () {
                      state.toggleTheme();
                    },
                    textPrimary: textPrimary,
                  ),
                  _buildDrawerTile(
                    icon: Icons.help_outline_rounded,
                    title: state.isTamil ? 'உதவி & ஆதரவு' : 'Help & Support',
                    onTap: () {
                      Navigator.pop(context);
                      _launchHelpDesk();
                    },
                    textPrimary: textPrimary,
                  ),
                ],
              ),
            ),

            // 3. BOTTOM LOGOUT BUTTON
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await performAppLogout(context, state);
                  },
                  icon: const Icon(Icons.logout, size: 18, color: Color(0xFFC53030)),
                  label: Text(
                    state.tr('logout'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC53030),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFFDE8E8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDrawerSectionHeader(String title, Color textMuted) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  static Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color textPrimary,
  }) {
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: Icon(icon, size: 20, color: const Color(0xFF1B4D2E)),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      onTap: onTap,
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