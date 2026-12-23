import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/customer_demo_model.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/demo_mode_widgets.dart';
import 'crop_details_screen.dart';
import 'marketplace_screen.dart';
import 'notifications_screen.dart';

/// Customer Demo & Guest Explorer Home Dashboard.
/// Allows browsing fresh agricultural products, searching/filtering, viewing
/// crop details, and (for Customer Demo) placing & tracking in-memory sample orders.
/// Guest users receive a clear login prompt when attempting restricted actions.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  CropCategory? _selectedCategory;
  String _searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CropItem> get _filteredProducts {
    return MasterCropCatalogue.allCrops.where((crop) {
      if (_selectedCategory != null && crop.category != _selectedCategory) {
        return false;
      }
      if (_searchText.trim().isNotEmpty) {
        final q = _searchText.trim().toLowerCase();
        return crop.nameEn.toLowerCase().contains(q) ||
            crop.nameTa.toLowerCase().contains(q) ||
            crop.preferredRegion.toLowerCase().contains(q);
      }
      return true;
    }).take(16).toList();
  }

  void _onOrderSample(
    BuildContext context,
    FarmFlowState state,
    CropItem crop,
  ) {
    if (state.isGuest) {
      showGuestLoginPrompt(
        context,
        state,
        actionName: state.isTamil
            ? 'மாதிரி ஆர்டர்'
            : 'place a sample order',
      );
      return;
    }

    final qtyController = TextEditingController(text: '5');
    final isDark = state.isDarkMode;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final qty = double.tryParse(qtyController.text.trim()) ?? 0;
            final total = qty * crop.basePricePerKg;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CropImageWidget(
                        cropName: crop.nameEn,
                        size: 48,
                        borderRadius: 12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil ? crop.nameTa : crop.nameEn,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppTheme.darkTextPrimary
                                    : AppTheme.lightTextPrimary,
                              ),
                            ),
                            Text(
                              '₹${crop.basePricePerKg.toStringAsFixed(0)}/kg • ${crop.preferredRegion}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextMuted
                                    : AppTheme.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setSheetState(() {}),
                    decoration: InputDecoration(
                      labelText: state.isTamil
                          ? 'அளவு (கிலோ)'
                          : 'Sample Quantity (kg)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF63).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.isTamil
                              ? 'மாதிரி மொத்தத் தொகை'
                              : 'Estimated Sample Total',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '₹${total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B4D2E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: qty <= 0
                          ? null
                          : () {
                              final order = CustomerDemoOrder(
                                id: 'ORD-DEMO-${DateTime.now().millisecondsSinceEpoch % 10000}',
                                cropName: crop.nameEn,
                                cropNameTa: crop.nameTa,
                                quantityKg: qty,
                                pricePerKg: crop.basePricePerKg,
                                status: 'Confirmed (Demo)',
                                sellerName: crop.farmerName,
                                district: crop.preferredRegion,
                                orderDate: DateTime.now(),
                              );
                              state.placeDemoOrder(order);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Sample order placed for ${crop.nameEn} (${qty.toStringAsFixed(0)} kg).',
                                  ),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text(
                        state.isTamil
                            ? 'மாதிரி ஆர்டர் உறுதி செய்க'
                            : 'Place Sample Order',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4D2E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final primary =
        isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg =
        isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isGuest
                              ? (state.isTamil
                                  ? 'வணக்கம், விருந்தினர்'
                                  : 'Welcome, Guest')
                              : (state.isTamil
                                  ? 'வணக்கம், ${state.currentUser.nameTa}'
                                  : 'Welcome, ${state.currentUser.name}'),
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.isTamil
                              ? 'விவசாயிகளிடமிருந்து நேரடியாக புதிய விளைபொருட்கள்'
                              : 'Farm-fresh produce direct from verified growers',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: textPrimary,
                          size: 26,
                        ),
                        if (state.unreadNotificationCount > 0)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD4AF63),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Hero card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0E291A),
                      Color(0xFF1A462C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFD4AF63).withValues(alpha: 0.35),
                    width: 0.9,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.eco_rounded,
                          color: Color(0xFFEBD39A),
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          state.isGuest
                              ? (state.isTamil
                                  ? 'பொது சந்தை உலாவல்'
                                  : 'PUBLIC MARKET EXPLORER')
                              : (state.isTamil
                                  ? 'நேரடி வாடிக்கையாளர் டெமோ'
                                  : 'DIRECT CUSTOMER DEMO'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEBD39A),
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.isTamil
                          ? 'புதிய அறுவடை பொருட்களைத் தேர்ந்தெடுக்கவும்'
                          : 'From Fertile Soil Direct to Every Home',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MarketplaceScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.storefront_rounded, size: 17),
                      label: Text(
                        state.isTamil
                            ? 'முழு சந்தையைப் பார்க்க'
                            : 'Explore Full Marketplace',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF63),
                        foregroundColor: const Color(0xFF0C1A12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Search bar
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchText = val),
                decoration: InputDecoration(
                  hintText: state.isTamil
                      ? 'காய்கறிகள், பழங்கள், தானியங்கள் தேடு...'
                      : 'Search fresh crops, grains, spices...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchText.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchText = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: cardBg,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: border),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Category filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _CategoryChip(
                      label: state.isTamil ? 'அனைத்தும்' : 'All',
                      selected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                      isDark: isDark,
                    ),
                    ...CropCategory.values.map(
                      (cat) => _CategoryChip(
                        label: cat.name[0].toUpperCase() + cat.name.substring(1),
                        selected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Sample orders section (only for Customer Demo, hidden for Guests)
              if (!state.isGuest && state.demoOrders.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isTamil ? 'எனது மாதிரி ஆர்டர்கள்' : 'My Sample Orders',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      '${state.demoOrders.length} demo orders',
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: state.demoOrders.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, idx) {
                      final order = state.demoOrders[idx];
                      return Container(
                        width: 230,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            CropImageWidget(
                              cropName: order.cropName,
                              size: 52,
                              borderRadius: 10,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    state.isTamil
                                        ? order.cropNameTa
                                        : order.cropName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${order.quantityKg.toStringAsFixed(0)} kg • ₹${order.totalAmount.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B4D2E)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      order.status,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Fresh Products grid
              Text(
                state.isTamil
                    ? 'கிடைக்கும் விளைபொருட்கள்'
                    : 'Fresh Harvest Products',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (products.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded, size: 40, color: textMuted),
                      const SizedBox(height: 8),
                      Text(
                        state.isTamil
                            ? 'பொருட்கள் எதுவும் கிடைக்கவில்லை'
                            : 'No products match your search.',
                        style: TextStyle(color: textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, idx) {
                    final crop = products[idx];
                    final photoEntry = RealCropRepository.getCropEntry(crop.nameEn);
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CropDetailsScreen(
                              cropItem: crop,
                              cropName: crop.nameEn,
                              customPrice: crop.basePricePerKg,
                              availableQuantity: photoEntry.defaultAvailableQuantity,
                              district: crop.preferredRegion,
                              farmerName: crop.farmerName,
                              isVerified: false,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14),
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: CropImageWidget(
                                    cropName: crop.nameEn,
                                    size: 160,
                                    borderRadius: 0,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.isTamil ? crop.nameTa : crop.nameEn,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '₹${crop.basePricePerKg.toStringAsFixed(0)}/kg • ${crop.preferredRegion}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 32,
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          _onOrderSample(context, state, crop),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: primary,
                                        side: BorderSide(color: primary),
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: Text(
                                        state.isGuest
                                            ? (state.isTamil ? 'பார்க்க' : 'Order')
                                            : (state.isTamil ? 'ஆர்டர்' : 'Sample Order'),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isDark;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFF1B4D2E),
        backgroundColor:
            isDark ? AppTheme.darkSecondarySurface : AppTheme.lightSecondarySurface,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected
              ? Colors.white
              : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
        ),
      ),
    );
  }
}
