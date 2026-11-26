import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/booking_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/language_picker_sheet.dart';
import 'share_screen.dart';

// ============================================================
// PROCUREMENT TRACKING SCREEN — Farm2Home
// Features:
// - 9-stage interactive lifecycle stepper:
//   1. Booking Confirmed (முன்பதிவு உறுதி செய்யப்பட்டது)
//   2. Vehicle Assigned (வாகனம் ஒதுக்கப்பட்டது)
//   3. Arrived at Hub (மையத்தை அடைந்தது)
//   4. Gate Entry (நுழைவு பதிவு)
//   5. Quality Check (தரம் & ஈரப்பதம் சோதனை)
//   6. Weighing (எடை சரிபார்ப்பு)
//   7. Procurement Completed (கொள்முதல் நிறைவுற்றது)
//   8. Payment Processing (பணம் பரிசீலனையில் உள்ளது)
//   9. Payment Completed (வங்கி கணக்கில் செலுத்தப்பட்டது - DBT)
// - Dedicated cards:
//   1. Digital Gate Pass & QR Code
//   2. Booking Information Card
//   3. Produce Details Card (with authentic photo)
//   4. APMC Regulated Hub Card
//   5. Vehicle & Driver Card (with direct call)
//   6. Quality & Moisture Inspection Card
//   7. Direct Bank Transfer (DBT) & Payment Card
// ============================================================

class ProcurementTrackingScreen extends StatefulWidget {
  final SlotBooking? booking;

  const ProcurementTrackingScreen({
    super.key,
    this.booking,
  });

  @override
  State<ProcurementTrackingScreen> createState() => _ProcurementTrackingScreenState();
}

class _ProcurementTrackingScreenState extends State<ProcurementTrackingScreen> {
  int _selectedStageIndex = 3; // Gate Entry active by default

  final List<Map<String, dynamic>> _stages = [
    {
      'titleEn': 'Booking Confirmed',
      'titleTa': 'முன்பதிவு உறுதி செய்யப்பட்டது',
      'descEn': 'Slot booked at APMC Regulated Hub with allocated Token.',
      'descTa': 'டோக்கன் ஒதுக்கீட்டுடன் சந்தை மையத்தில் முன்பதிவு செய்யப்பட்டது.',
      'timestamp': '08:30 AM',
      'officer': 'System Auto-Allocated',
    },
    {
      'titleEn': 'Vehicle Assigned',
      'titleTa': 'வாகனம் ஒதுக்கப்பட்டது',
      'descEn': 'Pickup vehicle TN-33-AX-8942 assigned with verified driver.',
      'descTa': 'TN-33-AX-8942 சரக்கு வாகனம் மற்றும் ஓட்டுநர் ஒதுக்கப்பட்டார்.',
      'timestamp': '09:15 AM',
      'officer': 'Logistics Cell Erode',
    },
    {
      'titleEn': 'Arrived at Hub',
      'titleTa': 'மையத்தை அடைந்தது',
      'descEn': 'Produce transported to Perundurai Agro Complex Hub.',
      'descTa': 'பெருந்துறை விவசாய வளாக கொள்முதல் மையத்தை வாகனம் அடைந்தது.',
      'timestamp': '10:45 AM',
      'officer': 'Security Outpost 1',
    },
    {
      'titleEn': 'Gate Entry',
      'titleTa': 'நுழைவு பதிவு',
      'descEn': 'Gate pass verified via QR code scan at Inward Gate 2.',
      'descTa': 'நுழைவு வாயில் 2-ல் QR குறியீடு சரிபார்க்கப்பட்டு பதிவு செய்யப்பட்டது.',
      'timestamp': '11:10 AM',
      'officer': 'Officer K. Selvam',
    },
    {
      'titleEn': 'Quality Check',
      'titleTa': 'தரம் & ஈரப்பதம் சோதனை',
      'descEn': 'Moisture, foreign matter, and grade inspection by APMC agronomist.',
      'descTa': 'விவசாய ஆய்வாளரால் ஈரப்பதம் மற்றும் தரம் பரிசோதனை செய்யப்படுகிறது.',
      'timestamp': 'Est. 11:30 AM',
      'officer': 'Agronomist Dr. Ramesh',
    },
    {
      'titleEn': 'Weighing',
      'titleTa': 'எடை சரிபார்ப்பு',
      'descEn': 'Gross tare electronic weighbridge certified measurement.',
      'descTa': 'மின்னணு எடை மேடையில் சரியான எடை பதிவு செய்யப்படுகிறது.',
      'timestamp': 'Est. 11:50 AM',
      'officer': 'Weighbridge Unit #3',
    },
    {
      'titleEn': 'Procurement Completed',
      'titleTa': 'கொள்முதல் நிறைவுற்றது',
      'descEn': 'Produce accepted and inward procurement certificate generated.',
      'descTa': 'பயிர்கள் ஏற்கப்பட்டு அதிகாரப்பூர்வ கொள்முதல் சான்றிதழ் உருவாக்கப்பட்டது.',
      'timestamp': 'Est. 12:15 PM',
      'officer': 'Hub Superintendent',
    },
    {
      'titleEn': 'Payment Processing',
      'titleTa': 'பணம் பரிசீலனையில் உள்ளது',
      'descEn': 'Treasury voucher approved under Direct Benefit Transfer.',
      'descTa': 'நேரடி மானிய பரிமாற்ற (DBT) அமைப்பின் கீழ் தொகை ஒப்புதல்.',
      'timestamp': 'Est. 01:00 PM',
      'officer': 'Treasury Accounts',
    },
    {
      'titleEn': 'Payment Completed',
      'titleTa': 'வங்கி கணக்கில் செலுத்தப்பட்டது (DBT)',
      'descEn': 'Funds credited directly to Aadhaar-linked bank account.',
      'descTa': 'ஆதார் இணைக்கப்பட்ட விவசாயி வங்கிக் கணக்கில் நேரடியாக வரவு வைக்கப்பட்டது.',
      'timestamp': 'Est. 02:00 PM',
      'officer': 'RBI e-Kuber / PFMS',
    },
  ];

  SlotBooking _resolveBooking(FarmFlowState state) {
    if (widget.booking != null) return widget.booking!;
    if (state.currentActiveBooking != null) return state.currentActiveBooking!;
    if (state.bookings.isNotEmpty) return state.bookings.first;

    // Fallback sample booking
    return SlotBooking(
      bookingId: 'F2H-ERD-2026-8842',
      tokenNumber: 'TK-842',
      farmerName: state.currentUser.name.isNotEmpty ? state.currentUser.name : 'Murugan Velu',
      crop: 'Tomato',
      quantityKg: 500,
      location: 'Perundurai, Erode',
      centreName: 'Erode Central Regulated Hub',
      centreAddress: 'Gate 2, Perundurai Road Agro Complex, Erode, Tamil Nadu',
      timeSlot: '11:00 AM - 12:00 PM',
      vehicleType: 'Pickup Truck (1.5T)',
      vehicleNumber: 'TN-33-AX-8942',
      predictedPricePerKg: 28.0,
      estimatedTotalAmount: 14000.0,
      status: 'Gate Entry In Progress',
      bookingTime: DateTime.now().subtract(const Duration(hours: 3)),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final booking = _resolveBooking(state);

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: Text(
          state.isTamil ? 'கொள்முதல் கண்காணிப்பு' : 'Procurement Tracking',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
        backgroundColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            tooltip: 'Share Pass',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShareScreen(
                    tokenNumber: booking.tokenNumber,
                    centreName: booking.centreName,
                    timeSlot: booking.timeSlot,
                    cropName: booking.crop,
                    quantityKg: booking.quantityKg,
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: const Icon(Icons.language, size: 14, color: Colors.white),
              backgroundColor: Colors.white24,
              label: Text(
                state.currentLanguageDisplayName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
              ),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              onPressed: () => LanguagePickerSheet.show(context),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ====================================================
              // 1. DIGITAL GATE PASS & QR CODE
              // ====================================================
              _buildDigitalGatePass(context, state, booking, isDark, primary, textPrimary, textMuted, border),

              const SizedBox(height: 18),

              // ====================================================
              // 2. 9-STAGE PROCUREMENT LIFECYCLE STEPPER
              // ====================================================
              _buildInteractive9StageStepper(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 18),

              // ====================================================
              // 3. PRODUCE DETAILS CARD (Photo + Specs)
              // ====================================================
              _buildProduceDetailsCard(context, state, booking, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 16),

              // ====================================================
              // 4. APMC REGULATED HUB CARD
              // ====================================================
              _buildApmcHubCard(context, state, booking, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 16),

              // ====================================================
              // 5. VEHICLE & DRIVER CARD
              // ====================================================
              _buildVehicleDriverCard(context, state, booking, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 16),

              // ====================================================
              // 6. QUALITY & MOISTURE INSPECTION CARD
              // ====================================================
              _buildQualityCheckCard(context, state, booking, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 16),

              // ====================================================
              // 7. PAYMENT & DBT SETTLEMENT CARD
              // ====================================================
              _buildPaymentDbtCard(context, state, booking, isDark, primary, cardBg, textPrimary, textMuted, border),

              const SizedBox(height: 24),

              // ====================================================
              // 8. BOTTOM ACTION BUTTONS
              // ====================================================
              _buildBottomActionButtons(context, state, booking, primary, isDark),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 1. DIGITAL GATE PASS
  // ────────────────────────────────────────────────────────────
  Widget _buildDigitalGatePass(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSecondarySurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppTheme.darkBorder : const Color(0xFFC8E6C9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Green Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B3824) : const Color(0xFF1B4D2E),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(17),
                topRight: Radius.circular(17),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified, color: Color(0xFF81C784), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      state.isTamil ? 'அங்கீகரிக்கப்பட்ட அனுமதி அட்டை' : 'OFFICIAL APMC GATE PASS',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    booking.bookingId,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  state.isTamil ? 'டோக்கன் எண்' : 'ALLOCATED TOKEN NUMBER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.tokenNumber,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E),
                  ),
                ),
                const SizedBox(height: 12),

                // QR Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCardSurface : const Color(0xFFF9FAF9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 74,
                        height: 74,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: const Center(
                          child: Icon(Icons.qr_code_2_rounded, size: 68, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${booking.crop} • ${booking.quantityKg.toStringAsFixed(0)} kg',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.isTamil ? 'விவசாயி: ${booking.farmerName}' : 'Farmer: ${booking.farmerName}',
                              style: TextStyle(fontSize: 12, color: textMuted),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              state.isTamil ? 'நேரம்: ${booking.timeSlot}' : 'Slot: ${booking.timeSlot}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  state.isTamil
                    ? 'கொள்முதல் மைய நுழைவு வாயில் 2-ல் இந்த QR குறியீட்டை ஸ்கேன் செய்யவும்'
                    : 'Show this QR code at Inward Gate 2 for immediate priority clearance',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 2. 9-STAGE PROCUREMENT STEPPER
  // ────────────────────────────────────────────────────────────
  Widget _buildInteractive9StageStepper(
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.isTamil ? 'கொள்முதல் நிலைகள் (9 நிலைகள்)' : 'Procurement Milestones (9 Stages)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_selectedStageIndex + 1} / 9 Active',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Stepper List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _stages.length,
            separatorBuilder: (ctx, idx) => Padding(
              padding: const EdgeInsets.only(left: 17),
              child: Container(
                width: 2,
                height: 16,
                color: idx < _selectedStageIndex ? const Color(0xFF2E7D32) : Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            itemBuilder: (ctx, idx) {
              final stage = _stages[idx];
              final isCompleted = idx < _selectedStageIndex;
              final isCurrent = idx == _selectedStageIndex;

              Color circleBg;
              Widget circleChild;

              if (isCompleted) {
                circleBg = const Color(0xFF2E7D32);
                circleChild = const Icon(Icons.check, size: 14, color: Colors.white);
              } else if (isCurrent) {
                circleBg = const Color(0xFFE65100);
                circleChild = const Icon(Icons.sync, size: 14, color: Colors.white);
              } else {
                circleBg = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
                circleChild = Text(
                  '${idx + 1}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                );
              }

              return InkWell(
                onTap: () {
                  setState(() => _selectedStageIndex = idx);
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: circleBg,
                          shape: BoxShape.circle,
                        ),
                        child: Center(child: circleChild),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  state.isTamil ? stage['titleTa']! : stage['titleEn']!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w600,
                                    color: isCurrent
                                        ? (isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E))
                                        : textPrimary,
                                  ),
                                ),
                                Text(
                                  stage['timestamp']!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                    color: isCurrent ? const Color(0xFFE65100) : textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.isTamil ? stage['descTa']! : stage['descEn']!,
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                            if (isCurrent) ...[
                              const SizedBox(height: 3),
                              Text(
                                'Verified by: ${stage['officer']}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 3. PRODUCE DETAILS CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildProduceDetailsCard(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.eco_rounded, size: 20, color: primary),
              const SizedBox(width: 8),
              Text(
                state.isTamil ? 'பயிர் விவரங்கள்' : 'Produce & Harvest Details',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CropImageWidget(
                cropName: booking.crop,
                size: 64,
                borderRadius: 12,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.crop,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.isTamil ? 'ரகம்: ஹைப்ரிட் தரவரிசை 1' : 'Variety: Hybrid Grade 1',
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Total: ${booking.quantityKg.toStringAsFixed(0)} kg (10 Bags)',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 4. APMC REGULATED HUB CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildApmcHubCard(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 20, color: Color(0xFF00897B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  booking.centreName,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_pin, size: 16, color: textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  booking.centreAddress,
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _makePhoneCall('+914242258842'),
                  icon: const Icon(Icons.call, size: 15),
                  label: Text(
                    state.isTamil ? 'அதிகாரியை அழைக்க' : 'Call Officer',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2E7D32),
                    side: const BorderSide(color: Color(0xFF2E7D32)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.navigation_outlined, size: 15),
                  label: Text(
                    state.isTamil ? 'திசையறி' : 'Directions',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 5. VEHICLE & DRIVER CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildVehicleDriverCard(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 20, color: Color(0xFF1976D2)),
                  const SizedBox(width: 8),
                  Text(
                    state.isTamil ? 'ஒதுக்கப்பட்ட வாகனம் & ஓட்டுநர்' : 'Assigned Logistics & Driver',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFF1976D2).withValues(alpha: 0.15),
                child: const Icon(Icons.person, color: Color(0xFF1976D2), size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Senthil Kumar',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    Text(
                      '${booking.vehicleType} • ${booking.vehicleNumber ?? "TN-33-AX-8942"}',
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.star, size: 12, color: Colors.amber),
                        SizedBox(width: 3),
                        Text(
                          '4.9 (128 trips completed)',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.amber),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => _makePhoneCall('+919876543210'),
                icon: const Icon(Icons.phone, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFE3F2FD),
                  foregroundColor: const Color(0xFF1976D2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 6. QUALITY & MOISTURE INSPECTION CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildQualityCheckCard(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.science_outlined, size: 20, color: Color(0xFF7B1FA2)),
                  const SizedBox(width: 8),
                  Text(
                    state.isTamil ? 'தரம் & ஈரப்பதம் சோதனை' : 'Quality & Moisture Inspection',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF7B1FA2).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Grade A+',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7B1FA2)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildQualityMetric(
                state.isTamil ? 'ஈரப்பதம்' : 'Moisture Content',
                '11.8%',
                state.isTamil ? 'இலக்கு: <12%' : 'Target: <12%',
                const Color(0xFF2E7D32),
                isDark,
              ),
              const SizedBox(width: 10),
              _buildQualityMetric(
                state.isTamil ? 'அயற்பொருட்கள்' : 'Foreign Matter',
                '0.4%',
                state.isTamil ? 'இலக்கு: <1%' : 'Target: <1%',
                const Color(0xFF2E7D32),
                isDark,
              ),
              const SizedBox(width: 10),
              _buildQualityMetric(
                state.isTamil ? 'சேதமடைந்தவை' : 'Damaged / Broken',
                '0.6%',
                state.isTamil ? 'இலக்கு: <2%' : 'Target: <2%',
                const Color(0xFF2E7D32),
                isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQualityMetric(String title, String value, String sub, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: const TextStyle(fontSize: 9, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // 7. PAYMENT & DBT CARD
  // ────────────────────────────────────────────────────────────
  Widget _buildPaymentDbtCard(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final rate = booking.predictedPricePerKg;
    final total = booking.estimatedTotalAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.account_balance_outlined, size: 20, color: Color(0xFF2E7D32)),
                  const SizedBox(width: 8),
                  Text(
                    state.isTamil ? 'நேரடி வங்கி பரிமாற்றம் (DBT)' : 'Direct Bank Transfer (DBT)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  state.isTamil ? '0% இடைத்தரகர் கட்டணம்' : '0% Mandi Cess',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPaymentRow('Guaranteed Mandi Rate', '₹${rate.toStringAsFixed(2)} / kg', textPrimary, textMuted),
          const SizedBox(height: 6),
          _buildPaymentRow('Procurement Quantity', '${booking.quantityKg.toStringAsFixed(0)} kg', textPrimary, textMuted),
          const SizedBox(height: 6),
          _buildPaymentRow('Government Mandi Fee Waived', '₹0.00', const Color(0xFF2E7D32), textMuted),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.isTamil ? 'மொத்த வரவு தொகை' : 'Net Payout to Bank',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              Text(
                '₹${total.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCardSurface : const Color(0xFFF1F8E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance, size: 18, color: Color(0xFF2E7D32)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SBI Agro Savings •••• 4218',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      Text(
                        'IFSC: SBIN0001234 • Direct PFMS Settlement',
                        style: TextStyle(fontSize: 10, color: textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentRow(String label, String value, Color valueColor, Color labelColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: labelColor)),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // 8. BOTTOM BUTTONS
  // ────────────────────────────────────────────────────────────
  Widget _buildBottomActionButtons(
    BuildContext context,
    FarmFlowState state,
    SlotBooking booking,
    Color primary,
    bool isDark,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShareScreen(
                    tokenNumber: booking.tokenNumber,
                    centreName: booking.centreName,
                    timeSlot: booking.timeSlot,
                    cropName: booking.crop,
                    quantityKg: booking.quantityKg,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.share, size: 18),
            label: Text(
              state.isTamil ? 'அனுமதி சீட்டை பகிரவும்' : 'Share Gate Pass & Receipt',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B4D2E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? Colors.white70 : const Color(0xFF1B4D2E),
              side: BorderSide(color: isDark ? AppTheme.darkBorder : const Color(0xFF1B4D2E)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              state.isTamil ? 'முகப்புக்கு திரும்பு' : 'Back to Home',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
