import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/device_permission_service.dart';
import '../services/smart_transportation_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/vehicle_image_widget.dart';

// ============================================================
// SMART TRANSPORTATION SCREEN — Farm2Home
// Implements the full 8-screen/step smart logistics flow from
// media_1789884990951.jpg:
// 1. Details Input
// 2. AI Vehicle Recommendation
// 3. Route & Cost Preview
// 4. Booking Confirmation
// 5. Live Tracking Map
// 6. Booking Timeline
// 7. Trip Summary
// 8. All Vehicle Fleet Filter
// ============================================================

class SmartTransportationScreen extends StatefulWidget {
  final String? initialCrop;
  final double? initialQuantityKg;

  const SmartTransportationScreen({
    super.key,
    this.initialCrop,
    this.initialQuantityKg,
  });

  @override
  State<SmartTransportationScreen> createState() => _SmartTransportationScreenState();
}

class _SmartTransportationScreenState extends State<SmartTransportationScreen> {
  // Current step in the 8-stage flow (0 to 7)
  int _currentStep = 0;

  late String _cropName;
  late double _quantityKg;
  String _pickupLocation = 'Veerapandi, Erode, Tamil Nadu';
  final String _dropHub = 'Erode Central Regulated Hub';
  final String _containerType = 'Crates';
  DateTime _pickupDate = DateTime.now();

  late TransportVehicle _selectedVehicle;
  String _vehicleFilter = 'All'; // 'All', 'Small', 'Medium', 'Large'

  @override
  void initState() {
    super.initState();
    _cropName = widget.initialCrop ?? 'Tomato';
    _quantityKg = widget.initialQuantityKg ?? 500.0;
    _selectedVehicle = SmartTransportationService.recommendVehicle(_quantityKg);
  }

  void _callDriver(String? phone) async {
    final cleaned = phone?.trim() ?? '';
    if (cleaned.isEmpty) return;
    final Uri uri = Uri(scheme: 'tel', path: cleaned.replaceAll(' ', ''));
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'ஸ்மார்ட் போக்குவரத்து' : 'Smart Transportation',
            subtitle: _getSubtitleForStep(),
            onBack: () {
              if (_currentStep > 0) {
                setState(() => _currentStep--);
              } else {
                Navigator.of(context).maybePop();
              }
            },
            actions: [
              if (_currentStep == 1)
                TextButton(
                  onPressed: () => setState(() => _currentStep = 7),
                  child: const Text(
                    'All Fleet',
                    style: TextStyle(color: Color(0xFF1B4D2E), fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          Expanded(
            child: _buildCurrentStepView(context, state, isDark, primary, cardBg, textPrimary, textMuted, border),
          ),
        ],
      ),
    );
  }

  String _getSubtitleForStep() {
    switch (_currentStep) {
      case 0:
        return 'Smart transport for your produce';
      case 1:
        return 'Recommended for You • AI Best Match';
      case 2:
        return 'Route & fare transparency preview';
      case 3:
        return 'Booking ID: F2H-TRP-4387';
      case 4:
        return 'Live GPS Vehicle Tracking';
      case 5:
        return 'Real-time booking milestones';
      case 6:
        return 'Trip Completed • Produce Delivered';
      case 7:
        return 'Farm logistics commercial fleet';
      default:
        return 'Smart farm logistics';
    }
  }

  Widget _buildCurrentStepView(
    BuildContext context,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Input(context, state, cardBg, textPrimary, textMuted, border);
      case 1:
        return _buildStep2Recommendation(context, state, cardBg, textPrimary, textMuted, border);
      case 2:
        return _buildStep3RoutePreview(context, state, cardBg, textPrimary, textMuted, border);
      case 3:
        return _buildStep4Confirmation(context, state, cardBg, textPrimary, textMuted, border);
      case 4:
        return _buildStep5LiveTracking(context, state, cardBg, textPrimary, textMuted, border);
      case 5:
        return _buildStep6Timeline(context, state, cardBg, textPrimary, textMuted, border);
      case 6:
        return _buildStep7TripSummary(context, state, cardBg, textPrimary, textMuted, border);
      case 7:
        return _buildStep8AllVehicles(context, state, cardBg, textPrimary, textMuted, border);
      default:
        return _buildStep1Input(context, state, cardBg, textPrimary, textMuted, border);
    }
  }

  // ============================================================
  // STEP 1: BOOK A VEHICLE (INPUT)
  // ============================================================
  Widget _buildStep1Input(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Stepper: 1 Details • 2 Select • 3 Confirm • 4 Track
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStepIndicator('1', 'Details', true),
            _buildStepLine(),
            _buildStepIndicator('2', 'Select', false),
            _buildStepLine(),
            _buildStepIndicator('3', 'Confirm', false),
            _buildStepLine(),
            _buildStepIndicator('4', 'Track', false),
          ],
        ),

        const SizedBox(height: 18),

        // Pickup Location Card
        Container(
          padding: const EdgeInsets.all(14),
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
                  Row(
                    children: const [
                      Icon(Icons.radio_button_checked, size: 16, color: Color(0xFF1B4D2E)),
                      SizedBox(width: 8),
                      Text('Pickup Location', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      final granted = await DevicePermissionService.requestLocationPermission(context);
                      if (granted && mounted) {
                        setState(() => _pickupLocation = 'Veerapandi, Erode, Tamil Nadu (GPS)');
                      }
                    },
                    child: const Text('Change', style: TextStyle(color: Color(0xFF1B4D2E), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
              Text(_pickupLocation, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Drop Location Card
        Container(
          padding: const EdgeInsets.all(14),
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
                  Row(
                    children: const [
                      Icon(Icons.location_on, size: 16, color: Color(0xFFD32F2F)),
                      SizedBox(width: 8),
                      Text('Drop At', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                    ],
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Change', style: TextStyle(color: Color(0xFF1B4D2E), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
              Text(_dropHub, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 2),
              const Text('12.4 km from your farm cluster', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Produce Details Card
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
              Text('Produce Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CropImageWidget(cropName: _cropName, size: 44, borderRadius: 8),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_cropName • ${_quantityKg.toStringAsFixed(0)} kg', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
                        const SizedBox(height: 2),
                        Text('Packing: $_containerType', style: TextStyle(fontSize: 12, color: textMuted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Date & Time Card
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
              Text('When do you need the vehicle?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _pickupDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 14)),
                        );
                        if (picked != null) setState(() => _pickupDate = picked);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: border),
                      ),
                      icon: const Icon(Icons.calendar_today, size: 16, color: Color(0xFF1B4D2E)),
                      label: Text(
                        '${_pickupDate.day}/${_pickupDate.month}/${_pickupDate.year}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: border),
                      ),
                      icon: const Icon(Icons.access_time, size: 16, color: Color(0xFF1B4D2E)),
                      label: Text(
                        'Any time',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Find Best Vehicles CTA
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4D2E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => _currentStep = 1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('Find Best Vehicles', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // STEP 2: SMART VEHICLE RECOMMENDATION
  // ============================================================
  Widget _buildStep2Recommendation(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final v = _selectedVehicle;
    final cost = SmartTransportationService.calculateCost(v, 12.4);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        Text(
          'Recommended for You',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          'AI suggests the best option based on your 500 kg load',
          style: TextStyle(fontSize: 12, color: textMuted),
        ),
        const SizedBox(height: 14),

        // Best Match Highlighted Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF1B4D2E), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B4D2E).withValues(alpha: 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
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
                      color: const Color(0xFF1B4D2E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Best Match', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  Text('Est. Cost: ₹${cost.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                ],
              ),
              const SizedBox(height: 12),
              // Real Vehicle Photo
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: VehicleImageWidget(
                  vehicleId: v.id,
                  height: 140,
                  width: double.infinity,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(v.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
                    child: const Text('Recommended', style: TextStyle(color: Color(0xFF1B4D2E), fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Specs Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSpecItem('Capacity', '${v.maxCapacityKg.toStringAsFixed(0)} kg', textPrimary, textMuted),
                  _buildSpecItem('Est. Cost', '₹${cost.toStringAsFixed(0)}', textPrimary, textMuted),
                  _buildSpecItem('Est. Time', '35 mins', textPrimary, textMuted),
                ],
              ),
              const SizedBox(height: 12),
              // Highlights badges
              Row(
                children: [
                  _buildMiniBadge(Icons.gps_fixed, 'GPS Tracked'),
                  const SizedBox(width: 8),
                  _buildMiniBadge(Icons.verified, 'Verified Driver'),
                  const SizedBox(width: 8),
                  _buildMiniBadge(Icons.check, 'Best Price'),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4D2E),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => setState(() => _currentStep = 2),
                child: const Text('Select This Vehicle', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        Text(
          state.isTamil ? 'பிற கிடைக்கும் வாகனங்கள்' : 'Other Available Vehicles',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
        ),
        const SizedBox(height: 10),

        // List of other vehicles - responsive unconstrained card layout
        ...SmartTransportationService.fleet.where((item) => item.id != v.id).map((other) {
          final otherCost = SmartTransportationService.calculateCost(other, 12.4);
          final isBullockCart = other.id == 'bullock_cart';

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isBullockCart ? const Color(0xFF2E7D32).withValues(alpha: 0.6) : border,
                width: isBullockCart ? 1.2 : 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Vehicle Image + Full-width Vehicle Details Column
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Vehicle Visual with Bullock Cart identification
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 80,
                        height: 65,
                        child: isBullockCart
                            ? Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Center(
                                  child: Text('🐂🛒', style: TextStyle(fontSize: 32)),
                                ),
                              )
                            : VehicleImageWidget(
                                vehicleId: other.id,
                                width: 80,
                                height: 65,
                                borderRadius: 10,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Vehicle Details Column - Expanded so it gets all remaining horizontal space
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  other.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  other.category,
                                  style: const TextStyle(
                                    color: Color(0xFF1B4D2E),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            other.nameTa,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            other.suitsDescription,
                            style: TextStyle(fontSize: 11, color: textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Divider(height: 1, thickness: 0.6, color: border),
                const SizedBox(height: 8),

                // Bottom Row: Badges (Capacity, Cost, Time) + Action Button
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildMiniBadge(Icons.scale_outlined, '${other.maxCapacityKg.toStringAsFixed(0)} kg'),
                          _buildMiniBadge(Icons.currency_rupee, '₹${otherCost.toStringAsFixed(0)}'),
                          _buildMiniBadge(Icons.access_time, other.estimatedArrivalMins),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        side: const BorderSide(color: Color(0xFF1B4D2E), width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedVehicle = other;
                          _currentStep = 2;
                        });
                      },
                      child: Text(
                        state.isTamil ? 'தேர்வு செய்' : 'Select',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B4D2E),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  // ============================================================
  // STEP 3: ROUTE & COST PREVIEW
  // ============================================================
  Widget _buildStep3RoutePreview(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final cost = SmartTransportationService.calculateCost(_selectedVehicle, 12.4);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Route Map Preview Canvas
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFE4EDE5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.alt_route_rounded, size: 48, color: Color(0xFF1B4D2E)),
                    SizedBox(height: 8),
                    Text('Route: Veerapandi ➔ NH544 ➔ Erode Central Hub', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                  ],
                ),
              ),
              Positioned(
                bottom: 10,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
                  child: const Text('12.4 km • Low Traffic', style: TextStyle(color: Colors.white, fontSize: 10)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Route Metric Cards
        Row(
          children: [
            Expanded(child: _buildMetricCard('Distance', '12.4 km', cardBg, border, textPrimary, textMuted)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('Est. Time', '35 mins', cardBg, border, textPrimary, textMuted)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('Est. Cost', '₹${cost.toStringAsFixed(0)}', cardBg, border, const Color(0xFF1B4D2E), textMuted)),
          ],
        ),

        const SizedBox(height: 16),

        // Route Highlights Card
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
              Text('Route Highlights', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 10),
              _buildHighlightRow(Icons.check_circle, 'Mostly via NH544 national highway'),
              _buildHighlightRow(Icons.check_circle, 'Good asphalt road condition'),
              _buildHighlightRow(Icons.check_circle, 'Direct access to APMC weighbridge gate'),
              _buildHighlightRow(Icons.check_circle, 'Avoids congested town center'),
            ],
          ),
        ),

        const SizedBox(height: 24),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4D2E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => _currentStep = 3),
          child: const Text('Confirm Booking', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // STEP 4: BOOKING CONFIRMATION
  // ============================================================
  Widget _buildStep4Confirmation(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final v = _selectedVehicle;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Green Check Icon
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 48),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Booking Confirmed!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'Your vehicle has been assigned • ID: F2H-TRP-4387',
            style: TextStyle(fontSize: 12, color: textMuted),
          ),
        ),

        const SizedBox(height: 20),

        // Driver Details Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF1B4D2E),
                    child: const Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.driverName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text('${v.driverRating} (${v.driverTrips} trips)', style: TextStyle(fontSize: 12, color: textMuted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (v.driverPhone != null && v.driverPhone!.trim().isNotEmpty)
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFE8F5E9),
                        foregroundColor: const Color(0xFF1B4D2E),
                      ),
                      icon: const Icon(Icons.phone),
                      onPressed: () => _callDriver(v.driverPhone),
                    ),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Vehicle: ${v.name}', style: TextStyle(fontSize: 12, color: textMuted)),
                  Text(v.vehicleNumber, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Status Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: const [
              Icon(Icons.info_outline, color: Color(0xFF1B4D2E), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Driver is on the way to your pickup location. You will receive an SMS alert upon arrival.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF1B4D2E)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4D2E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => _currentStep = 4),
          child: const Text('View Live Tracking', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            side: BorderSide(color: border),
          ),
          onPressed: () => setState(() => _currentStep = 5),
          child: Text('View Timeline Milestones', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // STEP 5: LIVE TRACKING (MAP)
  // ============================================================
  Widget _buildStep5LiveTracking(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final v = _selectedVehicle;

    return Column(
      children: [
        // Map Area
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE4EDE5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(color: Color(0xFF1B4D2E), shape: BoxShape.circle),
                        child: const Icon(Icons.local_shipping, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Driver is 8 mins away',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1B4D2E)),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                    child: const Text('ETA: 8 Mins • Driver En Route', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Driver Card & Switch
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFF1B4D2E),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(v.driverName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
                            Text('${v.vehicleNumber} • Mini Truck', style: TextStyle(fontSize: 11, color: textMuted)),
                          ],
                        ),
                      ),
                      if (v.driverPhone != null && v.driverPhone!.trim().isNotEmpty)
                        IconButton(
                          style: IconButton.styleFrom(backgroundColor: const Color(0xFFE8F5E9)),
                          icon: const Icon(Icons.phone, color: Color(0xFF1B4D2E)),
                          onPressed: () => _callDriver(v.driverPhone),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => setState(() => _currentStep = 5),
                  child: const Text('View Full Status Timeline', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STEP 6: BOOKING TIMELINE
  // ============================================================
  Widget _buildStep6Timeline(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final milestones = [
      {'title': 'Searching for vehicle', 'time': '10:15 AM', 'done': true, 'current': false},
      {'title': 'Vehicle assigned (TN 38 AB 7421)', 'time': '10:17 AM', 'done': true, 'current': false},
      {'title': 'Driver en route to farm', 'time': '10:22 AM', 'done': true, 'current': true},
      {'title': 'Arrived at pickup location', 'time': 'Est. 10:30 AM', 'done': false, 'current': false},
      {'title': 'Produce loaded & weighed', 'time': 'Pending', 'done': false, 'current': false},
      {'title': 'On the way to APMC Hub', 'time': 'Pending', 'done': false, 'current': false},
      {'title': 'Delivered at Mandi Hub', 'time': 'Pending', 'done': false, 'current': false},
    ];

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        Text('Booking Timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 4),
        Text('Live tracking of your farm transport', style: TextStyle(fontSize: 12, color: textMuted)),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
          ),
          child: Column(
            children: milestones.map((m) {
              final done = m['done'] as bool;
              final current = m['current'] as bool;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(
                      done ? Icons.check_circle : (current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                      color: done ? const Color(0xFF2E7D32) : (current ? const Color(0xFF1B4D2E) : Colors.grey),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m['title'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: (done || current) ? FontWeight.bold : FontWeight.normal,
                              color: current ? const Color(0xFF1B4D2E) : textPrimary,
                            ),
                          ),
                          Text(m['time'] as String, style: TextStyle(fontSize: 10, color: textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4D2E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => _currentStep = 6),
          child: const Text('Simulate Delivery Complete (View Trip Summary)', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // STEP 7: TRIP SUMMARY
  // ============================================================
  Widget _buildStep7TripSummary(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 40),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('Trip Completed!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary)),
        ),
        Center(
          child: Text('Your produce has reached Erode Central Regulated Hub', style: TextStyle(fontSize: 12, color: textMuted)),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 0.8),
          ),
          child: Column(
            children: [
              _buildTripRow('Pickup Location', _pickupLocation, textPrimary, textMuted),
              const Divider(height: 16),
              _buildTripRow('Drop Location', _dropHub, textPrimary, textMuted),
              const Divider(height: 16),
              _buildTripRow('Distance', '12.4 km', textPrimary, textMuted),
              const Divider(height: 16),
              _buildTripRow('Total Cost', '₹1,200', const Color(0xFF1B4D2E), textMuted, isBold: true),
              const Divider(height: 16),
              _buildTripRow('Pickup Time', '10:30 AM', textPrimary, textMuted),
              const Divider(height: 16),
              _buildTripRow('Delivered Time', '11:05 AM', textPrimary, textMuted),
            ],
          ),
        ),

        const SizedBox(height: 24),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4D2E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Back to Home', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // STEP 8: ALL VEHICLE FLEET FILTER
  // ============================================================
  Widget _buildStep8AllVehicles(
    BuildContext context,
    FarmFlowState state,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    final filtered = SmartTransportationService.fleet.where((v) {
      if (_vehicleFilter == 'All') return true;
      return v.category == _vehicleFilter;
    }).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Filter Tabs: All, Traditional, Small, Medium, Large
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['All', 'Traditional', 'Small', 'Medium', 'Large'].map((cat) {
            final isSel = _vehicleFilter == cat;
            return InkWell(
              onTap: () => setState(() => _vehicleFilter = cat),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSel ? const Color(0xFF1B4D2E) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isSel ? const Color(0xFF1B4D2E) : border),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                    color: isSel ? Colors.white : textMuted,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // ── Featured: Bullock Cart Banner ──────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2E7D32), Color(0xFF1B4D2E)],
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
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🐂', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bullock Cart · மாட்டு வண்டி',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Traditional farm transport · Up to 500 kg · ₹150 flat + ₹8/km',
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Short-distance field-to-road haulage',
                      style: TextStyle(fontSize: 10, color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        ...filtered.map((vehicle) {
          final cost = SmartTransportationService.calculateCost(vehicle, 12.4);
          final isBullockCart = vehicle.id == 'bullock_cart';
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isBullockCart ? const Color(0xFF2E7D32) : border,
                width: isBullockCart ? 1.5 : 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle image — Bullock cart gets emoji visual, others get real photo
                if (isBullockCart)
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🐂🛒', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 6),
                        Text(
                          'மாட்டு வண்டி · Bullock Cart',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1B4D2E),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: VehicleImageWidget(vehicleId: vehicle.id, height: 120, width: double.infinity, borderRadius: 10),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        vehicle.name,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      isBullockCart ? '₹${cost.toStringAsFixed(0)}' : '₹${cost.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Capacity: ${vehicle.maxCapacityKg.toStringAsFixed(0)} kg • ${vehicle.suitsDescription}',
                  style: TextStyle(fontSize: 11, color: textMuted),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedVehicle = vehicle;
                      _currentStep = 2;
                    });
                  },
                  child: const Text('Book Vehicle', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
      ],
    );
  }

  // Helpers
  static Widget _buildStepIndicator(String num, String label, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: active ? const Color(0xFF1B4D2E) : Colors.grey.shade400,
          child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? const Color(0xFF1B4D2E) : Colors.grey)),
      ],
    );
  }

  static Widget _buildStepLine() {
    return Container(width: 20, height: 1.5, margin: const EdgeInsets.symmetric(horizontal: 4), color: Colors.grey.shade300);
  }

  static Widget _buildSpecItem(String title, String val, Color textPrimary, Color textMuted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 10, color: textMuted)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
      ],
    );
  }

  static Widget _buildMiniBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: const Color(0xFF1B4D2E)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
        ],
      ),
    );
  }

  static Widget _buildMetricCard(String title, String val, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border, width: 0.8)),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 10, color: textMuted)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
        ],
      ),
    );
  }

  static Widget _buildHighlightRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  static Widget _buildTripRow(String title, String val, Color textPrimary, Color textMuted, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontSize: 12, color: textMuted)),
        Text(val, style: TextStyle(fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: textPrimary)),
      ],
    );
  }
}
