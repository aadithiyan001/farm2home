import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_model.dart';
import '../models/booking_model.dart';
import '../models/crop_catalogue.dart';
import '../models/customer_demo_model.dart';
import '../models/farmer_models.dart';
import '../models/produce_model.dart';
import '../models/marketplace_listing_model.dart';
import '../services/ai_procurement_service.dart';
import '../services/demo_session_service.dart';
import '../services/farmer_repository.dart';
import '../services/offline_sync_service.dart';
import '../localization/app_strings.dart';

/// Supported language codes
const List<String> kSupportedLanguages = ['en', 'ta', 'hi', 'ml', 'te', 'kn'];

class FarmFlowState extends ChangeNotifier {
  static const String _prefKeyLanguage = 'pref_language_code';
  static const String _prefKeyTheme = 'pref_theme_mode';

  String _languageCode = 'en';
  ThemeMode _themeMode = ThemeMode.light; // Default to Light Mode
  UserProfile _currentUser = UserProfile.defaultFarmer;
  String _selectedDistrict = 'Erode';

  final List<SlotBooking> _bookings = [];
  final List<MarketplaceListing> _customListings = [];
  final List<CustomerDemoOrder> _demoOrders = [];
  SlotBooking? _currentActiveBooking;
  ProduceRegistration? _currentProduce;
  DetailedAiRecommendation? _currentRecommendation;

  // Marketplace Filters & Sort
  CropCategory? _selectedCategory;
  String _searchQuery = '';
  double? _minRating;
  String _sortOption = 'rating_desc';

  // Authentication & Demo Session State (single source of truth)
  bool _isAuthenticated = false;
  bool _isDemoMode = false;
  bool _isSessionReady = false;
  UserRole? _activeRole;

  FarmFlowState([SharedPreferences? initialPrefs]) {
    _seedDemoData();

    // Initialize offline sync service
    OfflineSyncService.instance.initialize();

    if (initialPrefs != null) {
      _applyPreferences(initialPrefs);
    } else {
      // Load persisted preferences asynchronously
      _loadPreferences();
    }
  }

  void _seedDemoData() {
    _bookings.clear();
    _customListings.clear();
    _demoOrders.clear();

    // Seed initial sample booking so tracking and dashboard work out of the box
    final sampleBooking = AiProcurementService.getInitialSampleBooking();
    _bookings.add(sampleBooking);
    _currentActiveBooking = sampleBooking;

    // Seed sample farmer produce listing in marketplace
    _customListings.add(
      MarketplaceListing(
        id: 'LST-001',
        cropName: 'Tomato',
        cropNameTa: 'தக்காளி',
        quantityKg: 850.0,
        pricePerKg: 28.0,
        qualityGrade: 'Grade A',
        availableDate: DateTime.now(),
        location: 'Perundurai West Hub',
        farmerName: 'Demo Farmer',
        contactPhone: '',
        isFarmerListing: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    );

    // Seed sample customer/demo orders (in-memory only)
    _demoOrders.addAll(CustomerDemoOrder.defaultSampleOrders());
  }

  void _applyPreferences(SharedPreferences prefs) {
    final savedLang = prefs.getString(_prefKeyLanguage);
    final savedTheme = prefs.getString(_prefKeyTheme);
    if (savedLang != null && kSupportedLanguages.contains(savedLang)) {
      _languageCode = savedLang;
    }
    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (savedTheme == 'system') {
      _themeMode = ThemeMode.system;
    }

    // Restore an active demo session ONLY if explicitly persisted and not logged out.
    final savedDemoRole = DemoSessionService.instance.readSavedDemoRole(prefs);
    if (savedDemoRole != null) {
      _activeRole = savedDemoRole;
      _isDemoMode = true;
      _isAuthenticated = true;
      _currentUser = _profileForRole(savedDemoRole);
    } else {
      // Legacy SharedPreferences phone-OTP keys are never trusted to skip login.
      _isAuthenticated = false;
      _activeRole = null;
    }
    _isSessionReady = true;
  }

  UserProfile _profileForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return UserProfile.defaultFarmer;
      case UserRole.customer:
        return UserProfile.defaultCustomer;
      case UserRole.guest:
        return UserProfile.defaultGuest;
      case UserRole.hubManager:
        return UserProfile.defaultHubManager;
    }
  }

  // ─────────────────────────────────
  // Persistence — load on startup
  // ─────────────────────────────────
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _applyPreferences(prefs);
      notifyListeners();
    } catch (e) {
      debugPrint('[FarmFlow] Failed to load preferences: $e');
    }
  }

  Future<void> _savePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyLanguage, _languageCode);
      final themeStr = _themeMode == ThemeMode.light
          ? 'light'
          : _themeMode == ThemeMode.dark
              ? 'dark'
              : 'system';
      await prefs.setString(_prefKeyTheme, themeStr);
    } catch (e) {
      debugPrint('[FarmFlow] Failed to save preferences: $e');
    }
  }

  // ─────────────────────────────────
  // Getters — auth & core
  // ─────────────────────────────────
  String get languageCode => _languageCode;

  /// Backward-compatible getter — true if Tamil is selected
  bool get isTamil => _languageCode == 'ta';

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  UserProfile get currentUser => _currentUser;
  UserRole? get activeRole => _activeRole;
  bool get isFarmer => _currentUser.role == UserRole.farmer;
  bool get isCustomer => _currentUser.role == UserRole.customer;
  bool get isGuest => _currentUser.role == UserRole.guest;
  bool get isHubManager => _currentUser.role == UserRole.hubManager;
  bool get isDemoMode => _isDemoMode;
  bool get isAuthenticated => _isAuthenticated;
  bool get isSessionReady => _isSessionReady;
  bool get hasValidSession => _isAuthenticated && _activeRole != null;
  String get selectedDistrict => _selectedDistrict;
  bool get isRegistered => _isAuthenticated;
  List<CustomerDemoOrder> get demoOrders => List.unmodifiable(_demoOrders);

  String get activeRoleLabel {
    final role = _activeRole ?? _currentUser.role;
    switch (role) {
      case UserRole.farmer:
        return isTamil ? 'விவசாயி டெமோ' : 'Farmer Demo';
      case UserRole.customer:
        return isTamil ? 'வாடிக்கையாளர் டெமோ' : 'Customer Demo';
      case UserRole.guest:
        return isTamil ? 'விருந்தினர் முறை' : 'Guest Mode';
      case UserRole.hubManager:
        return isTamil ? 'மைய அலுவலர் டெமோ' : 'Hub Demo';
    }
  }

  // ─────────────────────────────────
  // Getters — bookings
  // ─────────────────────────────────
  List<SlotBooking> get bookings => List.unmodifiable(_bookings);
  SlotBooking? get currentActiveBooking => _currentActiveBooking;
  ProduceRegistration? get currentProduce => _currentProduce;
  DetailedAiRecommendation? get currentRecommendation => _currentRecommendation;

  // ─────────────────────────────────
  // Getters — marketplace
  // ─────────────────────────────────
  CropCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  double? get minRating => _minRating;
  String get sortOption => _sortOption;

  // ─────────────────────────────────
  // Getters — farmer repository (live)
  // ─────────────────────────────────
  FarmerRepository get repo => FarmerRepository.instance;

  List<HarvestLot> get harvestLots =>
      FarmerRepository.instance.getHarvestLots(farmerId: _currentUser.id);

  List<AppNotification> get notifications =>
      FarmerRepository.instance.getNotifications();

  int get unreadNotificationCount =>
      FarmerRepository.instance.unreadCount;

  // ─────────────────────────────────
  // Actions — produce
  // ─────────────────────────────────
  void setCurrentProduce(ProduceRegistration? produce) {
    _currentProduce = produce;
    notifyListeners();
  }

  void setCurrentRecommendation(DetailedAiRecommendation? rec) {
    _currentRecommendation = rec;
    notifyListeners();
  }

  // ─────────────────────────────────
  // Actions — language & theme
  // ─────────────────────────────────

  /// Legacy toggle: cycles between 'en' and 'ta'.
  /// Prefer setLanguage(code) for full 6-language support.
  void toggleLanguage() {
    _languageCode = _languageCode == 'en' ? 'ta' : 'en';
    _savePreferences();
    notifyListeners();
  }

  void setLanguage(String code) {
    if (!kSupportedLanguages.contains(code)) return;
    if (_languageCode != code) {
      _languageCode = code;
      _savePreferences();
      notifyListeners();
    }
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _savePreferences();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      _savePreferences();
      notifyListeners();
    }
  }

  // ─────────────────────────────────
  // Actions — user profile
  // ─────────────────────────────────
  void setUserProfile(UserProfile profile) {
    _currentUser = profile;
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _activeRole = role;
    _currentUser = _profileForRole(role);
    notifyListeners();
  }

  /// Starts an isolated local demo session for Farmer, Customer, Guest, or Hub role.
  /// Never accesses private user records.
  Future<void> enterDemoMode(UserRole role) async {
    _activeRole = role;
    _isDemoMode = true;
    _isAuthenticated = true;
    _currentUser = _profileForRole(role);
    _seedDemoData();
    resetMarketplaceFilters();
    await DemoSessionService.instance.startDemoSession(role);
    notifyListeners();
  }

  /// Places a sample order strictly in local in-memory demo state.
  /// Guests cannot place orders.
  bool placeDemoOrder(CustomerDemoOrder order) {
    if (isGuest) return false;
    _demoOrders.insert(0, order);
    FarmerRepository.instance.addNotification(
      AppNotification(
        id: 'NOTIF-ORD-${DateTime.now().millisecondsSinceEpoch}',
        type: NotificationType.procurementStatus,
        title: 'Demo Order Placed: ${order.cropName}',
        body:
            '${order.quantityKg.toStringAsFixed(0)} kg ordered (₹${order.totalAmount.toStringAsFixed(0)} sample total).',
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  /// Resets in-memory sample listings, bookings, orders, and filters.
  void resetDemoData() {
    _seedDemoData();
    _currentProduce = null;
    _currentRecommendation = null;
    _selectedCategory = null;
    _searchQuery = '';
    _minRating = null;
    _sortOption = 'rating_desc';
    notifyListeners();
  }

  /// Clears active demo session, any legacy auth flags,
  /// and resets authentication-related application state.
  Future<void> logout() async {
    await DemoSessionService.instance.clearSession();
    _isAuthenticated = false;
    _isDemoMode = false;
    _activeRole = null;
    _currentUser = UserProfile.defaultFarmer;
    _currentProduce = null;
    _currentRecommendation = null;
    _selectedCategory = null;
    _searchQuery = '';
    _minRating = null;
    _sortOption = 'rating_desc';
    _seedDemoData();
    notifyListeners();
  }

  // ─────────────────────────────────
  // Marketplace Listings (Functional)
  // ─────────────────────────────────
  List<MarketplaceListing> get customListings => List.unmodifiable(_customListings);

  void addMarketplaceListing(MarketplaceListing listing) {
    _customListings.insert(0, listing);

    // Queue action if offline
    if (!isOnline) {
      OfflineSyncService.instance.queueAction(
        actionType: 'CREATE_MARKETPLACE_LISTING',
        payload: listing.toJson(),
      );
    }

    FarmerRepository.instance.addNotification(
      AppNotification(
        id: 'NOTIF-LST-${DateTime.now().millisecondsSinceEpoch}',
        type: NotificationType.highDemand,
        title: 'Produce Lot Listed: ${listing.cropName}',
        body: '${listing.quantityKg.toStringAsFixed(0)} kg listed at ₹${listing.pricePerKg.toStringAsFixed(0)}/kg. Active on APMC buyer board.',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  // ─────────────────────────────────
  // Offline Sync State
  // ─────────────────────────────────
  bool get isOnline => OfflineSyncService.instance.isOnline;
  String get syncStatusText => OfflineSyncService.instance.isOnline
      ? 'Online • APMC data synced'
      : 'Offline Mode • Showing cached data';
  String get lastUpdatedText => OfflineSyncService.instance.lastUpdatedFormatted;

  Future<void> toggleOfflineMode() async {
    await OfflineSyncService.instance.setOnlineStatus(!isOnline);
    notifyListeners();
  }

  Future<void> syncData() async {
    await OfflineSyncService.instance.synchronize();
    notifyListeners();
  }

  void registerFarmer({
    required String name,
    required String mobile,
    String? aadhaarLast4,
    required String location,
    String? username,
  }) {
    _currentUser = UserProfile(
      id: 'FARMER-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      nameTa: name,
      phone: mobile,
      location: location,
      locationTa: location,
      role: UserRole.farmer,
      centreOrVillage: location,
      isVerified: false,
      username: username ?? name.toLowerCase().replaceAll(' ', '.'),
      aadhaarLast4: aadhaarLast4,
    );
    _activeRole = UserRole.farmer;
    _isAuthenticated = true;

    FarmerRepository.instance.addNotification(
      AppNotification(
        id: 'NOTIF-REG-${DateTime.now().millisecondsSinceEpoch}',
        type: NotificationType.procurementStatus,
        title: 'Welcome to Farm2Home!',
        body: 'Your farmer profile has been created. Start by listing your produce.',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  void setDistrict(String district) {
    _selectedDistrict = district;
    notifyListeners();
  }

  void updateCurrentUser(UserProfile updated) {
    _currentUser = updated;
    if (updated.district.isNotEmpty) {
      _selectedDistrict = updated.district;
    }
    notifyListeners();
  }


  // ─────────────────────────────────
  // Actions — bookings
  // ─────────────────────────────────
  void addBooking(SlotBooking booking) {
    _bookings.insert(0, booking);
    _currentActiveBooking = booking;
    notifyListeners();
  }

  void selectActiveBooking(SlotBooking booking) {
    _currentActiveBooking = booking;
    notifyListeners();
  }

  // ─────────────────────────────────
  // Actions — harvest lots
  // ─────────────────────────────────
  HarvestLot addHarvestLot({
    required String cropType,
    required String cropVariety,
    required double quantityKg,
    required DateTime harvestDate,
    required String qualityGrade,
    required String location,
    required String storageCondition,
  }) {
    final lot = FarmerRepository.instance.addHarvestLot(
      farmerId: _currentUser.id,
      farmerName: _currentUser.name,
      cropType: cropType,
      cropVariety: cropVariety,
      quantityKg: quantityKg,
      harvestDate: harvestDate,
      qualityGrade: qualityGrade,
      location: location,
      storageCondition: storageCondition,
    );
    notifyListeners();
    return lot;
  }

  void updateLotStatus(String lotId, HarvestStatus status) {
    FarmerRepository.instance.updateLotStatus(lotId, status);
    notifyListeners();
  }

  void advanceLotStatus(String lotId) {
    FarmerRepository.instance.advanceLotStatus(lotId);
    notifyListeners();
  }

  void verifyQuality(String lotId) {
    FarmerRepository.instance.verifyQuality(lotId);
    notifyListeners();
  }

  SaleTransaction procureLot(
    String lotId, {
    double? pricePerKg,
    String? buyerName,
  }) {
    final txn = FarmerRepository.instance.procureLot(
      lotId,
      pricePerKg: pricePerKg,
      buyerName: buyerName,
    );
    notifyListeners();
    return txn;
  }

  void settlePayment(String transactionId) {
    FarmerRepository.instance.settlePayment(transactionId);
    notifyListeners();
  }

  void assignCentreToLot(
    String lotId,
    String centreId,
    String centreName,
    String tokenNumber,
    String timeSlot,
  ) {
    FarmerRepository.instance.assignCentreToLot(
      lotId,
      centreId,
      centreName,
      tokenNumber,
      timeSlot,
    );
    notifyListeners();
  }

  WeighbridgeToken generateWeighbridgeToken({
    required HarvestLot lot,
    required String centreName,
    required String centreAddress,
    required String timeSlot,
    required String vehicleType,
    String? vehicleNumber,
  }) {
    final tkn = FarmerRepository.instance.generateWeighbridgeToken(
      lot: lot,
      centreName: centreName,
      centreAddress: centreAddress,
      timeSlot: timeSlot,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber,
    );
    notifyListeners();
    return tkn;
  }

  List<SaleTransaction> get transactions =>
      FarmerRepository.instance.getTransactions(farmerId: _currentUser.id);

  List<WeighbridgeToken> get tokens =>
      FarmerRepository.instance.getWeighbridgeTokens(farmerId: _currentUser.id);

  DailySummary getSummary({String period = 'Today'}) {
    return FarmerRepository.instance.getSummary(
      farmerId: _currentUser.id,
      period: period == '1 Month' ? '1M' : (period == '1 Week' ? '1W' : 'Today'),
    );
  }

  BuyerMatch? getBuyerMatch(String lotId) {
    try {
      final lot = harvestLots.firstWhere((l) => l.lotId == lotId);
      return FarmerRepository.instance.getBuyerMatch(lot);
    } catch (_) {
      if (harvestLots.isNotEmpty) {
        return FarmerRepository.instance.getBuyerMatch(harvestLots.first);
      }
      return null;
    }
  }

  ProduceAggregation? getProduceAggregation(String lotId) {
    try {
      final lot = harvestLots.firstWhere((l) => l.lotId == lotId);
      return FarmerRepository.instance.getProduceAggregation(lot);
    } catch (_) {
      if (harvestLots.isNotEmpty) {
        return FarmerRepository.instance.getProduceAggregation(harvestLots.first);
      }
      return null;
    }
  }

  LogisticsRecommendation? getLogisticsRecommendation(String lotId) {
    try {
      final lot = harvestLots.firstWhere((l) => l.lotId == lotId);
      return FarmerRepository.instance.getLogisticsRecommendation(lot, 'Erode Central Hub');
    } catch (_) {
      if (harvestLots.isNotEmpty) {
        return FarmerRepository.instance.getLogisticsRecommendation(harvestLots.first, 'Erode Central Hub');
      }
      return null;
    }
  }

  // ─────────────────────────────────
  // Actions — notifications
  // ─────────────────────────────────
  void markAllNotificationsRead() {
    FarmerRepository.instance.markAllRead();
    notifyListeners();
  }

  void markNotificationRead(String id) {
    FarmerRepository.instance.markRead(id);
    notifyListeners();
  }

  // ─────────────────────────────────
  // Marketplace filter actions
  // ─────────────────────────────────
  void setSelectedCategory(CropCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setMinRating(double? rating) {
    _minRating = rating;
    notifyListeners();
  }

  void setSortOption(String sort) {
    _sortOption = sort;
    notifyListeners();
  }

  void resetMarketplaceFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    _minRating = null;
    _sortOption = 'rating_desc';
    notifyListeners();
  }

  // ─────────────────────────────────
  // Filtered & Sorted Crops
  // ─────────────────────────────────
  List<CropItem> getFilteredCrops() {
    var list = List<CropItem>.from(MasterCropCatalogue.allCrops);

    if (_selectedCategory != null) {
      list = list.where((crop) => crop.category == _selectedCategory).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((crop) {
        return crop.nameEn.toLowerCase().contains(q) ||
            crop.nameTa.toLowerCase().contains(q) ||
            crop.preferredRegion.toLowerCase().contains(q) ||
            crop.location.toLowerCase().contains(q);
      }).toList();
    }

    if (_minRating != null) {
      list = list.where((crop) => crop.rating >= _minRating!).toList();
    }

    if (_sortOption == 'rating_desc') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortOption == 'rating_asc') {
      list.sort((a, b) => a.rating.compareTo(b.rating));
    } else if (_sortOption == 'price_asc') {
      list.sort((a, b) => a.basePricePerKg.compareTo(b.basePricePerKg));
    } else if (_sortOption == 'price_desc') {
      list.sort((a, b) => b.basePricePerKg.compareTo(a.basePricePerKg));
    }

    return list;
  }

  // ─────────────────────────────────
  // Localization
  // ─────────────────────────────────
  String tr(String key, {Map<String, String>? params}) {
    return AppStrings.tr(key, _languageCode, params: params);
  }

  /// Returns the display name of the current language in that language
  String get currentLanguageDisplayName {
    const names = {
      'en': 'English',
      'ta': 'தமிழ்',
      'hi': 'हिन्दी',
      'ml': 'മലയാളം',
      'te': 'తెలుగు',
      'kn': 'ಕನ್ನಡ',
    };
    return names[_languageCode] ?? 'English';
  }
}

// InheritedNotifier to provide FarmFlowState throughout widget tree
class FarmFlowProvider extends InheritedNotifier<FarmFlowState> {
  const FarmFlowProvider({
    super.key,
    required FarmFlowState state,
    required super.child,
  }) : super(notifier: state);

  static FarmFlowState of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<FarmFlowProvider>();
    assert(provider != null, 'No FarmFlowProvider found in context');
    return provider!.notifier!;
  }
}
