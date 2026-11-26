import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/vehicle_image_widget.dart';
import 'vehicle_booking_screen.dart';

// ============================================================
// SELECT VEHICLE SCREEN — Screen 4 in Reference Design
// Features:
// - 6 authentic goods vehicles matching Screen 4:
//   1. Mini Truck (Tata Ace) — Up to 750 kg
//   2. Pickup Truck (Bolero Maxi) — Up to 1,500 kg
//   3. Tractor + Trailer — Up to 5,000 kg
//   4. Heavy Commercial Truck (10-Wh) — Up to 10,000 kg
//   5. Refrigerated Cold-Chain Truck — Up to 3,500 kg
//   6. Light Commercial Vehicle (LCV) — Up to 2,500 kg
// - Real photography (VehicleImageWidget)
// - Capacity badges, per-km rates, and ETA badges
// - Direct integration with VehicleBookingScreen
// ============================================================

class SelectVehicleScreen extends StatefulWidget {
  final ProduceRegistration? registration;
  final bool returnOnSelect;

  const SelectVehicleScreen({
    super.key,
    this.registration,
    this.returnOnSelect = false,
  });

  @override
  State<SelectVehicleScreen> createState() => _SelectVehicleScreenState();
}

class _SelectVehicleScreenState extends State<SelectVehicleScreen> {
  int _selectedIndex = 0;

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

    final vehicles = RealCropRepository.vehicles;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            Farm2HomeHeader(
              title: state.isTamil ? 'வாகனம் தேர்வு' : 'Select Transport Vehicle',
              subtitle: 'Mandi Direct Farm Gate Logistics',
              onBack: () => Navigator.of(context).maybePop(),
            ),

            // Info Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCardSurface : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? border : const Color(0xFFC8E6C9)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.isTamil
                            ? 'உங்கள் பயிர் எடைக்கேற்ப சரியான வாகனத்தை தேர்வு செய்யவும்'
                            : 'Choose vehicle matching your produce quantity to optimize transport cost',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Vehicle Cards List
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                itemCount: vehicles.length,
                separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
                itemBuilder: (ctx, idx) {
                  final vehicle = vehicles[idx];
                  final isSelected = _selectedIndex == idx;

                  return InkWell(
                    onTap: () => setState(() => _selectedIndex = idx),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? primary : border,
                          width: isSelected ? 2.0 : 0.8,
                        ),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Vehicle Image
                          SizedBox(
                            width: 90,
                            height: 75,
                            child: VehicleImageWidget(
                              vehicleId: vehicle.vehicleId,
                              borderRadius: 10,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Vehicle Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        vehicle.name,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(
                                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                      color: isSelected ? primary : textMuted,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                Text(
                                  vehicle.nameTa,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Badges: Capacity & Base Rate
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        vehicle.capacity,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2E7D32),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE65100).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '₹${vehicle.baseRateKm.toStringAsFixed(0)} / km',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFE65100),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  vehicle.availabilityInfo,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: textMuted,
                                    fontStyle: FontStyle.italic,
                                  ),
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
            ),

            // Bottom CTA: Confirm & Book
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final selectedVehicle = vehicles[_selectedIndex];
                    if (widget.returnOnSelect) {
                      Navigator.pop(context, selectedVehicle);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VehicleBookingScreen(
                            registration: widget.registration,
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(
                    state.isTamil ? 'வாகனத்தை உறுதி செய்க' : 'Confirm & Proceed to Slot',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBtnBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
