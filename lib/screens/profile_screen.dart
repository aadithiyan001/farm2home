import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/demo_mode_widgets.dart';
import 'edit_profile_screen.dart';
import 'my_bookings_screen.dart';
import 'my_harvest_screen.dart';
import 'notifications_screen.dart';
import 'payment_status_screen.dart';

// ============================================================
// FARMER PROFILE SCREEN — Farm2Home
// Matches Screenshot 12: Hero header, stats row, farm &
// cultivation details, main crops, and direct profile editing.
// ============================================================

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onClose;

  const ProfileScreen({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final user = state.currentUser;
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ====================================================
              // 1. TOP BAR (Close Button + Title + Edit Button)
              // ====================================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close, size: 26, color: textPrimary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (onClose != null) {
                        onClose!();
                      } else if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  Text(
                    state.isCustomer
                        ? (state.isTamil ? 'வாடிக்கையாளர் சுயவிவரம்' : 'Customer Profile')
                        : state.isGuest
                            ? (state.isTamil ? 'விருந்தினர் சுயவிவரம்' : 'Guest Profile')
                            : (state.isTamil ? 'விவசாயி சுயவிவரம்' : 'Farmer Profile'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      if (state.isGuest) {
                        showGuestLoginPrompt(
                          context,
                          state,
                          actionName: state.isTamil
                              ? 'சுயவிவரத்தைத் திருத்த'
                              : 'edit a profile',
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      );
                    },
                    icon: const Icon(Icons.edit, size: 16, color: Color(0xFF1B4D2E)),
                    label: Text(
                      state.isTamil ? 'திருத்து' : 'Edit',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4D2E),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      backgroundColor: const Color(0xFFE8F5E9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ====================================================
              // 2. FARMER PROFILE HERO CARD (Photo, Verified, Name, Location)
              // ====================================================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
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
                    // Farmer Circular Avatar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(
                        RealCropRepository.farmerProfilePath,
                        width: 62,
                        height: 62,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => CircleAvatar(
                          radius: 31,
                          backgroundColor: primary.withAlpha(30),
                          child: Icon(Icons.person, color: primary, size: 32),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  state.isTamil ? user.nameTa : user.name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.eco, size: 16, color: Color(0xFF2E7D32)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: const [
                              Icon(Icons.check_circle, size: 13, color: Color(0xFF2E7D32)),
                              SizedBox(width: 3),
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
                              Icon(Icons.location_on, size: 12, color: textMuted),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  '${user.district.isNotEmpty ? user.district : state.selectedDistrict}, Tamil Nadu',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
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

              const SizedBox(height: 14),

              // ====================================================
              // 3. STATS ROW (Farm Size • Rating • Experience)
              // ====================================================
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: state.isTamil ? 'பண்ணை அளவு' : 'Farm Size',
                      value: user.farmSize,
                      cardBg: cardBg,
                      border: border,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatCard(
                      title: state.isTamil ? 'மதிப்பீடு' : 'Rating',
                      value: '${user.rating} ★',
                      subvalue: '(${user.reviewCount} revs)',
                      cardBg: cardBg,
                      border: border,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatCard(
                      title: state.isTamil ? 'அனுபவம்' : 'Experience',
                      value: '${user.experienceYears} Yrs',
                      cardBg: cardBg,
                      border: border,
                      textPrimary: textPrimary,
                      textMuted: textMuted,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ====================================================
              // 4. FARM & CULTIVATION DETAILS CARD
              // ====================================================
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
                      state.isTamil ? 'பண்ணை & சாகுபடி தகவல்' : 'Farm & Cultivation Information',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.layers_outlined, size: 16, color: Color(0xFF1B4D2E)),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil ? 'மண் வகை: ' : 'Soil Type: ',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textMuted),
                        ),
                        Expanded(
                          child: Text(
                            user.soilType,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.water_drop_outlined, size: 16, color: Color(0xFF1B4D2E)),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil ? 'பாசனம்: ' : 'Irrigation: ',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textMuted),
                        ),
                        Expanded(
                          child: Text(
                            user.irrigationType,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.isTamil ? 'முதன்மை பயிர்கள்:' : 'Main Crops:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: user.mainCrops.map((cropName) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CropImageWidget(
                              cropName: cropName,
                              size: 44,
                              borderRadius: 8,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ====================================================
              // 5. MENU SHORTCUTS LIST
              // ====================================================

              // My Produce
              _buildMenuItem(
                icon: Icons.shopping_bag_outlined,
                title: state.isTamil ? 'எனது விளைபொருட்கள்' : 'My Produce',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyHarvestScreen()),
                  );
                },
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              // My Bookings
              _buildMenuItem(
                icon: Icons.calendar_today_outlined,
                title: state.isTamil ? 'எனது முன்பதிவுகள்' : 'My Bookings',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                  );
                },
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              // Payments & Earnings
              _buildMenuItem(
                icon: Icons.account_balance_wallet_outlined,
                title: state.isTamil ? 'கொடுப்பனவுகள் & வருமானம்' : 'Payments & Earnings',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
                  );
                },
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              // Notifications
              _buildMenuItem(
                icon: Icons.notifications_none_rounded,
                title: state.isTamil ? 'அறிவிப்புகள்' : 'Notifications',
                hasNotificationBadge: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              // Settings
              _buildMenuItem(
                icon: Icons.settings_outlined,
                title: state.isTamil ? 'அமைப்புகள்' : 'Settings',
                onTap: () => _openSettingsSheet(context, state),
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              // Help & Support
              _buildMenuItem(
                icon: Icons.help_outline_rounded,
                title: state.isTamil ? 'உதவி & ஆதரவு' : 'Help & Support',
                onTap: () => _launchHelpSupport(context),
                cardBg: cardBg,
                border: border,
                textPrimary: textPrimary,
              ),

              const SizedBox(height: 18),

              // ====================================================
              // 6. SOFT-RED LOGOUT BUTTON
              // ====================================================
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => _handleLogout(context, state),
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
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildStatCard({
    required String title,
    required String value,
    String? subvalue,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
          if (subvalue != null) ...[
            const SizedBox(height: 2),
            Text(subvalue, style: TextStyle(fontSize: 9, color: textMuted)),
          ],
        ],
      ),
    );
  }

  static Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    bool hasNotificationBadge = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.8),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        leading: Icon(icon, size: 20, color: const Color(0xFF1B4D2E)),
        title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasNotificationBadge)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
              ),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _openSettingsSheet(BuildContext context, FarmFlowState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.isTamil ? 'அமைப்புகள்' : 'Settings',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.language, color: Color(0xFF1B4D2E)),
                title: Text(state.isTamil ? 'மொழி மாற்றம்' : 'Language'),
                subtitle: Text(state.currentLanguageDisplayName),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  LanguagePickerSheet.show(context);
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined, color: Color(0xFF1B4D2E)),
                title: Text(state.isTamil ? 'இரவுப் பார்வை' : 'Dark Mode'),
                value: state.isDarkMode,
                activeThumbColor: const Color(0xFF1B4D2E),
                onChanged: (_) => state.toggleTheme(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchHelpSupport(BuildContext context) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '18001801551');
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (_) {}
  }

  Future<void> _handleLogout(BuildContext context, FarmFlowState state) async {
    await performAppLogout(context, state);
  }
}
