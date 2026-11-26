import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../models/real_crop_repository.dart';
import '../services/mock_procurement_service.dart';
import '../services/notification_event_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/vehicle_image_widget.dart';
import 'booking_success_screen.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final ProduceRegistration registration;
  final String centreName;
  final String centreAddress;
  final String selectedSlot;
  final DateTime selectedDate;
  final double predictedPricePerKg;
  final VehiclePhotoEntry vehicle;
  final String? vehicleNumber;
  final double estimatedCost;
  final String? lotId;

  const BookingConfirmationScreen({
    super.key,
    required this.registration,
    required this.centreName,
    required this.centreAddress,
    required this.selectedSlot,
    required this.selectedDate,
    required this.predictedPricePerKg,
    required this.vehicle,
    this.vehicleNumber,
    required this.estimatedCost,
    this.lotId,
  });

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool _isConfirming = false;

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]}, ${d.year}';
  }

  void _onConfirmBooking(FarmFlowState state) async {
    setState(() {
      _isConfirming = true;
    });

    try {
      final confirmedBooking = await MockProcurementService.confirmBooking(
        registration: widget.registration,
        centreName: widget.centreName,
        centreAddress: widget.centreAddress,
        timeSlot: widget.selectedSlot,
        vehicleType: widget.vehicle.name,
        vehicleNumber: widget.vehicleNumber,
        predictedPricePerKg: widget.predictedPricePerKg,
      );

      state.addBooking(confirmedBooking);

      // Trigger real Android notification & reminder
      await NotificationEventService.instance.onSlotConfirmed(confirmedBooking);

      if (widget.lotId != null) {
        state.assignCentreToLot(
          widget.lotId!,
          'CENTRE-${widget.centreName.hashCode.abs() % 1000}',
          widget.centreName,
          confirmedBooking.tokenNumber,
          widget.selectedSlot,
        );
      }

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            booking: confirmedBooking,
            vehicle: widget.vehicle,
            selectedDateStr: _formatDate(widget.selectedDate),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking could not be completed: ${e.toString()}'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
      }
    }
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

    final reg = widget.registration;
    final photoEntry = RealCropRepository.getCropEntry(reg.crop);
    final estMandiPayout = reg.quantityKg * widget.predictedPricePerKg;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'முன்பதிவு சுருக்கம்' : 'Booking Confirmation',
            subtitle: 'Direct Mandi Gate Pass',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Top Trust Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B2A1E) : const Color(0xFFEBF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified_user, color: primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.isTamil
                            ? 'நேரடி APMC முன்பதிவு • இடைத்தரகர் இல்லாத முழு பலன்'
                            : 'Direct APMC Mandi Reservation • Direct DBT Bank Guarantee',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 1. Produce & Farmer Details Card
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
                        state.isTamil ? 'விளைபொருள் விவரங்கள்' : 'Produce & Farmer Details',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CropImageWidget(cropName: reg.crop, size: 52, borderRadius: 12),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.isTamil ? photoEntry.localName : reg.crop,
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Quantity: ${reg.quantityKg.toStringAsFixed(0)} kg',
                                  style: TextStyle(fontSize: 13, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${widget.predictedPricePerKg.toStringAsFixed(0)}/kg',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primary),
                              ),
                              Text('Expected Price', style: TextStyle(fontSize: 10, color: textMuted)),
                            ],
                          ),
                        ],
                      ),
                      Divider(height: 20, color: border),
                      _buildInfoRow('Farmer Name', reg.farmerName, textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Farm Location', reg.location, textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Quality Grade', reg.qualityGrade, textPrimary, textMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 2. Route & Routine Schedule Card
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
                            state.isTamil ? 'மையம் & பயண நேரம்' : 'Intake Hub & Schedule',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                          ),
                          InkWell(
                            onTap: () => Navigator.of(context).pop(), // Returns to slot selection
                            child: Text(
                              state.isTamil ? 'மாற்றுக' : 'Edit Slot',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow('Destination Hub', widget.centreName, textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Hub Address', widget.centreAddress, textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Pickup Date', _formatDate(widget.selectedDate), textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Intake Time Slot', widget.selectedSlot, textPrimary, textMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 3. Transport Vehicle Details Card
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
                            state.isTamil ? 'போக்குவரத்து வாகனம்' : 'Assigned Transport Vehicle',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                          ),
                          InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: Text(
                              state.isTamil ? 'மாற்றுக' : 'Edit Vehicle',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          VehicleImageWidget(
                            vehicleType: widget.vehicle.vehicleId,
                            width: 80,
                            height: 52,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.isTamil ? widget.vehicle.nameTa : widget.vehicle.name,
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Capacity: ${widget.vehicle.capacity}',
                                  style: TextStyle(fontSize: 12, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 20, color: border),
                      _buildInfoRow('Estimated Transport Fare', '₹${widget.estimatedCost.toStringAsFixed(0)}', textPrimary, textMuted),
                      const SizedBox(height: 6),
                      _buildInfoRow('Vehicle Plate', widget.vehicleNumber ?? 'TN-33-AU-4521', textPrimary, textMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. Financial Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF162518) : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primary.withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Estimated Mandi Realization', style: TextStyle(fontSize: 13, color: textMuted)),
                          Text('₹${estMandiPayout.toStringAsFixed(0)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Estimated Transport Fare', style: TextStyle(fontSize: 13, color: textMuted)),
                          Text('-₹${widget.estimatedCost.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, color: Colors.red)),
                        ],
                      ),
                      Divider(height: 18, color: primary.withValues(alpha: 0.3)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.isTamil ? 'நிகர வரவு (வங்கி DBT)' : 'Net DBT Direct Realization',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primary),
                          ),
                          Text(
                            '₹${(estMandiPayout - widget.estimatedCost).toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Primary CTA: Confirm Booking
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isConfirming ? null : () => _onConfirmBooking(state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBtnBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isConfirming
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                state.isTamil ? 'முன்பதிவை உறுதி செய்க' : 'Confirm Mandi Booking',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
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

  Widget _buildInfoRow(String label, String value, Color textPrimary, Color textMuted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: textMuted)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
          ),
        ),
      ],
    );
  }
}
