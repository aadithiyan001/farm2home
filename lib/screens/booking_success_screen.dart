import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/vehicle_image_widget.dart';
import 'main_shell_screen.dart';
import 'my_bookings_screen.dart';
import 'procurement_tracking_screen.dart';

class BookingSuccessScreen extends StatefulWidget {
  final SlotBooking booking;
  final VehiclePhotoEntry vehicle;
  final String selectedDateStr;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
    required this.vehicle,
    required this.selectedDateStr,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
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

    final b = widget.booking;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainShellScreen(initialIndex: 0)),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Smooth Animated Checkmark
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2E7D32).withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Success Headline
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            state.isTamil ? 'முன்பதிவு வெற்றிகரமாக முடிந்தது!' : 'Booking Confirmed!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.isTamil
                                ? 'உங்கள் விளைபொருள் கொள்முதல் முன்பதிவு எண்: ${b.tokenNumber}'
                                : 'Consignment intake pass generated for ${b.crop}',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: textMuted),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Booking Pass Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: border, width: 0.8),
                        boxShadow: isDark
                            ? null
                            : const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Column(
                        children: [
                          // Token Bar
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1B2A1E) : const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Booking Token ID', style: TextStyle(fontSize: 12, color: textMuted)),
                                Text(
                                  b.tokenNumber,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Produce & Vehicle Visual Row
                          Row(
                            children: [
                              CropImageWidget(cropName: b.crop, size: 48, borderRadius: 10),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${b.crop} • ${b.quantityKg.toStringAsFixed(0)} kg',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Status: Gate Pass Confirmed',
                                      style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                              VehicleImageWidget(
                                vehicleType: widget.vehicle.vehicleId,
                                width: 56,
                                height: 38,
                                borderRadius: 6,
                              ),
                            ],
                          ),

                          Divider(height: 24, color: border),

                          _buildPassRow('Destination Hub', b.centreName, textPrimary, textMuted),
                          const SizedBox(height: 8),
                          _buildPassRow('Pickup Date', widget.selectedDateStr, textPrimary, textMuted),
                          const SizedBox(height: 8),
                          _buildPassRow('Intake Slot', b.timeSlot, textPrimary, textMuted),
                          const SizedBox(height: 8),
                          _buildPassRow('Vehicle Assigned', '${b.vehicleType} (${b.vehicleNumber ?? 'TN-33-AU-4521'})', textPrimary, textMuted),
                          const SizedBox(height: 8),
                          _buildPassRow('Estimated DBT Payout', '₹${(b.quantityKg * b.predictedPricePerKg).toStringAsFixed(0)}', primary, textMuted, isHighlight: true),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Primary Action: Track Booking
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => ProcurementTrackingScreen(booking: b),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBtnBg,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.navigation_outlined, size: 18),
                        label: Text(
                          state.isTamil ? 'நேரலை கண்காணிப்பு' : 'Track Booking Live',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Secondary Action: View My Bookings
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const MyBookingsScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primary,
                          side: BorderSide(color: primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: Text(
                          state.isTamil ? 'எனது முன்பதிவுகள்' : 'View My Bookings',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Tertiary Action: Back to Home
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const MainShellScreen(initialIndex: 0)),
                          (route) => false,
                        );
                      },
                      child: Text(
                        state.isTamil ? 'முகப்புக்கு திரும்புக' : 'Back to Home',
                        style: TextStyle(fontSize: 13, color: textMuted, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPassRow(
    String label,
    String value,
    Color textPrimary,
    Color textMuted, {
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: textMuted)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: isHighlight ? 14 : 12,
              fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w600,
              color: textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
