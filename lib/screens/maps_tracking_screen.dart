import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/produce_model.dart';
import '../services/device_permission_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'procurement_centre_details_screen.dart';
import 'slot_booking_screen.dart';

// ============================================================
// MAPS TRACKING SCREEN — FULL INTERACTIVE INDIA MAP
// Genuine Interactive Map (flutter_map + OpenStreetMap):
// - Initial view centered on India (lat: 21.5, lon: 78.9, zoom: 4.8)
// - Full interactive pan, pinch-to-zoom, and smooth bounds
// - Real Device Location integration via Geolocator
// - Real distance calculation using device GPS (never hardcoded fake distance)
// - Synchronized MAP / LIST toggle
// - Filters: All, Hubs, Mandis, Transport
// - Agricultural markers: Full Tamil Nadu network + Major All-India mandi hubs
// - Selected marker bottom sheet card with queue, capacity, and Navigate CTA
// ============================================================

enum MapCategory { all, hubs, mandis, transport }

class MapsTrackingScreen extends StatefulWidget {
  final String? initialHubName;
  final String? cropLotId;
  final ProduceRegistration? registration;

  const MapsTrackingScreen({
    super.key,
    this.initialHubName,
    this.cropLotId,
    this.registration,
  });

  @override
  State<MapsTrackingScreen> createState() => _MapsTrackingScreenState();
}

class _MapsTrackingScreenState extends State<MapsTrackingScreen> {
  late final MapController _mapController;
  int _selectedHubIndex = 0;
  bool _isListView = false;
  MapCategory _selectedCategory = MapCategory.all;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Real user device GPS position
  Position? _userPosition;
  bool _isLocating = false;

  // Initial India Center coordinates
  static const LatLng _indiaCenter = LatLng(21.5937, 78.9629);
  static const double _indiaZoom = 4.8;

  // Complete Agricultural Locations List: Tamil Nadu + Major All-India Agricultural Hubs
  final List<Map<String, dynamic>> _allHubs = [
    // ══════════════════════════════════════════════════════════════
    // TAMIL NADU NETWORK (Comprehensive APMC, Mandis & Transport)
    // ══════════════════════════════════════════════════════════════
    // ── ERODE DISTRICT ──────────────────────────────────────
    {
      'name': 'Erode Central Regulated Hub',
      'category': 'hub',
      'district': 'Erode',
      'state': 'Tamil Nadu',
      'address': 'Gate 2, Perundurai Road, Erode',
      'durationMins': 15,
      'latitude': 11.3410,
      'longitude': 77.7172,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '85%',
      'queueWait': '15 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94432 01824',
      'crops': 'Turmeric, Tomato, Coconut, Banana',
      'isDemonstration': false,
    },
    {
      'name': 'Bhavani APMC Yard',
      'category': 'hub',
      'district': 'Erode',
      'state': 'Tamil Nadu',
      'address': 'Bhavani Main Road, Erode',
      'durationMins': 22,
      'latitude': 11.4436,
      'longitude': 77.6823,
      'operatingHours': '06:30 AM - 06:00 PM',
      'capacity': '72%',
      'queueWait': '20 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94438 44921',
      'crops': 'Paddy, Sugarcane, Brinjal',
      'isDemonstration': false,
    },
    {
      'name': 'Perundurai Agro Logistics Park',
      'category': 'transport',
      'district': 'Erode',
      'state': 'Tamil Nadu',
      'address': 'SIPCOT Industrial Area, Perundurai',
      'durationMins': 20,
      'latitude': 11.2750,
      'longitude': 77.5830,
      'operatingHours': '24/7 Operations',
      'capacity': '70%',
      'queueWait': '10 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94431 82910',
      'crops': 'All Commercial Agricultural Freight',
      'isDemonstration': false,
    },
    // ── COIMBATORE DISTRICT ─────────────────────────────────
    {
      'name': 'Coimbatore Vellalore APMC Yard',
      'category': 'hub',
      'district': 'Coimbatore',
      'state': 'Tamil Nadu',
      'address': 'Podanur Main Road, Coimbatore',
      'durationMins': 45,
      'latitude': 10.9700,
      'longitude': 76.9900,
      'operatingHours': '06:00 AM - 07:00 PM',
      'capacity': '90%',
      'queueWait': '40 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 94420 55112',
      'crops': 'Vegetables, Grapes, Coconut',
      'isDemonstration': false,
    },
    {
      'name': 'Pollachi Coconut & Oilseed Mandi',
      'category': 'mandi',
      'district': 'Coimbatore',
      'state': 'Tamil Nadu',
      'address': 'Bazaar Street, Pollachi',
      'durationMins': 65,
      'latitude': 10.6614,
      'longitude': 77.0082,
      'operatingHours': '07:00 AM - 05:00 PM',
      'capacity': '80%',
      'queueWait': '30 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94421 77332',
      'crops': 'Tender Coconut, Copra, Groundnut',
      'isDemonstration': false,
    },
    // ── TIRUPPUR DISTRICT ───────────────────────────────────
    {
      'name': 'Tiruppur Cotton & Grain Yard',
      'category': 'mandi',
      'district': 'Tiruppur',
      'state': 'Tamil Nadu',
      'address': 'Kangeyam Road, Tiruppur',
      'durationMins': 32,
      'latitude': 11.1085,
      'longitude': 77.3411,
      'operatingHours': '08:00 AM - 05:30 PM',
      'capacity': '65%',
      'queueWait': '25 mins',
      'intakeStatus': 'Open',
      'phone': '+91 97865 43210',
      'crops': 'Cotton, Maize, Sesame',
      'isDemonstration': false,
    },
    {
      'name': 'Dharapuram Agro Transport Hub',
      'category': 'transport',
      'district': 'Tiruppur',
      'state': 'Tamil Nadu',
      'address': 'Palladam Road, Dharapuram',
      'durationMins': 40,
      'latitude': 10.7325,
      'longitude': 77.5101,
      'operatingHours': '05:00 AM - 08:00 PM',
      'capacity': '55%',
      'queueWait': '15 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94422 91100',
      'crops': 'Grain transport & Rural logistics',
      'isDemonstration': false,
    },
    // ── SALEM DISTRICT ──────────────────────────────────────
    {
      'name': 'Salem Regulated Mandi Complex',
      'category': 'mandi',
      'district': 'Salem',
      'state': 'Tamil Nadu',
      'address': 'Attur Bypass Road, Salem',
      'durationMins': 55,
      'latitude': 11.6643,
      'longitude': 78.1460,
      'operatingHours': '07:00 AM - 06:30 PM',
      'capacity': '78%',
      'queueWait': '30 mins',
      'intakeStatus': 'Fast Track',
      'phone': '+91 98425 66789',
      'crops': 'Mango, Tapioca, Vegetables',
      'isDemonstration': false,
    },
    {
      'name': 'Mettur APMC Procurement Centre',
      'category': 'hub',
      'district': 'Salem',
      'state': 'Tamil Nadu',
      'address': 'Dam Road, Mettur, Salem',
      'durationMins': 70,
      'latitude': 11.7996,
      'longitude': 77.8000,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '68%',
      'queueWait': '20 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94423 55669',
      'crops': 'Paddy, Millets, Groundnut',
      'isDemonstration': false,
    },
    // ── NAMAKKAL DISTRICT ───────────────────────────────────
    {
      'name': 'Namakkal Poultry & Produce Hub',
      'category': 'hub',
      'district': 'Namakkal',
      'state': 'Tamil Nadu',
      'address': 'Erode Road, Namakkal',
      'durationMins': 50,
      'latitude': 11.2197,
      'longitude': 78.1678,
      'operatingHours': '06:00 AM - 07:00 PM',
      'capacity': '82%',
      'queueWait': '25 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94424 66771',
      'crops': 'Eggs, Tapioca, Maize, Onion',
      'isDemonstration': false,
    },
    {
      'name': 'Rasipuram Vegetable Mandi',
      'category': 'mandi',
      'district': 'Namakkal',
      'state': 'Tamil Nadu',
      'address': 'Salem Road, Rasipuram',
      'durationMins': 60,
      'latitude': 11.4650,
      'longitude': 78.1780,
      'operatingHours': '06:30 AM - 05:30 PM',
      'capacity': '60%',
      'queueWait': '20 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94425 77882',
      'crops': 'Sago, Vegetables, Chilli',
      'isDemonstration': false,
    },
    // ── KARUR DISTRICT ──────────────────────────────────────
    {
      'name': 'Karur APMC Regulated Market',
      'category': 'hub',
      'district': 'Karur',
      'state': 'Tamil Nadu',
      'address': 'Tiruchirappalli Road, Karur',
      'durationMins': 65,
      'latitude': 10.9601,
      'longitude': 78.0766,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '75%',
      'queueWait': '30 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94426 88993',
      'crops': 'Moringa, Banana, Groundnut',
      'isDemonstration': false,
    },
    {
      'name': 'Aravakurichi Drumstick Mandi',
      'category': 'mandi',
      'district': 'Karur',
      'state': 'Tamil Nadu',
      'address': 'NH 67, Aravakurichi, Karur',
      'durationMins': 75,
      'latitude': 10.8432,
      'longitude': 78.1200,
      'operatingHours': '06:00 AM - 05:00 PM',
      'capacity': '70%',
      'queueWait': '25 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94427 99104',
      'crops': 'Drumstick (Moringa), Gloriosa Superba',
      'isDemonstration': false,
    },
    // ── TIRUCHIRAPPALLI DISTRICT ────────────────────────────
    {
      'name': 'Tiruchirappalli Gandhi Market',
      'category': 'mandi',
      'district': 'Tiruchirappalli',
      'state': 'Tamil Nadu',
      'address': 'Thanjavur Road, Tiruchirappalli',
      'durationMins': 85,
      'latitude': 10.8158,
      'longitude': 78.6965,
      'operatingHours': '05:00 AM - 07:00 PM',
      'capacity': '88%',
      'queueWait': '35 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94433 11223',
      'crops': 'Banana, Onion, Tomato, Vegetables',
      'isDemonstration': false,
    },
    {
      'name': 'Musiri Banana Procurement Hub',
      'category': 'hub',
      'district': 'Tiruchirappalli',
      'state': 'Tamil Nadu',
      'address': 'Karur Road, Musiri',
      'durationMins': 95,
      'latitude': 10.9507,
      'longitude': 78.4464,
      'operatingHours': '06:00 AM - 06:00 PM',
      'capacity': '78%',
      'queueWait': '20 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94434 22115',
      'crops': 'Banana (Poovan, Rasthali, Nendran)',
      'isDemonstration': false,
    },
    {
      'name': 'Trichy Logistics & Cold Chain Depot',
      'category': 'transport',
      'district': 'Tiruchirappalli',
      'state': 'Tamil Nadu',
      'address': 'Madurai Road, Tiruchirappalli',
      'durationMins': 88,
      'latitude': 10.7905,
      'longitude': 78.7048,
      'operatingHours': '24/7 Operations',
      'capacity': '65%',
      'queueWait': '10 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94428 10011',
      'crops': 'Perishable export freight',
      'isDemonstration': false,
    },
    // ── THANJAVUR DISTRICT ──────────────────────────────────
    {
      'name': 'Thanjavur Delta Paddy Procurement Hub',
      'category': 'hub',
      'district': 'Thanjavur',
      'state': 'Tamil Nadu',
      'address': 'Medical College Road, Thanjavur',
      'durationMins': 120,
      'latitude': 10.7870,
      'longitude': 79.1378,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '75%',
      'queueWait': '20 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94434 22334',
      'crops': 'Paddy (Kuruvai / Samba), Pulses',
      'isDemonstration': false,
    },
    {
      'name': 'Kumbakonam Rice & Paddy Mandi',
      'category': 'mandi',
      'district': 'Thanjavur',
      'state': 'Tamil Nadu',
      'address': 'Poompuhar Road, Kumbakonam',
      'durationMins': 135,
      'latitude': 10.9617,
      'longitude': 79.3882,
      'operatingHours': '06:00 AM - 06:00 PM',
      'capacity': '82%',
      'queueWait': '30 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94435 33110',
      'crops': 'Paddy, Rice, Black Gram',
      'isDemonstration': false,
    },
    // ── MADURAI DISTRICT ────────────────────────────────────
    {
      'name': 'Madurai Mattuthavani Agro Market',
      'category': 'hub',
      'district': 'Madurai',
      'state': 'Tamil Nadu',
      'address': 'Melur Road, Mattuthavani, Madurai',
      'durationMins': 110,
      'latitude': 9.9400,
      'longitude': 78.1500,
      'operatingHours': '06:00 AM - 08:00 PM',
      'capacity': '92%',
      'queueWait': '45 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94438 99100',
      'crops': 'Jasmine Flower, Vegetables, Fruits',
      'isDemonstration': false,
    },
    {
      'name': 'Madurai Central Vegetable Mandi',
      'category': 'mandi',
      'district': 'Madurai',
      'state': 'Tamil Nadu',
      'address': 'Bose Nagar, Madurai',
      'durationMins': 115,
      'latitude': 9.9252,
      'longitude': 78.1198,
      'operatingHours': '04:00 AM - 06:00 PM',
      'capacity': '88%',
      'queueWait': '40 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94439 00221',
      'crops': 'Vegetables, Coriander, Greens',
      'isDemonstration': false,
    },
    {
      'name': 'Madurai Agro Logistics Terminal',
      'category': 'transport',
      'district': 'Madurai',
      'state': 'Tamil Nadu',
      'address': 'Bypass Road, Madurai',
      'durationMins': 118,
      'latitude': 9.9550,
      'longitude': 78.0900,
      'operatingHours': '24/7 Operations',
      'capacity': '78%',
      'queueWait': '15 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94429 11332',
      'crops': 'Southern Tamil Nadu inter-district transit',
      'isDemonstration': false,
    },
    // ── DINDIGUL DISTRICT ───────────────────────────────────
    {
      'name': 'Dindigul Vegetable & Logistics Terminal',
      'category': 'mandi',
      'district': 'Dindigul',
      'state': 'Tamil Nadu',
      'address': 'Batlagundu Road, Dindigul',
      'durationMins': 95,
      'latitude': 10.3673,
      'longitude': 77.9803,
      'operatingHours': '06:00 AM - 07:00 PM',
      'capacity': '80%',
      'queueWait': '30 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94437 55667',
      'crops': 'Shallots (Small Onion), Garlic, Tomato',
      'isDemonstration': false,
    },
    {
      'name': 'Palani APMC Regulated Yard',
      'category': 'hub',
      'district': 'Dindigul',
      'state': 'Tamil Nadu',
      'address': 'Coimbatore Road, Palani',
      'durationMins': 105,
      'latitude': 10.4480,
      'longitude': 77.5220,
      'operatingHours': '06:30 AM - 06:00 PM',
      'capacity': '65%',
      'queueWait': '20 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94420 66778',
      'crops': 'Maize, Groundnut, Cotton',
      'isDemonstration': false,
    },
    // ── OTHER MAJOR TN DISTRICTS ────────────────────────────
    {
      'name': 'Vellore Central Mandi Complex',
      'category': 'mandi',
      'district': 'Vellore',
      'state': 'Tamil Nadu',
      'address': 'Katpadi Main Road, Vellore',
      'durationMins': 210,
      'latitude': 12.9165,
      'longitude': 79.1325,
      'operatingHours': '06:30 AM - 06:00 PM',
      'capacity': '68%',
      'queueWait': '25 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94435 33445',
      'crops': 'Vegetables, Groundnut, Millets',
      'isDemonstration': false,
    },
    {
      'name': 'Koyambedu Wholesale Logistics Depot',
      'category': 'transport',
      'district': 'Chennai',
      'state': 'Tamil Nadu',
      'address': 'Koyambedu Market Complex, Chennai',
      'durationMins': 280,
      'latitude': 13.0694,
      'longitude': 80.1948,
      'operatingHours': '24/7 Operations',
      'capacity': '95%',
      'queueWait': '50 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 94440 99887',
      'crops': 'Wholesale perishable freight terminal',
      'isDemonstration': false,
    },
    {
      'name': 'Tirunelveli Commercial Agro Hub',
      'category': 'hub',
      'district': 'Tirunelveli',
      'state': 'Tamil Nadu',
      'address': 'Vannarpettai, Tirunelveli',
      'durationMins': 220,
      'latitude': 8.7139,
      'longitude': 77.7567,
      'operatingHours': '07:00 AM - 06:30 PM',
      'capacity': '72%',
      'queueWait': '20 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94436 44556',
      'crops': 'Paddy, Banana, Vegetables',
      'isDemonstration': false,
    },
    {
      'name': 'Cuddalore Coastal Produce Hub',
      'category': 'hub',
      'district': 'Cuddalore',
      'state': 'Tamil Nadu',
      'address': 'Parangipettai Road, Cuddalore',
      'durationMins': 240,
      'latitude': 11.7480,
      'longitude': 79.7680,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '70%',
      'queueWait': '25 mins',
      'intakeStatus': 'Open',
      'phone': '+91 94441 22334',
      'crops': 'Cashew, Jackfruit, Paddy',
      'isDemonstration': false,
    },
    {
      'name': 'Krishnagiri Mango Export Mandi',
      'category': 'mandi',
      'district': 'Krishnagiri',
      'state': 'Tamil Nadu',
      'address': 'Hosur Road, Krishnagiri',
      'durationMins': 175,
      'latitude': 12.5186,
      'longitude': 78.2137,
      'operatingHours': '05:00 AM - 05:00 PM',
      'capacity': '88%',
      'queueWait': '35 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 94442 33445',
      'crops': 'Mango, Tomato, Rose Flowers',
      'isDemonstration': false,
    },
    {
      'name': 'Nagapattinam Coastal Fisheries & Agro Hub',
      'category': 'hub',
      'district': 'Nagapattinam',
      'state': 'Tamil Nadu',
      'address': 'Beach Road, Nagapattinam',
      'durationMins': 265,
      'latitude': 10.7672,
      'longitude': 79.8449,
      'operatingHours': '04:00 AM - 07:00 PM',
      'capacity': '74%',
      'queueWait': '30 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 94443 44556',
      'crops': 'Paddy, Pulses, Coastal fisheries',
      'isDemonstration': false,
    },

    // ══════════════════════════════════════════════════════════════
    // ALL-INDIA REPRESENTATIVE AGRICULTURAL NETWORK
    // (Demonstration Hubs across major Indian Agricultural Corridors)
    // ══════════════════════════════════════════════════════════════
    {
      'name': 'Azadpur Mandi (Asia Largest)',
      'category': 'mandi',
      'district': 'North Delhi',
      'state': 'Delhi NCR',
      'address': 'GT Karnal Road, Azadpur, Delhi',
      'durationMins': 360,
      'latitude': 28.7164,
      'longitude': 77.1724,
      'operatingHours': '24/7 Operations',
      'capacity': '95%',
      'queueWait': '60 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 11 2769 1100',
      'crops': 'Apples, Onions, Potatoes, Tropical Fruits',
      'isDemonstration': true,
    },
    {
      'name': 'Vashi APMC Market Complex',
      'category': 'hub',
      'district': 'Navi Mumbai',
      'state': 'Maharashtra',
      'address': 'Sector 19, Vashi, Navi Mumbai',
      'durationMins': 340,
      'latitude': 19.0760,
      'longitude': 73.0033,
      'operatingHours': '06:00 AM - 08:00 PM',
      'capacity': '90%',
      'queueWait': '45 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 22 2788 4200',
      'crops': 'Grains, Spices, Onions, Potatoes',
      'isDemonstration': true,
    },
    {
      'name': 'Lasalgaon Onion APMC Mandi',
      'category': 'mandi',
      'district': 'Nashik',
      'state': 'Maharashtra',
      'address': 'Station Road, Lasalgaon, Nashik',
      'durationMins': 320,
      'latitude': 20.1444,
      'longitude': 74.2285,
      'operatingHours': '08:00 AM - 06:00 PM',
      'capacity': '85%',
      'queueWait': '35 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 2550 266201',
      'crops': 'Red Onion, Grapes, Pomegranate',
      'isDemonstration': true,
    },
    {
      'name': 'Khanna Grain Market (Asia Grain Capital)',
      'category': 'mandi',
      'district': 'Ludhiana',
      'state': 'Punjab',
      'address': 'GT Road, Khanna, Ludhiana',
      'durationMins': 400,
      'latitude': 30.7046,
      'longitude': 76.2163,
      'operatingHours': '07:00 AM - 07:00 PM',
      'capacity': '90%',
      'queueWait': '40 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 1628 226100',
      'crops': 'Wheat, Basmati Paddy, Maize',
      'isDemonstration': true,
    },
    {
      'name': 'Guntur Mirchi (Chilli) Yard',
      'category': 'mandi',
      'district': 'Guntur',
      'state': 'Andhra Pradesh',
      'address': 'Chilli Yard Road, Guntur',
      'durationMins': 280,
      'latitude': 16.3067,
      'longitude': 80.4365,
      'operatingHours': '06:00 AM - 06:00 PM',
      'capacity': '88%',
      'queueWait': '30 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 863 222 1890',
      'crops': 'Dry Red Chilli, Cotton, Tobacco',
      'isDemonstration': true,
    },
    {
      'name': 'Unjha Cumin & Spice Mandi',
      'category': 'mandi',
      'district': 'Mehsana',
      'state': 'Gujarat',
      'address': 'Station Road, Unjha, Mehsana',
      'durationMins': 350,
      'latitude': 23.8052,
      'longitude': 72.3923,
      'operatingHours': '08:00 AM - 06:00 PM',
      'capacity': '82%',
      'queueWait': '25 mins',
      'intakeStatus': 'Open',
      'phone': '+91 2767 252200',
      'crops': 'Cumin (Jeera), Fennel (Saunf), Mustard',
      'isDemonstration': true,
    },
    {
      'name': 'Yeshwanthpur APMC Logistics Hub',
      'category': 'hub',
      'district': 'Bengaluru Urban',
      'state': 'Karnataka',
      'address': 'Subedarchatram Road, Yeshwanthpur, Bengaluru',
      'durationMins': 180,
      'latitude': 13.0280,
      'longitude': 77.5408,
      'operatingHours': '05:00 AM - 08:00 PM',
      'capacity': '90%',
      'queueWait': '35 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 80 2337 1140',
      'crops': 'Vegetables, Pulses, Commercial Grains',
      'isDemonstration': true,
    },
    {
      'name': 'Indore Agricultural Complex & Mandi',
      'category': 'hub',
      'district': 'Indore',
      'state': 'Madhya Pradesh',
      'address': 'Chhawani, Indore',
      'durationMins': 310,
      'latitude': 22.7196,
      'longitude': 75.8577,
      'operatingHours': '07:00 AM - 06:30 PM',
      'capacity': '80%',
      'queueWait': '30 mins',
      'intakeStatus': 'Open',
      'phone': '+91 731 240 1800',
      'crops': 'Soybean, Wheat (Sharbati), Chickpeas',
      'isDemonstration': true,
    },
    {
      'name': 'Gulbarga Red Gram (Tur Dal) Mandi',
      'category': 'mandi',
      'district': 'Kalaburagi',
      'state': 'Karnataka',
      'address': 'Nehru Gunj, Kalaburagi',
      'durationMins': 260,
      'latitude': 17.3297,
      'longitude': 76.8343,
      'operatingHours': '07:00 AM - 06:00 PM',
      'capacity': '78%',
      'queueWait': '25 mins',
      'intakeStatus': 'Active Intake',
      'phone': '+91 8472 221050',
      'crops': 'Pigeon Pea (Tur Dal), Green Gram',
      'isDemonstration': true,
    },
    {
      'name': 'Bikaner Wool & Grain Mandi',
      'category': 'mandi',
      'district': 'Bikaner',
      'state': 'Rajasthan',
      'address': 'Nokha Road, Bikaner',
      'durationMins': 380,
      'latitude': 28.0229,
      'longitude': 73.3119,
      'operatingHours': '08:00 AM - 05:30 PM',
      'capacity': '72%',
      'queueWait': '20 mins',
      'intakeStatus': 'Open',
      'phone': '+91 151 220 3410',
      'crops': 'Mustard, Guar Gum, Moth Bean',
      'isDemonstration': true,
    },
    {
      'name': 'Nagpur Orange & Cotton Depot',
      'category': 'transport',
      'district': 'Nagpur',
      'state': 'Maharashtra',
      'address': 'Kalamna Market Yard, Nagpur',
      'durationMins': 300,
      'latitude': 21.1458,
      'longitude': 79.0882,
      'operatingHours': '24/7 Operations',
      'capacity': '85%',
      'queueWait': '15 mins',
      'intakeStatus': 'Open',
      'phone': '+91 712 268 2100',
      'crops': 'Nagpur Mandarin Oranges, Cotton Bales',
      'isDemonstration': true,
    },
    {
      'name': 'Kolkata Posta Wholesale & River Logistics Hub',
      'category': 'transport',
      'district': 'Kolkata',
      'state': 'West Bengal',
      'address': 'Posta Bazar, Strand Road, Kolkata',
      'durationMins': 420,
      'latitude': 22.5850,
      'longitude': 88.3560,
      'operatingHours': '24/7 Operations',
      'capacity': '90%',
      'queueWait': '30 mins',
      'intakeStatus': 'High Volume',
      'phone': '+91 33 2268 4500',
      'crops': 'Potatoes, Rice, Mustard Oil, Jute',
      'isDemonstration': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    if (widget.initialHubName != null) {
      final idx = _allHubs.indexWhere((h) =>
          (h['name'] as String).toLowerCase().contains(widget.initialHubName!.toLowerCase()));
      if (idx != -1) _selectedHubIndex = idx;
    }

    // Attempt to silently check if location is already granted on screen open
    _checkInitialLocation();
  }

  Future<void> _checkInitialLocation() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      final LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        final pos = await Geolocator.getLastKnownPosition();
        if (pos != null && mounted) {
          setState(() {
            _userPosition = pos;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredHubs {
    return _allHubs.where((hub) {
      // Category filter
      if (_selectedCategory == MapCategory.hubs && hub['category'] != 'hub') return false;
      if (_selectedCategory == MapCategory.mandis && hub['category'] != 'mandi') return false;
      if (_selectedCategory == MapCategory.transport && hub['category'] != 'transport') return false;

      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final name = (hub['name'] as String).toLowerCase();
        final district = (hub['district'] as String).toLowerCase();
        final state = (hub['state'] as String).toLowerCase();
        final address = (hub['address'] as String).toLowerCase();
        final crops = (hub['crops'] as String? ?? '').toLowerCase();
        return name.contains(q) || district.contains(q) || state.contains(q) || address.contains(q) || crops.contains(q);
      }
      return true;
    }).toList();
  }

  /// Calculates real distance in km from real user GPS coordinates. Returns null if unavailable.
  double? _getDistanceKm(Map<String, dynamic> hub) {
    if (_userPosition == null) return null;
    return DevicePermissionService.calculateDistanceKm(
      userLat: _userPosition!.latitude,
      userLon: _userPosition!.longitude,
      targetLat: hub['latitude'] as double,
      targetLon: hub['longitude'] as double,
    );
  }

  /// Formatted real distance string (e.g. "4.2 km away") or "Location unavailable"
  String _getDistanceString(Map<String, dynamic> hub) {
    final d = _getDistanceKm(hub);
    return DevicePermissionService.formatDistance(d);
  }

  /// Floating button action: Zoom In
  void _zoomIn() {
    try {
      final currentZoom = _mapController.camera.zoom;
      _mapController.move(_mapController.camera.center, currentZoom + 1.0);
    } catch (_) {}
  }

  /// Floating button action: Zoom Out
  void _zoomOut() {
    try {
      final currentZoom = _mapController.camera.zoom;
      _mapController.move(_mapController.camera.center, currentZoom - 1.0);
    } catch (_) {}
  }

  /// Floating button action: Reset to India View
  void _resetToIndiaView() {
    try {
      _mapController.move(_indiaCenter, _indiaZoom);
    } catch (_) {}
  }

  /// Floating button action: My Location (Requests real GPS & Centers Map)
  Future<void> _locateUser() async {
    setState(() => _isLocating = true);
    final pos = await DevicePermissionService.getCurrentPosition(context);
    if (!mounted) return;
    setState(() => _isLocating = false);

    if (pos != null) {
      setState(() {
        _userPosition = pos;
      });

      try {
        _mapController.move(LatLng(pos.latitude, pos.longitude), 12.0);
      } catch (_) {}

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Centered on My Location: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber.replaceAll(' ', ''),
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (_) {}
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

    final displayedList = _filteredHubs;
    final selectedHub = (_selectedHubIndex < _allHubs.length)
        ? _allHubs[_selectedHubIndex]
        : _allHubs[0];

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // 1. TOP HEADER & VIEW TOGGLE (Map vs List)
            // ====================================================
            Farm2HomeHeader(
              title: state.isTamil ? 'இந்திய & தமிழ்நாடு வேளாண் வரைபடம்' : 'All-India & Tamil Nadu Agri Map',
              subtitle: 'APMC Hubs, Mandis & Rural Transport Corridors',
              onBack: () => Navigator.of(context).maybePop(),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCardSurface : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _isListView = false),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: !_isListView ? const Color(0xFF1B4D2E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Map',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: !_isListView ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF1B4D2E)),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _isListView = true),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isListView ? const Color(0xFF1B4D2E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'List',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _isListView ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF1B4D2E)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ====================================================
            // 2. SEARCH BAR (Districts, Hubs, States, Mandis)
            // ====================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border, width: 0.8),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: state.isTamil
                        ? 'மண்டிகள், மாவட்டங்கள் & மையங்களைத் தேடுங்கள்...'
                        : 'Search Mandis, Hubs, Districts across India...',
                    hintStyle: TextStyle(fontSize: 12, color: textMuted),
                    prefixIcon: Icon(Icons.search, size: 20, color: primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            // ====================================================
            // 3. CATEGORY FILTER CHIPS
            // ====================================================
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip(MapCategory.all, state.isTamil ? 'அனைத்தும்' : 'All', Icons.grid_view_rounded, primary, isDark),
                  const SizedBox(width: 8),
                  _buildFilterChip(MapCategory.hubs, state.isTamil ? '🟢 கொள்முதல் மையங்கள்' : '🟢 Hubs', Icons.hub_outlined, const Color(0xFF2E7D32), isDark),
                  const SizedBox(width: 8),
                  _buildFilterChip(MapCategory.mandis, state.isTamil ? '🟠 மண்டிகள்' : '🟠 Mandis', Icons.storefront_outlined, const Color(0xFFF57C00), isDark),
                  const SizedBox(width: 8),
                  _buildFilterChip(MapCategory.transport, state.isTamil ? '🔵 போக்குவரத்து' : '🔵 Transport', Icons.local_shipping_outlined, const Color(0xFF1976D2), isDark),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // ====================================================
            // 4. MAIN VIEWPORT (INTERACTIVE INDIA MAP vs LIST VIEW)
            // ====================================================
            Expanded(
              child: _isListView
                  ? _buildListView(context, state, displayedList, isDark, primary, primaryBtnBg, cardBg, textPrimary, textMuted, border)
                  : _buildMapView(context, state, selectedHub, displayedList, isDark, primary, primaryBtnBg, cardBg, textPrimary, textMuted, border),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(MapCategory cat, String label, IconData icon, Color activeColor, bool isDark) {
    final isSelected = _selectedCategory == cat;
    return InkWell(
      onTap: () => setState(() => _selectedCategory = cat),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : (isDark ? AppTheme.darkCardSurface : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : (isDark ? AppTheme.darkBorder : const Color(0xFFE0E0E0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // MAP VIEW: Genuine Interactive OpenStreetMap with Pins
  // ────────────────────────────────────────────────────────────
  Widget _buildMapView(
    BuildContext context,
    FarmFlowState state,
    Map<String, dynamic> selectedHub,
    List<Map<String, dynamic>> hubs,
    bool isDark,
    Color primary,
    Color primaryBtnBg,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    return Column(
      children: [
        // Interactive Map Viewport
        Expanded(
          flex: 5,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F1A12) : const Color(0xFFE5EEE6),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border, width: 0.8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Fallback geometric background grid to guarantee map is NEVER blank
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _AgriGridBackgroundPainter(isDark: isDark),
                    ),
                  ),

                  // Real Interactive FlutterMap with OpenStreetMap tiles
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _indiaCenter,
                      initialZoom: _indiaZoom,
                      minZoom: 3.5,
                      maxZoom: 18.0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.farmflow',
                      ),

                      MarkerLayer(
                        markers: [
                          // 1. Real User GPS Location Marker (if permission granted & location obtained)
                          if (_userPosition != null)
                            Marker(
                              point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
                              width: 80,
                              height: 60,
                              child: _buildUserLocationMarker(state.isTamil),
                            ),

                          // 2. Agricultural Network Markers (Hubs, Mandis, Transport)
                          for (int i = 0; i < hubs.length; i++) ...[
                            Marker(
                              point: LatLng(hubs[i]['latitude'] as double, hubs[i]['longitude'] as double),
                              width: hubs[i]['name'] == selectedHub['name'] ? 84 : 68,
                              height: hubs[i]['name'] == selectedHub['name'] ? 58 : 46,
                              child: GestureDetector(
                                onTap: () {
                                  final realIdx = _allHubs.indexWhere((h) => h['name'] == hubs[i]['name']);
                                  if (realIdx != -1) {
                                    setState(() => _selectedHubIndex = realIdx);
                                  }
                                  try {
                                    _mapController.move(
                                      LatLng(hubs[i]['latitude'] as double, hubs[i]['longitude'] as double),
                                      _mapController.camera.zoom < 10.0 ? 10.0 : _mapController.camera.zoom,
                                    );
                                  } catch (_) {}
                                },
                                child: _buildMarkerItem(hubs[i], hubs[i]['name'] == selectedHub['name']),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),

                  // Compass Indicator (North Needle)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2820) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: border),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('N', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.red)),
                          Icon(Icons.navigation, size: 14, color: Colors.red),
                        ],
                      ),
                    ),
                  ),

                  // Floating Map Controls: Zoom In (+), Zoom Out (-), Reset to India View, My Location
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Column(
                      children: [
                        _buildFloatingMapBtn(Icons.add, 'Zoom In', _zoomIn, isDark, border),
                        const SizedBox(height: 6),
                        _buildFloatingMapBtn(Icons.remove, 'Zoom Out', _zoomOut, isDark, border),
                        const SizedBox(height: 6),
                        _buildFloatingMapBtn(Icons.public, 'India View', _resetToIndiaView, isDark, border),
                        const SizedBox(height: 6),
                        _buildFloatingMapBtn(
                          _isLocating ? Icons.hourglass_top : Icons.my_location,
                          'My Location',
                          _locateUser,
                          isDark,
                          border,
                          iconColor: _userPosition != null ? const Color(0xFF1B4D2E) : null,
                        ),
                      ],
                    ),
                  ),

                  // Location Status & Scale Badge
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.black87 : Colors.white).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _userPosition != null ? Icons.gps_fixed : Icons.gps_not_fixed,
                            size: 11,
                            color: _userPosition != null ? const Color(0xFF2E7D32) : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _userPosition != null
                                ? 'GPS: ${_userPosition!.latitude.toStringAsFixed(2)}, ${_userPosition!.longitude.toStringAsFixed(2)}'
                                : 'Tap My Location for GPS',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: _userPosition != null ? const Color(0xFF2E7D32) : textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Selected Hub Bottom Details Card
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border, width: 0.8),
                boxShadow: isDark
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Category badge + Intake status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(selectedHub['category'] as String).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getCategoryIcon(selectedHub['category'] as String),
                          color: _getCategoryColor(selectedHub['category'] as String),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedHub['name'] as String,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${selectedHub['district']}, ${selectedHub['state']}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (selectedHub['crops'] != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Crops: ${selectedHub['crops']}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D32)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              selectedHub['intakeStatus'] as String,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                          if (selectedHub['isDemonstration'] == true) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Demonstration',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 18),

                  // Real Distance & Metrics
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetricItem(
                        state.isTamil ? 'தொலைவு' : 'Distance',
                        _getDistanceString(selectedHub),
                        textPrimary,
                        textMuted,
                      ),
                      Container(width: 1, height: 26, color: border),
                      _buildMetricItem(
                        state.isTamil ? 'நேரம்' : 'Duration',
                        '${selectedHub['durationMins']} mins',
                        textPrimary,
                        textMuted,
                      ),
                      Container(width: 1, height: 26, color: border),
                      _buildMetricItem(
                        state.isTamil ? 'காத்திருப்பு' : 'Queue Wait',
                        selectedHub['queueWait'] as String,
                        textPrimary,
                        textMuted,
                      ),
                      Container(width: 1, height: 26, color: border),
                      _buildMetricItem(
                        state.isTamil ? 'கொள்ளளவு' : 'Capacity',
                        selectedHub['capacity'] as String,
                        textPrimary,
                        textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Actions: Call / Navigate / Details / Book Slot
                  Row(
                    children: [
                      // Call button
                      IconButton.outlined(
                        onPressed: () => _makePhoneCall(selectedHub['phone'] as String),
                        icon: const Icon(Icons.call, size: 18),
                        style: IconButton.styleFrom(
                          foregroundColor: const Color(0xFF2E7D32),
                          side: const BorderSide(color: Color(0xFF2E7D32)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        tooltip: 'Call Officer',
                      ),
                      const SizedBox(width: 6),

                      // Real Navigation action
                      IconButton.filled(
                        onPressed: () {
                          final lat = selectedHub['latitude'] as double;
                          final lon = selectedHub['longitude'] as double;
                          final name = selectedHub['name'] as String;
                          DevicePermissionService.openMapsNavigation(lat, lon, name);
                        },
                        icon: const Icon(Icons.navigation_outlined, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF1B4D2E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        tooltip: 'Navigate',
                      ),
                      const SizedBox(width: 8),

                      // Details button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProcurementCentreDetailsScreen(
                                  centreData: selectedHub,
                                  registration: widget.registration,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            side: BorderSide(color: primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(
                            state.isTamil ? 'விவரங்கள்' : 'Details',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Book Slot button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final reg = widget.registration ??
                                ProduceRegistration(
                                  farmerName: state.currentUser.name,
                                  crop: 'Tomato',
                                  quantityKg: 500.0,
                                  location: selectedHub['district'] as String? ?? state.selectedDistrict,
                                );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SlotBookingScreen(
                                  registration: reg,
                                  centreName: selectedHub['name'] as String,
                                  centreAddress: selectedHub['address'] as String,
                                  predictedPricePerKg: 28.0,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBtnBg,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.calendar_today, size: 14),
                          label: Text(
                            state.isTamil ? 'முன்பதிவு' : 'Book Slot',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // LIST VIEW: Browse all hubs as cards with real distances
  // ────────────────────────────────────────────────────────────
  Widget _buildListView(
    BuildContext context,
    FarmFlowState state,
    List<Map<String, dynamic>> hubs,
    bool isDark,
    Color primary,
    Color primaryBtnBg,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    if (hubs.isEmpty) {
      return Center(
        child: Text(
          state.isTamil ? 'மையங்கள் எதுவும் காணப்படவில்லை' : 'No centers found matching search',
          style: TextStyle(color: textMuted, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: hubs.length,
      itemBuilder: (ctx, idx) {
        final hub = hubs[idx];
        final catColor = _getCategoryColor(hub['category'] as String);
        final distanceStr = _getDistanceString(hub);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_getCategoryIcon(hub['category'] as String), color: catColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hub['name'] as String,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        Text(
                          '${hub['district']}, ${hub['state']} • $distanceStr',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          hub['intakeStatus'] as String,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ),
                      if (hub['isDemonstration'] == true) ...[
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Demo Hub', style: TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Wait: ${hub['queueWait']} • Cap: ${hub['capacity']}', style: TextStyle(fontSize: 11, color: textMuted)),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          final lat = hub['latitude'] as double;
                          final lon = hub['longitude'] as double;
                          final name = hub['name'] as String;
                          DevicePermissionService.openMapsNavigation(lat, lon, name);
                        },
                        icon: const Icon(Icons.navigation_outlined, size: 18, color: Color(0xFF1B4D2E)),
                        tooltip: 'Navigate',
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final reg = widget.registration ??
                              ProduceRegistration(
                                farmerName: state.currentUser.name,
                                crop: 'Tomato',
                                quantityKg: 500.0,
                                location: hub['district'] as String? ?? state.selectedDistrict,
                              );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SlotBookingScreen(
                                registration: reg,
                                centreName: hub['name'] as String,
                                centreAddress: hub['address'] as String,
                                predictedPricePerKg: 28.0,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBtnBg,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          state.isTamil ? 'முன்பதிவு' : 'Book Slot',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────
  // MARKER WIDGETS
  // ────────────────────────────────────────────────────────────
  Widget _buildUserLocationMarker(bool isTamil) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF1B4D2E),
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.my_location, size: 8, color: Colors.white),
              const SizedBox(width: 3),
              Text(
                isTamil ? 'உங்கள் அமைவிடம்' : 'My Location',
                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const Icon(Icons.location_pin, color: Color(0xFF2E7D32), size: 28),
      ],
    );
  }

  Widget _buildMarkerItem(Map<String, dynamic> hub, bool isSelected) {
    final catColor = _getCategoryColor(hub['category'] as String);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected ? catColor : Colors.black87,
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Text(
            hub['district'] as String,
            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Icon(
          Icons.location_on,
          color: isSelected ? Colors.red : catColor,
          size: isSelected ? 30 : 22,
        ),
      ],
    );
  }

  Widget _buildFloatingMapBtn(
    IconData icon,
    String tooltip,
    VoidCallback onTap,
    bool isDark,
    Color border, {
    Color? iconColor,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2820) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: border),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: IconButton(
        icon: Icon(icon, size: 17, color: iconColor),
        tooltip: tooltip,
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color textPrimary, Color textMuted) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: textMuted)),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'hub':
        return const Color(0xFF2E7D32); // Green
      case 'mandi':
        return const Color(0xFFF57C00); // Orange
      case 'transport':
        return const Color(0xFF1976D2); // Blue
      default:
        return const Color(0xFF2E7D32);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'hub':
        return Icons.hub_outlined;
      case 'mandi':
        return Icons.storefront_outlined;
      case 'transport':
        return Icons.local_shipping_outlined;
      default:
        return Icons.location_on;
    }
  }
}

// ────────────────────────────────────────────────────────────
// BACKGROUND AGRICULTURAL GRID PAINTER
// Fallback so the map viewport is NEVER blank under any conditions
// ────────────────────────────────────────────────────────────
class _AgriGridBackgroundPainter extends CustomPainter {
  final bool isDark;
  _AgriGridBackgroundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.05))
      ..strokeWidth = 1.0;

    for (double x = 0; x < w; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y < h; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
