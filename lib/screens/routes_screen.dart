import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'maps_tracking_screen.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  int _selectedFilterTab = 0; // 0: All, 1: Morning, 2: Afternoon

  final List<Map<String, dynamic>> _scheduledRoutes = [
    {
      'id': 'RT-ERD-101',
      'title': 'Perundurai West – Erode Hub Corridor',
      'titleTa': 'பெருந்துறை மேற்கு – ஈரோடு மையம் வழித்தடம்',
      'origin': 'Perundurai West Cluster (4 Farms)',
      'originTa': 'பெருந்துறை மேற்கு மண்டலம் (4 பண்ணைகள்)',
      'destination': 'Erode Central Regulated Hub (Gate 2)',
      'destinationTa': 'ஈரோடு மத்திய ஒழுங்குமுறை விற்பனைக்கூடம்',
      'vehicle': 'Tata Ace Mini Truck (TN-33-AU-4521)',
      'driver': 'Ramesh Kumar',
      'driverPhone': null,
      'departure': 'Tomorrow, 06:30 AM',
      'eta': '07:15 AM (45 mins)',
      'isMorning': true,
      'capacityKg': 1000.0,
      'bookedKg': 750.0,
      'farmersCount': 3,
      'costPerFarmer': 350.0,
      'savingsPercent': 40,
      'status': 'Open for Aggregation',
      'statusColor': Colors.green,
    },
    {
      'id': 'RT-ERD-102',
      'title': 'Modakkurichi – Erode Hub Express',
      'titleTa': 'மொடக்குறிச்சி – ஈரோடு விரைவு வழித்தடம்',
      'origin': 'Modakkurichi Intake Point',
      'originTa': 'மொடக்குறிச்சி பகுதி',
      'destination': 'Erode Regulated Hub Complex',
      'destinationTa': 'ஈரோடு ஒழுங்குமுறை வளாகம்',
      'vehicle': 'Mahindra Bolero Maxi (TN-33-BX-8902)',
      'driver': 'Ganesan P',
      'driverPhone': null,
      'departure': 'Tomorrow, 08:00 AM',
      'eta': '08:40 AM (40 mins)',
      'isMorning': true,
      'capacityKg': 1750.0,
      'bookedKg': 1200.0,
      'farmersCount': 4,
      'costPerFarmer': 420.0,
      'savingsPercent': 45,
      'status': 'Filling Fast',
      'statusColor': Colors.orange,
    },
    {
      'id': 'RT-TPR-201',
      'title': 'Kangeyam – Tiruppur Agri Hub',
      'titleTa': 'காங்கேயம் – திருப்பூர் வேளாண் மையம்',
      'origin': 'Kangeyam Coconut & Grain Cluster',
      'originTa': 'காங்கேயம் வேளாண் பகுதி',
      'destination': 'Tiruppur Agri Procurement Hub',
      'destinationTa': 'திருப்பூர் கொள்முதல் மையம்',
      'vehicle': 'Eicher Pro 6-Wheeler (TN-39-AZ-1142)',
      'driver': 'Murugesan K',
      'driverPhone': null,
      'departure': 'Today, 02:00 PM',
      'eta': '03:10 PM (70 mins)',
      'isMorning': false,
      'capacityKg': 4000.0,
      'bookedKg': 3100.0,
      'farmersCount': 6,
      'costPerFarmer': 650.0,
      'savingsPercent': 50,
      'status': 'Confirmed Route',
      'statusColor': Colors.blue,
    },
    {
      'id': 'RT-BHV-301',
      'title': 'Bhavani River Basin – Perundurai APMC',
      'titleTa': 'பவானி ஆற்றுப்படுகை – பெருந்துறை ஒழுங்குமுறைக்கூடம்',
      'origin': 'Bhavani Vegetable Farmers Union',
      'originTa': 'பவானி காய்கறி விவசாயிகள் சங்கம்',
      'destination': 'Perundurai APMC Complex',
      'destinationTa': 'பெருந்துறை ஒழுங்குமுறை கூடம்',
      'vehicle': 'Tata 407 (TN-33-C-9842)',
      'driver': 'Route Driver 4',
      'driverPhone': null,
      'departure': 'Today, 03:30 PM',
      'eta': '04:15 PM (45 mins)',
      'isMorning': false,
      'capacityKg': 2500.0,
      'bookedKg': 1900.0,
      'farmersCount': 4,
      'costPerFarmer': 400.0,
      'savingsPercent': 38,
      'status': 'Open for Aggregation',
      'statusColor': Colors.green,
    },
  ];

  Future<void> _callDriver(String? phone) async {
    final cleaned = phone?.trim() ?? '';
    if (cleaned.isEmpty) return;
    final uri = Uri.parse('tel:${cleaned.replaceAll(' ', '')}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('[RoutesScreen] Call error: $e');
    }
  }

  void _joinRoute(BuildContext context, Map<String, dynamic> route, FarmFlowState state) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.isTamil
              ? '${route['id']} வழித்தடத்தில் உங்கள் விளைபொருள் வெற்றிகரமாக இணைக்கப்பட்டது! ஓட்டுநர்: ${route['driver']}'
              : 'Successfully joined ${route['id']}! Driver ${route['driver']} notified for consignment aggregation.',
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final filteredRoutes = _scheduledRoutes.where((r) {
      if (_selectedFilterTab == 1) return r['isMorning'] == true;
      if (_selectedFilterTab == 2) return r['isMorning'] == false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('routesTitle')),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: state.tr('viewRouteMap'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapsTrackingScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Intro Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B2A1E) : const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : Colors.green.shade200,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.local_shipping, color: primary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'கூட்டு போக்குவரத்து & சேமிப்பு' : 'Cluster Shared Transport',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.isTamil
                              ? 'ஒரே வழித்தட விவசாயிகளுடன் இணைந்து 40% வரை எரிபொருள் செலவை சேமித்திடுங்கள்.'
                              : 'Pool logistics with neighboring farmers and save up to 40% on APMC transport costs.',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Filter Tabs (All / Morning / Afternoon)
            Row(
              children: [
                _buildFilterChip(0, state.isTamil ? 'அனைத்து வழிகள்' : 'All Routes', isDark, primary),
                const SizedBox(width: 8),
                _buildFilterChip(1, state.isTamil ? 'காலை புறப்பாடு' : 'Morning', isDark, primary),
                const SizedBox(width: 8),
                _buildFilterChip(2, state.isTamil ? 'மதிய புறப்பாடு' : 'Afternoon', isDark, primary),
              ],
            ),

            const SizedBox(height: 16),

            // Routes List or Useful Empty State
            if (filteredRoutes.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(Icons.route_outlined, size: 48, color: textMuted),
                    const SizedBox(height: 12),
                    Text(
                      state.tr('noRoutesFound'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: textMuted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isTamil ? 'பிற நேரங்களைத் தேர்ந்தெடுக்கவும்.' : 'Try changing your schedule filter tab.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
              )
            else
              ...filteredRoutes.map((route) {
                final double capacity = route['capacityKg'] as double;
                final double booked = route['bookedKg'] as double;
                final double percent = (booked / capacity).clamp(0.0, 1.0);
                final Color statusColor = route['statusColor'] as Color;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: Route ID and Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              route['id'] as String,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: primary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                route['status'] as String,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Title
                        Text(
                          state.isTamil ? route['titleTa'] as String : route['title'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Route Points: Origin -> Destination
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                const Icon(Icons.trip_origin, size: 14, color: Colors.green),
                                Container(width: 2, height: 22, color: Colors.grey.shade400),
                                const Icon(Icons.location_on, size: 14, color: Colors.red),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.isTamil ? route['originTa'] as String : route['origin'] as String,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state.isTamil ? route['destinationTa'] as String : route['destination'] as String,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 20),

                        // Logistics Details Grid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildInfoCol(Icons.schedule, 'Departure', route['departure'] as String, textPrimary, textMuted),
                            _buildInfoCol(Icons.timelapse, 'Transit ETA', route['eta'] as String, textPrimary, textMuted),
                            _buildInfoCol(Icons.savings_outlined, 'Savings', '${route['savingsPercent']}% fuel', Colors.green, textMuted),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Vehicle & Driver Row
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkSecondarySurface : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.drive_eta, size: 16, color: Colors.blue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${route['vehicle']} • ${route['driver']}',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if ((route['driverPhone'] as String?)?.trim().isNotEmpty == true)
                                InkWell(
                                  onTap: () => _callDriver(route['driverPhone'] as String?),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.green.shade300),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.phone, size: 12, color: Colors.green.shade800),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Call',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade800),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Capacity Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Load: ${booked.toInt()}/${capacity.toInt()} kg (${route['farmersCount']} Farmers)',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                            Text(
                              '₹${(route['costPerFarmer'] as double).toStringAsFixed(0)} / farmer',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percent,
                            minHeight: 6,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              percent > 0.85 ? Colors.orange : Colors.green,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Action Buttons: Join Route & View on Map
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                icon: const Icon(Icons.group_add, size: 16),
                                label: Text(state.tr('joinRoute'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                onPressed: () => _joinRoute(context, route, state),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.map, size: 16),
                              label: Text(state.isTamil ? 'வரைபடம்' : 'Map', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MapsTrackingScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label, bool isDark, Color primary) {
    final isSelected = _selectedFilterTab == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
        ),
      ),
      selected: isSelected,
      selectedColor: primary,
      onSelected: (_) {
        setState(() {
          _selectedFilterTab = index;
        });
      },
    );
  }

  Widget _buildInfoCol(IconData icon, String label, String value, Color valColor, Color labelColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: labelColor),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 10, color: labelColor)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: valColor)),
      ],
    );
  }
}
