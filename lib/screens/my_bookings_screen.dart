import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import 'procurement_tracking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final allBookings = state.bookings;
    // Categorize into Active, Completed, Cancelled
    final activeBookings = allBookings.where((b) =>
        b.status != 'Delivered' && b.status != 'Settled' && b.status != 'Cancelled').toList();
    final completedBookings = allBookings.where((b) =>
        b.status == 'Delivered' || b.status == 'Settled').toList();
    final cancelledBookings = allBookings.where((b) =>
        b.status == 'Cancelled').toList();

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'எனது முன்பதிவுகள்' : 'My Bookings',
            subtitle: 'Tamil Nadu Procurement Logistics',
            onBack: () => Navigator.of(context).maybePop(),
          ),

          // Tabs: Active / Completed / Cancelled
          Container(
            color: isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
            child: TabBar(
              controller: _tabController,
              indicatorColor: primary,
              indicatorWeight: 3,
              labelColor: primary,
              unselectedLabelColor: textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.isTamil ? 'செயலில் உள்ளவை' : 'Active'),
                      if (activeBookings.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${activeBookings.length}',
                            style: TextStyle(fontSize: 10, color: primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(text: state.isTamil ? 'முடிந்தவை' : 'Completed'),
                Tab(text: state.isTamil ? 'ரத்து செய்யப்பட்டவை' : 'Cancelled'),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBookingList(context, activeBookings, 'active', state, isDark, primary, textPrimary, textMuted, cardBg, border),
                _buildBookingList(context, completedBookings, 'completed', state, isDark, primary, textPrimary, textMuted, cardBg, border),
                _buildBookingList(context, cancelledBookings, 'cancelled', state, isDark, primary, textPrimary, textMuted, cardBg, border),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingList(
    BuildContext context,
    List<SlotBooking> list,
    String type,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color cardBg,
    Color border,
  ) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 48, color: textMuted),
            const SizedBox(height: 12),
            Text(
              type == 'active'
                  ? (state.isTamil ? 'செயலில் உள்ள முன்பதிவுகள் இல்லை' : 'No active bookings currently')
                  : type == 'completed'
                      ? (state.isTamil ? 'முடிந்த முன்பதிவுகள் இல்லை' : 'No completed consignments yet')
                      : (state.isTamil ? 'ரத்து செய்யப்பட்ட முன்பதிவுகள் இல்லை' : 'No cancelled bookings'),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final b = list[idx];
        return _buildBookingCard(context, b, state, isDark, primary, textPrimary, textMuted, cardBg, border);
      },
    );
  }

  Widget _buildBookingCard(
    BuildContext context,
    SlotBooking b,
    FarmFlowState state,
    bool isDark,
    Color primary,
    Color textPrimary,
    Color textMuted,
    Color cardBg,
    Color border,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Token & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    b.tokenNumber,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    b.status,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Crop & Hub Info
            Row(
              children: [
                CropImageWidget(cropName: b.crop, size: 52, borderRadius: 12),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.crop} • ${b.quantityKg.toStringAsFixed(0)} kg',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Destination: ${b.centreName}',
                        style: TextStyle(fontSize: 12, color: textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Slot: ${b.timeSlot} • Vehicle: ${b.vehicleType}',
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Divider(height: 24, color: border),

            // Timeline Stepper: Booked ↓ Vehicle Assigned ↓ Pickup ↓ Delivered
            _buildTimelineStepper(b.status, primary, textMuted),

            const SizedBox(height: 14),

            // Actions: Track Live
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProcurementTrackingScreen(booking: b),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.navigation, size: 16),
                label: Text(
                  state.isTamil ? 'நேரலை கண்காணிப்பு & கேட் பாஸ்' : 'Track Consignment & Gate Pass',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStepper(String currentStatus, Color primary, Color textMuted) {
    final steps = ['Booked', 'Vehicle Assigned', 'Pickup', 'Delivered'];
    int currentIndex = 0;
    if (currentStatus == 'Confirmed' || currentStatus == 'Slot Confirmed') currentIndex = 0;
    if (currentStatus == 'Vehicle Assigned' || currentStatus == 'Vehicle Scheduled') currentIndex = 1;
    if (currentStatus == 'Picked Up' || currentStatus == 'In Transit') currentIndex = 2;
    if (currentStatus == 'Delivered' || currentStatus == 'At Hub' || currentStatus == 'Settled') currentIndex = 3;

    return Row(
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i <= currentIndex ? primary : Colors.grey.shade300,
                        ),
                      ),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: i <= currentIndex ? primary : Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          i < currentIndex ? Icons.check : Icons.circle,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i < currentIndex ? primary : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  steps[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: i <= currentIndex ? FontWeight.bold : FontWeight.normal,
                    color: i <= currentIndex ? primary : textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
