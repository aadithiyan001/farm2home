import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/vehicle_image_widget.dart';
import 'booking_confirmation_screen.dart';

class VehicleBookingScreen extends StatefulWidget {
  final ProduceRegistration? registration;
  final String centreName;
  final String centreAddress;
  final String selectedSlot;
  final DateTime? selectedDate;
  final double predictedPricePerKg;
  final String? lotId;

  const VehicleBookingScreen({
    super.key,
    this.registration,
    this.centreName = 'Erode Central Regulated Hub',
    this.centreAddress = 'Perundurai Road, Erode, Tamil Nadu',
    this.selectedSlot = '02:00 PM - 03:00 PM',
    this.selectedDate,
    this.predictedPricePerKg = 28.0,
    this.lotId,
  });

  @override
  State<VehicleBookingScreen> createState() => _VehicleBookingScreenState();
}

class _VehicleBookingScreenState extends State<VehicleBookingScreen> {
  int _selectedVehicleIndex = 0;
  final TextEditingController _vehicleNumberController =
      TextEditingController(text: 'TN-33-AU-4521');

  @override
  void dispose() {
    _vehicleNumberController.dispose();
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

    final reg = widget.registration ??
        ProduceRegistration(
          farmerName: state.currentUser.name,
          crop: 'Tomato',
          quantityKg: 500.0,
          location: state.selectedDistrict,
        );

    final vehicles = RealCropRepository.vehicles;
    final selectedVehicle = vehicles[_selectedVehicleIndex];

    // Estimated distance based on hub
    final double estDistanceKm = 12.5;
    final double estCost = (estDistanceKm * selectedVehicle.baseRateKm) + 150; // base loading charge

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'வாகனம் தேர்வு' : 'Vehicle Selection',
            subtitle: 'Direct Farm Transport Fleet',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Top Consignment & Slot Summary Strip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B2A1E) : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      CropImageWidget(cropName: reg.crop, size: 40, borderRadius: 8),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${reg.crop} • ${reg.quantityKg.toStringAsFixed(0)} kg',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                            ),
                            Text(
                              'To: ${widget.centreName} • Slot: ${widget.selectedSlot}',
                              style: TextStyle(fontSize: 11, color: textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  state.isTamil ? 'கிடைக்கக்கூடிய போக்குவரத்து வாகனங்கள்' : 'Available Transport Vehicles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  state.isTamil
                      ? 'உங்கள் விளைபொருள் எடைக்கு ஏற்ற வாகனத்தை தேர்வு செய்யவும்'
                      : 'Choose the appropriate vehicle for your consignment volume',
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
                const SizedBox(height: 12),

                // Vehicle Cards List with Real Photographs
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vehicles.length,
                  itemBuilder: (context, idx) {
                    final v = vehicles[idx];
                    final isSelected = _selectedVehicleIndex == idx;
                    final vehicleCost = (estDistanceKm * v.baseRateKm) + 150;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      color: cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? primary : border,
                          width: isSelected ? 2.0 : 0.8,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedVehicleIndex = idx;
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Real Vehicle Photograph
                            Stack(
                              children: [
                                VehicleImageWidget(
                                  vehicleType: v.vehicleId,
                                  width: double.infinity,
                                  height: 130,
                                  borderRadius: 16,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: isSelected ? primary : Colors.black45,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isSelected ? Icons.check : Icons.circle_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.black87,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      v.capacity,
                                      style: const TextStyle(
                                        color: Color(0xFFA0F399),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Vehicle Details
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          state.isTamil ? v.nameTa : v.name,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          v.availabilityInfo,
                                          style: TextStyle(fontSize: 11, color: textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${vehicleCost.toStringAsFixed(0)}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected ? primary : textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'est. fare (₹${v.baseRateKm.toStringAsFixed(0)}/km)',
                                        style: TextStyle(fontSize: 10, color: textMuted),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                // Vehicle Registration Plate Input (Optional)
                TextField(
                  controller: _vehicleNumberController,
                  decoration: InputDecoration(
                    labelText: state.isTamil ? 'வாகன எண் (விருப்பத்தேர்வு)' : 'Vehicle Registration Plate (Optional)',
                    hintText: 'TN-33-AU-4521',
                    prefixIcon: const Icon(Icons.pin, size: 18),
                    filled: true,
                    fillColor: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: border),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Primary CTA: Continue to Booking Summary
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingConfirmationScreen(
                            registration: reg,
                            centreName: widget.centreName,
                            centreAddress: widget.centreAddress,
                            selectedSlot: widget.selectedSlot,
                            selectedDate: widget.selectedDate ?? DateTime.now(),
                            predictedPricePerKg: widget.predictedPricePerKg,
                            vehicle: selectedVehicle,
                            vehicleNumber: _vehicleNumberController.text.trim().isNotEmpty
                                ? _vehicleNumberController.text.trim()
                                : null,
                            estimatedCost: estCost,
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
                      state.isTamil ? 'முன்பதிவு விவரங்களை காண்க' : 'Continue to Booking Summary',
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
}
