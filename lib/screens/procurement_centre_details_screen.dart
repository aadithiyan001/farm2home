import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/vehicle_image_widget.dart';
import 'slot_booking_screen.dart';

class ProcurementCentreDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> centreData;
  final ProduceRegistration? registration;

  const ProcurementCentreDetailsScreen({
    super.key,
    required this.centreData,
    this.registration,
  });

  @override
  State<ProcurementCentreDetailsScreen> createState() => _ProcurementCentreDetailsScreenState();
}

class _ProcurementCentreDetailsScreenState extends State<ProcurementCentreDetailsScreen> {
  String _selectedSlot = '02:00 PM';

  // Hub Routine Availability Slots (Phase 11)
  final List<Map<String, dynamic>> _hubRoutines = [
    {'time': '08:00 AM', 'status': 'Available', 'color': Colors.green, 'isBookable': true},
    {'time': '09:00 AM', 'status': 'Available', 'color': Colors.green, 'isBookable': true},
    {'time': '10:00 AM', 'status': 'Limited', 'color': Colors.orange, 'isBookable': true},
    {'time': '11:00 AM', 'status': 'Full', 'color': Colors.red, 'isBookable': false},
    {'time': '02:00 PM', 'status': 'Available (Recommended)', 'color': Colors.green, 'isBookable': true},
    {'time': '03:00 PM', 'status': 'Limited', 'color': Colors.orange, 'isBookable': true},
    {'time': '04:00 PM', 'status': 'Available', 'color': Colors.green, 'isBookable': true},
  ];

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

    final String hubName = widget.centreData['name'] as String? ?? 'Erode Central Regulated Hub';
    final String address = widget.centreData['address'] as String? ?? 'Perundurai Road, Erode, Tamil Nadu';
    final String distance = '${widget.centreData['distanceKm'] ?? 12.3} km';
    final String operatingHours = widget.centreData['operatingHours'] as String? ?? '07:00 AM - 06:00 PM';

    final effectiveCrop = widget.registration?.crop ?? 'Tomato';
    final cropItem = MasterCropCatalogue.findByName(effectiveCrop);
    final double price = widget.centreData['price'] as double? ?? cropItem.basePricePerKg;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'மைய விவரங்கள்' : 'Hub Details',
            subtitle: hubName,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Hub Hero Card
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
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primary.withAlpha(isDark ? 40 : 25),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.storefront, color: primary, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hubName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  address,
                                  style: TextStyle(fontSize: 12, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMetricColumn('Distance', distance, textPrimary, textMuted),
                          Container(width: 1, height: 30, color: border),
                          _buildMetricColumn('Hours', operatingHours, textPrimary, textMuted),
                          Container(width: 1, height: 30, color: border),
                          _buildMetricColumn('Queue Turnaround', '15 mins', textPrimary, textMuted),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Services Provided at Hub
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
                        state.isTamil ? 'மையத்தில் கிடைக்கும் சேவைகள்' : 'Services & Infrastructure Available',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      const SizedBox(height: 12),
                      _buildServiceItem(
                        Icons.inventory_2_outlined,
                        state.isTamil ? 'விளைபொருள் கொள்முதல் & தொகுத்தல்' : 'Produce Collection & Aggregation',
                        'Direct gate entry with automated token verification.',
                        textPrimary,
                        textMuted,
                        primary,
                      ),
                      Divider(height: 16, color: border),
                      _buildServiceItem(
                        Icons.scale_outlined,
                        state.isTamil ? 'மின்னணு எடை & ஈரப்பதம் சரிபார்ப்பு' : 'Electronic Weighing & AI Moisture Grading',
                        'Precision moisture sensors & instant digital weighbridge receipt.',
                        textPrimary,
                        textMuted,
                        primary,
                      ),
                      Divider(height: 16, color: border),
                      _buildServiceItem(
                        Icons.ac_unit,
                        state.isTamil ? 'குளிர்சாதன சேமிப்பு கிடங்கு' : 'Cold Storage & Warehousing (2,500 MT)',
                        'Temperature controlled chamber for perishable lots.',
                        textPrimary,
                        textMuted,
                        primary,
                      ),
                      Divider(height: 16, color: border),
                      _buildServiceItem(
                        Icons.local_shipping_outlined,
                        state.isTamil ? 'போக்குவரத்து வசதி & வாகன நிறுத்தம்' : 'Transport Access & Fleet Yard',
                        'Direct access for mini-trucks, tractors, and multi-axle freight.',
                        textPrimary,
                        textMuted,
                        primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ====================================================
                // HUB ROUTINES / AVAILABILITY SECTION (Phase 11)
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.isTamil ? 'இன்றைய கொள்முதல் நேரங்கள்' : "Today's Routine & Slot Availability",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Live Intake',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.isTamil
                            ? 'தேவையான நேரத்தை தேர்வு செய்து கொள்முதலை உறுதிப்படுத்தவும். (நிறைந்த நேரங்கள் முடக்கப்பட்டுள்ளன)'
                            : 'Select your preferred intake slot. Full slots cannot be booked.',
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _hubRoutines.map((routine) {
                          final String time = routine['time'] as String;
                          final String status = routine['status'] as String;
                          final Color statusColor = routine['color'] as Color;
                          final bool isBookable = routine['isBookable'] as bool;
                          final bool isSelected = _selectedSlot == time;

                          return InkWell(
                            onTap: isBookable
                                ? () {
                                    setState(() {
                                      _selectedSlot = time;
                                    });
                                  }
                                : () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.isTamil
                                              ? '$time நேரம் நிறைந்துள்ளது. தயவுசெய்து வேறு நேரத்தை தேர்வு செய்யவும்.'
                                              : '$time slot is full. Please pick an available slot.',
                                        ),
                                        backgroundColor: Colors.red.shade700,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primary.withValues(alpha: 0.15)
                                    : (isBookable
                                        ? (isDark ? AppTheme.darkCardSurface : AppTheme.lightSecondarySurface)
                                        : Colors.grey.withValues(alpha: 0.1)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? primary
                                      : (isBookable ? border : Colors.grey.withValues(alpha: 0.3)),
                                  width: isSelected ? 1.8 : 0.8,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        time,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isBookable ? textPrimary : Colors.grey,
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 4),
                                        Icon(Icons.check_circle, size: 14, color: primary),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    status,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Available Transport Fleet at Hub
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
                        state.isTamil ? 'மையத்தில் இணைக்கப்பட்ட வாகனங்கள்' : 'Transport Fleet Available at this Hub',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildVehicleFleetItem(
                              'mini_truck',
                              'Mini Truck',
                              '750 kg',
                              textPrimary,
                              textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildVehicleFleetItem(
                              'light_truck',
                              'Light Truck',
                              '1,500 kg',
                              textPrimary,
                              textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildVehicleFleetItem(
                              'tractor',
                              'Agri Tractor',
                              '5,000 kg',
                              textPrimary,
                              textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Primary CTA: Book Slot
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final reg = widget.registration ??
                          ProduceRegistration(
                            farmerName: state.currentUser.name,
                            crop: effectiveCrop,
                            quantityKg: 500.0,
                            location: state.selectedDistrict,
                          );

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SlotBookingScreen(
                            registration: reg,
                            centreName: hubName,
                            centreAddress: address,
                            predictedPricePerKg: price,
                            initialSlot: _selectedSlot,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBtnBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      state.isTamil
                          ? '$_selectedSlot நேரத்தை முன்பதிவு செய்க'
                          : 'Book Intake Slot at $_selectedSlot',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value, Color textPrimary, Color textMuted) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: textMuted)),
      ],
    );
  }

  Widget _buildServiceItem(
    IconData icon,
    String title,
    String desc,
    Color textPrimary,
    Color textMuted,
    Color primary,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 11, color: textMuted)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleFleetItem(
    String vehicleId,
    String title,
    String capacity,
    Color textPrimary,
    Color textMuted,
  ) {
    return Column(
      children: [
        VehicleImageWidget(
          vehicleType: vehicleId,
          height: 64,
          borderRadius: 8,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          capacity,
          style: TextStyle(fontSize: 10, color: textMuted),
        ),
      ],
    );
  }
}
