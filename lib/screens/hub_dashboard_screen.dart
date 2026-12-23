import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

import 'slot_booking_screen.dart';
import 'maps_tracking_screen.dart';
import 'routes_screen.dart';
import 'procurement_tracking_screen.dart';

class HubDashboardScreen extends StatefulWidget {
  final bool isEmbedded;

  const HubDashboardScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  State<HubDashboardScreen> createState() => _HubDashboardScreenState();
}

class _HubDashboardScreenState extends State<HubDashboardScreen> {
  final List<Map<String, dynamic>> _incomingLots = [
    {
      'token': 'F2H-ERD-8420',
      'farmer': 'Demo Farmer 1',
      'crop': 'Tomato',
      'quantity': '850 kg',
      'slot': '2:00 PM - 3:00 PM',
      'vehicle': 'Tata Ace (TN-33-AU-4521)',
      'status': 'Gate Verified',
      'statusColor': Colors.blue,
      'aiGrade': 'Grade A (Moisture 88%)',
      'payout': '₹23,800',
      'dbtStatus': 'Ready for DBT',
    },
    {
      'token': 'F2H-ERD-9104',
      'farmer': 'Demo Farmer 2',
      'crop': 'Turmeric',
      'quantity': '1,200 kg',
      'slot': '12:00 PM - 1:00 PM',
      'vehicle': 'Tractor (TN-33-E-1049)',
      'status': 'Weighed & Completed',
      'statusColor': Colors.green,
      'aiGrade': 'Grade A+ (Curcumin 4.8%)',
      'payout': '₹1,70,400',
      'dbtStatus': 'DBT Credited',
    },
    {
      'token': 'F2H-ERD-7329',
      'farmer': 'Demo Farmer 3',
      'crop': 'Onion',
      'quantity': '650 kg',
      'slot': '3:00 PM - 4:00 PM',
      'vehicle': 'Tata Ace (TN-48-B-3102)',
      'status': 'In Transit',
      'statusColor': Colors.orange,
      'aiGrade': 'Pending Scan',
      'payout': '₹22,100',
      'dbtStatus': 'Pending Arrival',
    },
  ];

  void _triggerDbtAction(BuildContext context, Map<String, dynamic> lot, FarmFlowState state) {
    setState(() {
      lot['dbtStatus'] = 'DBT Credited';
      lot['status'] = 'Weighed & Completed';
      lot['statusColor'] = Colors.green;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.isTamil
              ? '${lot['farmer']} அவர்களின் வங்கி கணக்கிற்கு ${lot['payout']} DBT மூலம் வெற்றிகரமாக செலுத்தப்பட்டது!'
              : 'Direct Bank Transfer of ${lot['payout']} initiated to ${lot['farmer']} successfully!',
        ),
        backgroundColor: const Color(0xFF388E3C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final body = state.isHubManager
        ? _buildManagerBody(state, isDark)
        : _buildFarmerHubBody(state, isDark);

    if (widget.isEmbedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isHubManager
              ? (state.isTamil ? 'மண்டி மேலாளர் கட்டுப்பாட்டகம்' : 'APMC Hub Operations')
              : (state.isTamil ? 'மண்டி கொள்முதல் மையங்கள்' : 'APMC Mandi Hubs'),
        ),
      ),
      body: body,
    );
  }

  Widget _buildManagerBody(FarmFlowState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hub Header Banner
          _buildHubHeader(state, isDark),
          const SizedBox(height: 16),

          // Real-Time Queue & Capacity KPI Cards
          _buildHubKpiGrid(state, isDark),
          const SizedBox(height: 18),

          // Active Queue Alert Banner
          _buildQueueAlertBanner(state, isDark),
          const SizedBox(height: 18),

          // Incoming Lots Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.tr('activeLots'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                ),
              ),
              Text(
                '${_incomingLots.length} Active Today',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Incoming Lots List
          ..._incomingLots.map((lot) {
            return _buildLotCard(context, lot, state, isDark);
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFarmerHubBody(FarmFlowState state, bool isDark) {
    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final activeBooking = state.currentActiveBooking;

    final mandis = [
      {
        'id': 'ERD-01',
        'name': 'Erode Regulated Market (ஈரோடு)',
        'address': 'Perundurai Road, Erode',
        'turnaround': '18 min avg wait',
        'status': 'Smooth Traffic',
        'statusColor': Colors.green,
        'bays': '4 of 4 Bays Active',
        'crops': 'Turmeric, Maize, Sesame, Paddy',
        'timing': '06:00 AM - 07:00 PM',
      },
      {
        'id': 'CBE-01',
        'name': 'Coimbatore Central Mandi (கோவை)',
        'address': 'Mettupalayam Road, Coimbatore',
        'turnaround': '25 min avg wait',
        'status': 'Moderate Congestion',
        'statusColor': Colors.orange,
        'bays': '3 of 4 Bays Active',
        'crops': 'Tomato, Onion, Banana, Vegetables',
        'timing': '05:30 AM - 08:00 PM',
      },
      {
        'id': 'SLM-01',
        'name': 'Salem Turmeric Hub (சேலம்)',
        'address': 'Attur Main Road, Salem',
        'turnaround': '12 min avg wait',
        'status': 'Fast Intake',
        'statusColor': Colors.green,
        'bays': '3 of 3 Bays Active',
        'crops': 'Turmeric, Millets, Tapioca',
        'timing': '06:00 AM - 06:30 PM',
      },
      {
        'id': 'TPR-01',
        'name': 'Tiruppur APMC Centre (திருப்பூர்)',
        'address': 'Kangeyam Road, Tiruppur',
        'turnaround': '20 min avg wait',
        'status': 'Normal Flow',
        'statusColor': Colors.blue,
        'bays': '2 of 3 Bays Active',
        'crops': 'Cotton, Coconut, Maize',
        'timing': '06:30 AM - 06:00 PM',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1B4D2E), const Color(0xFF0F311D)]
                    : [const Color(0xFF2E7D32), const Color(0xFF1B5E20)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.storefront, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isTamil ? 'அரசு APMC மண்டி மையங்கள்' : 'Official APMC Mandi Network',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        state.isTamil
                            ? 'நேரடி எடைமேடை, தரமான AI சோதனை & 2 மணி நேரத்தில் DBT வரவு'
                            : 'Digital intake, automated weighbridge & DBT payment in 2 hrs',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withAlpha(220),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Action Shortcuts
          Row(
            children: [
              Expanded(
                child: _buildHubActionTile(
                  icon: Icons.event_available,
                  label: state.isTamil ? 'முன்பதிவு' : 'Book Slot',
                  color: Colors.green,
                  isDark: isDark,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  onTap: () {
                    final sampleReg = state.currentProduce ??
                        ProduceRegistration(
                          farmerName: state.currentUser.name,
                          crop: 'Tomato',
                          quantityKg: 500,
                          location: 'Erode',
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SlotBookingScreen(
                          registration: sampleReg,
                          centreName: 'Erode Regulated Market',
                          predictedPricePerKg: 28.0,
                          initialSlot: '2:00 PM - 3:00 PM',
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHubActionTile(
                  icon: Icons.map_outlined,
                  label: state.isTamil ? 'மண்டி வரைபடம்' : 'Mandi Maps',
                  color: Colors.teal,
                  isDark: isDark,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MapsTrackingScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildHubActionTile(
                  icon: Icons.alt_route,
                  label: state.isTamil ? 'வாகன வழி' : 'Routes',
                  color: Colors.blue,
                  isDark: isDark,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RoutesScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Active Gate Pass Section
          Text(
            state.isTamil ? 'உங்கள் நேரடி மண்டி டோக்கன்' : 'Active Mandi Gate Pass',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (activeBooking != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primary.withAlpha(120), width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: primary.withAlpha(isDark ? 50 : 25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          activeBooking.tokenNumber,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(isDark ? 40 : 20),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.green, width: 0.8),
                        ),
                        child: const Text(
                          'CONFIRMED',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${activeBooking.crop} • ${activeBooking.quantityKg.toStringAsFixed(0)} kg',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${activeBooking.centreName} • ${activeBooking.timeSlot}',
                    style: TextStyle(fontSize: 12, color: textMuted),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProcurementTrackingScreen(booking: activeBooking),
                          ),
                        );
                      },
                      icon: const Icon(Icons.qr_code, size: 16),
                      label: Text(state.isTamil ? 'அனுமதிச்சீட்டை பார்க்க' : 'View Digital Gate Pass & Live Queue'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: BorderSide(color: primary),
                        minimumSize: const Size.fromHeight(38),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Icon(Icons.confirmation_number_outlined, color: textMuted, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.isTamil
                          ? 'தற்போது செயலில் உள்ள டோக்கன் இல்லை. வரிசையை தவிர்க்க நேர இடைவெளியை முன்பதிவு செய்யவும்.'
                          : 'No active intake token. Book a digital weighbridge slot to skip manual queues.',
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Mandi Directory Header
          Text(
            state.isTamil ? 'அருகிலுள்ள கொள்முதல் மையங்கள்' : 'Nearby APMC Procurement Hubs',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Mandi List
          ...mandis.map((mandi) {
            final statusColor = mandi['statusColor'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mandi['name'] as String,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              mandi['address'] as String,
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(isDark ? 40 : 20),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: statusColor, width: 0.8),
                        ),
                        child: Text(
                          mandi['status'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 14, color: textMuted),
                      const SizedBox(width: 4),
                      Text(
                        mandi['turnaround'] as String,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                      ),
                      const SizedBox(width: 14),
                      Icon(Icons.meeting_room_outlined, size: 14, color: textMuted),
                      const SizedBox(width: 4),
                      Text(
                        mandi['bays'] as String,
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.eco_outlined, size: 14, color: textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Crops: ${mandi['crops']}',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14, color: textMuted),
                          const SizedBox(width: 4),
                          Text(
                            mandi['timing'] as String,
                            style: TextStyle(fontSize: 11, color: textMuted),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final sampleReg = state.currentProduce ??
                              ProduceRegistration(
                                farmerName: state.currentUser.name,
                                crop: 'Tomato',
                                quantityKg: 500,
                                location: mandi['address'] as String,
                              );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SlotBookingScreen(
                                registration: sampleReg,
                                centreName: mandi['name'] as String,
                                centreAddress: mandi['address'] as String,
                                predictedPricePerKg: 28.0,
                                initialSlot: '2:00 PM - 3:00 PM',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          minimumSize: const Size(0, 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          state.isTamil ? 'இங்கு முன்பதிவு' : 'Book Here',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHubActionTile({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(isDark ? 40 : 25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHubHeader(FarmFlowState state, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade700.withAlpha(isDark ? 40 : 25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.admin_panel_settings,
              color: Colors.amber.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('hubDashboardTitle'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.tr('hubSubtitle'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHubKpiGrid(FarmFlowState state, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;

        return Column(
          children: [
            Row(
              children: [
                _buildKpiCard(
                  width: cardWidth,
                  icon: Icons.local_shipping_outlined,
                  color: Colors.blue,
                  title: state.tr('liveArrivals'),
                  value: '14 Vehicles',
                  subtitle: '5 in inspection bay',
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildKpiCard(
                  width: cardWidth,
                  icon: Icons.hourglass_bottom,
                  color: Colors.green,
                  title: state.tr('queueCongestion'),
                  value: '18 mins avg',
                  subtitle: 'Smooth turnaround',
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildKpiCard(
                  width: cardWidth,
                  icon: Icons.scale,
                  color: isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
                  title: state.tr('todayIntake'),
                  value: '18.4 Tons',
                  subtitle: 'Target: 25 Tons',
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildKpiCard(
                  width: cardWidth,
                  icon: Icons.pie_chart,
                  color: Colors.purple,
                  title: state.tr('capacityUtil'),
                  value: '73.6%',
                  subtitle: 'Storage capacity ok',
                  isDark: isDark,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required double width,
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String subtitle,
    required bool isDark,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueAlertBanner(FarmFlowState state, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50.withAlpha(isDark ? 30 : 150),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.amber.shade700.withAlpha(100),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade800, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              state.tr('alertQueue'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLotCard(
    BuildContext context,
    Map<String, dynamic> lot,
    FarmFlowState state,
    bool isDark,
  ) {
    final statusColor = lot['statusColor'] as Color;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Token: ${lot['token']}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(isDark ? 40 : 20),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor, width: 0.8),
                  ),
                  child: Text(
                    lot['status'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${lot['crop']} • ${lot['quantity']}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Farmer: ${lot['farmer']} • Slot: ${lot['slot']}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Vehicle: ${lot['vehicle']}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
            const Divider(height: 18),

            // AI Grade & DBT Payout Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AI Grade Scan:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(
                      lot['aiGrade'] as String,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Payout Realization:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(
                      lot['payout'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF388E3C),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Officer Action Button
            if (lot['dbtStatus'] == 'Ready for DBT')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _triggerDbtAction(context, lot, state),
                  icon: const Icon(Icons.payment, size: 16),
                  label: Text(state.tr('triggerDbt')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    minimumSize: const Size.fromHeight(38),
                  ),
                ),
              )
            else if (lot['dbtStatus'] == 'DBT Credited')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.green.shade50.withAlpha(isDark ? 30 : 200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'DBT Payout Transferred to Bank Account',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.greenAccent : Colors.green.shade800,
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
