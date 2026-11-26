import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../models/recommendation_model.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import 'vehicle_booking_screen.dart';

class SlotBookingScreen extends StatefulWidget {
  final ProduceRegistration? registration;
  final ProcurementRecommendation? recommendation;
  final String? centreName;
  final String? centreAddress;
  final double? predictedPricePerKg;
  final String? initialSlot;
  final String? lotId;

  const SlotBookingScreen({
    super.key,
    this.registration,
    this.recommendation,
    this.centreName,
    this.centreAddress,
    this.predictedPricePerKg,
    this.initialSlot,
    this.lotId,
  });

  @override
  State<SlotBookingScreen> createState() => _SlotBookingScreenState();
}

class _SlotBookingScreenState extends State<SlotBookingScreen> {
  late String _selectedSlot;
  int _selectedDateOffset = 0; // 0: Today, 1: Tomorrow, 2: Day After

  String get effectiveCentreName =>
      widget.centreName ??
      widget.recommendation?.recommendedCentre.name ??
      'Erode Central Regulated Hub';

  String get effectiveCentreAddress =>
      widget.centreAddress ??
      widget.recommendation?.recommendedCentre.address ??
      'Gate 2, Perundurai Road Agro Complex, Erode, Tamil Nadu';

  double get effectivePricePerKg =>
      widget.predictedPricePerKg ??
      widget.recommendation?.predictedPricePerKg ??
      28.0;

  final List<Map<String, dynamic>> _slots = [
    {'time': '08:00 AM - 09:00 AM', 'status': 'Available', 'color': Colors.green, 'isFull': false},
    {'time': '09:00 AM - 10:00 AM', 'status': 'Available', 'color': Colors.green, 'isFull': false},
    {'time': '10:00 AM - 11:00 AM', 'status': 'Limited', 'color': Colors.orange, 'isFull': false},
    {'time': '11:00 AM - 12:00 PM', 'status': 'Full', 'color': Colors.red, 'isFull': true},
    {'time': '02:00 PM - 03:00 PM', 'status': 'Recommended', 'color': Colors.green, 'isFull': false},
    {'time': '03:00 PM - 04:00 PM', 'status': 'Limited', 'color': Colors.orange, 'isFull': false},
    {'time': '04:00 PM - 05:00 PM', 'status': 'Available', 'color': Colors.green, 'isFull': false},
  ];

  @override
  void initState() {
    super.initState();
    _selectedSlot = widget.initialSlot ??
        widget.recommendation?.recommendedSlot ??
        '02:00 PM - 03:00 PM';
  }

  DateTime get selectedDate =>
      DateTime.now().add(Duration(days: _selectedDateOffset));

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]}, ${d.year}';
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

    final reg = widget.registration ??
        state.currentProduce ??
        ProduceRegistration(
          farmerName: state.currentUser.name.isNotEmpty ? state.currentUser.name : 'Murugan Velu',
          crop: 'Tomato',
          quantityKg: 500,
          location: state.currentUser.location.isNotEmpty ? state.currentUser.location : 'Erode',
        );
    final photoEntry = RealCropRepository.getCropEntry(reg.crop);

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'நேரம் தேர்வு' : 'Pickup Slot Selection',
            subtitle: 'Direct Mandi Logistics',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Clean Produce & Hub Summary Card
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
                              color: Color(0x08000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CropImageWidget(
                            cropName: reg.crop,
                            size: 54,
                            borderRadius: 12,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.isTamil ? photoEntry.localName : reg.crop,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${reg.quantityKg.toStringAsFixed(0)} kg • ₹${effectivePricePerKg.toStringAsFixed(0)}/kg reference',
                                  style: TextStyle(fontSize: 13, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Verified Lot',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 22, color: border),
                      _buildSummaryRow(
                        Icons.person_outline,
                        state.isTamil ? 'விவசாயி' : 'Farmer',
                        reg.farmerName,
                        textPrimary,
                        textMuted,
                      ),
                      const SizedBox(height: 6),
                      _buildSummaryRow(
                        Icons.location_on_outlined,
                        state.isTamil ? 'பண்ணை அமைவிடம்' : 'Pickup Location',
                        reg.location,
                        textPrimary,
                        textMuted,
                      ),
                      const SizedBox(height: 6),
                      _buildSummaryRow(
                        Icons.storefront_outlined,
                        state.isTamil ? 'இலக்கு மையம்' : 'Destination Hub',
                        effectiveCentreName,
                        textPrimary,
                        textMuted,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Pickup Date Selection
                Text(
                  state.isTamil ? 'கொள்முதல் தேதி தேர்வு' : 'Select Pickup Date',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildDateChip(0, state.isTamil ? 'இன்று' : 'Today', isDark, primary, textPrimary, border),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDateChip(1, state.isTamil ? 'நாளை' : 'Tomorrow', isDark, primary, textPrimary, border),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDateChip(2, state.isTamil ? 'நாளை மறுநாள்' : 'Day After', isDark, primary, textPrimary, border),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Pickup Time Slots
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isTamil ? 'கொள்முதல் நேரம் தேர்வு' : 'Available APMC Routine Slots',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    Text(
                      _formatDate(selectedDate),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  state.isTamil
                      ? 'நிறைந்த நேரங்கள் முடக்கப்பட்டுள்ளன. கிடைக்கக்கூடிய நேரத்தை தேர்வு செய்யவும்.'
                      : 'Slots marked as full cannot be booked. Choose an available slot.',
                  style: TextStyle(fontSize: 11, color: textMuted),
                ),
                const SizedBox(height: 12),

                // Slot Cards List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _slots.length,
                  itemBuilder: (context, idx) {
                    final slot = _slots[idx];
                    final String time = slot['time'] as String;
                    final String status = slot['status'] as String;
                    final Color statusColor = slot['color'] as Color;
                    final bool isFull = slot['isFull'] as bool;
                    final bool isSelected = _selectedSlot == time;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: isSelected
                          ? primary.withValues(alpha: 0.12)
                          : (isFull ? (isDark ? Colors.black26 : Colors.grey.shade100) : cardBg),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? primary
                              : (isFull ? Colors.grey.withValues(alpha: 0.2) : border),
                          width: isSelected ? 1.8 : 0.8,
                        ),
                      ),
                      child: ListTile(
                        enabled: !isFull,
                        onTap: () {
                          setState(() {
                            _selectedSlot = time;
                          });
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primary.withValues(alpha: 0.2)
                                : (isFull ? Colors.grey.shade300 : primary.withValues(alpha: 0.1)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isFull ? Icons.block : Icons.access_time,
                            color: isFull ? Colors.grey : primary,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          time,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isFull ? Colors.grey : textPrimary,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.check_circle, color: primary, size: 20),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Primary CTA: Proceed to Vehicle Booking
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VehicleBookingScreen(
                            registration: reg,
                            centreName: effectiveCentreName,
                            centreAddress: effectiveCentreAddress,
                            selectedSlot: _selectedSlot,
                            selectedDate: selectedDate,
                            predictedPricePerKg: effectivePricePerKg,
                            lotId: widget.lotId,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBtnBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(
                      state.isTamil ? 'வாகனத் தேர்வுக்கு தொடரவும்' : 'Continue to Vehicle Selection',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip(
    int offset,
    String label,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color border,
  ) {
    final isSelected = _selectedDateOffset == offset;
    final d = DateTime.now().add(Duration(days: offset));

    return InkWell(
      onTap: () => setState(() => _selectedDateOffset = offset),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withValues(alpha: 0.15)
              : (isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : border,
            width: isSelected ? 1.8 : 0.8,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? primary : textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${d.day}/${d.month}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? primary : textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    IconData icon,
    String label,
    String value,
    Color textPrimary,
    Color textMuted,
  ) {
    return Row(
      children: [
        Icon(icon, size: 15, color: textMuted),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(fontSize: 12, color: textMuted)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
