enum UserRole {
  farmer,
  hubManager,
}

class UserProfile {
  final String id;
  final String name;
  final String nameTa;
  final String phone;
  final String location;
  final String locationTa;
  final UserRole role;
  final String centreOrVillage;
  final bool isVerified;
  final String? username;
  final String? aadhaarLast4; // Only store last 4 digits — never full Aadhaar
  final String farmSize;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final String soilType;
  final String irrigationType;
  final List<String> mainCrops;
  final String district;
  final String village;
  final String? photoPath;
  final String? profileImageUrl;

  const UserProfile({
    required this.id,
    required this.name,
    required this.nameTa,
    required this.phone,
    required this.location,
    required this.locationTa,
    required this.role,
    required this.centreOrVillage,
    this.isVerified = true,
    this.username,
    this.aadhaarLast4,
    this.farmSize = '4.5 Acres',
    this.experienceYears = 14,
    this.rating = 4.9,
    this.reviewCount = 128,
    this.soilType = 'Fertile Red Loam & Black Soil',
    this.irrigationType = 'Drip Irrigation • Bhavani Canal & Borewell',
    this.mainCrops = const ['Tomato', 'Chilli', 'Coconut'],
    this.district = 'Erode',
    this.village = 'Perundurai Farm Cluster',
    this.photoPath,
    this.profileImageUrl,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? nameTa,
    String? phone,
    String? location,
    String? locationTa,
    UserRole? role,
    String? centreOrVillage,
    bool? isVerified,
    String? username,
    String? aadhaarLast4,
    String? farmSize,
    int? experienceYears,
    double? rating,
    int? reviewCount,
    String? soilType,
    String? irrigationType,
    List<String>? mainCrops,
    String? district,
    String? village,
    String? photoPath,
    String? profileImageUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      nameTa: nameTa ?? this.nameTa,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      locationTa: locationTa ?? this.locationTa,
      role: role ?? this.role,
      centreOrVillage: centreOrVillage ?? this.centreOrVillage,
      isVerified: isVerified ?? this.isVerified,
      username: username ?? this.username,
      aadhaarLast4: aadhaarLast4 ?? this.aadhaarLast4,
      farmSize: farmSize ?? this.farmSize,
      experienceYears: experienceYears ?? this.experienceYears,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      soilType: soilType ?? this.soilType,
      irrigationType: irrigationType ?? this.irrigationType,
      mainCrops: mainCrops ?? this.mainCrops,
      district: district ?? this.district,
      village: village ?? this.village,
      photoPath: photoPath ?? this.photoPath,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameTa': nameTa,
      'phone': phone,
      'location': location,
      'locationTa': locationTa,
      'role': role == UserRole.farmer ? 'farmer' : 'hubManager',
      'centreOrVillage': centreOrVillage,
      'isVerified': isVerified,
      'username': username,
      'aadhaarLast4': aadhaarLast4,
      'farmSize': farmSize,
      'experienceYears': experienceYears,
      'rating': rating,
      'reviewCount': reviewCount,
      'soilType': soilType,
      'irrigationType': irrigationType,
      'mainCrops': mainCrops,
      'district': district,
      'village': village,
      'photoPath': photoPath,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? 'FARMER-MRG-001',
      name: json['name'] as String? ?? 'Murugan Velu',
      nameTa: json['nameTa'] as String? ?? 'முருகன் வேலு',
      phone: json['phone'] as String? ?? '+91 94432 78102',
      location: json['location'] as String? ?? 'Erode, Tamil Nadu',
      locationTa: json['locationTa'] as String? ?? 'ஈரோடு, தமிழ்நாடு',
      role: json['role'] == 'hubManager' ? UserRole.hubManager : UserRole.farmer,
      centreOrVillage: json['centreOrVillage'] as String? ?? 'Perundurai Farm Cluster',
      isVerified: json['isVerified'] as bool? ?? true,
      username: json['username'] as String?,
      aadhaarLast4: json['aadhaarLast4'] as String?,
      farmSize: json['farmSize'] as String? ?? '4.5 Acres',
      experienceYears: json['experienceYears'] as int? ?? 14,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: json['reviewCount'] as int? ?? 128,
      soilType: json['soilType'] as String? ?? 'Fertile Red Loam & Black Soil',
      irrigationType: json['irrigationType'] as String? ?? 'Drip Irrigation • Bhavani Canal & Borewell',
      mainCrops: (json['mainCrops'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          const ['Tomato', 'Chilli', 'Coconut'],
      district: json['district'] as String? ?? 'Erode',
      village: json['village'] as String? ?? 'Perundurai Farm Cluster',
      photoPath: json['photoPath'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  static const UserProfile defaultFarmer = UserProfile(
    id: 'FARMER-MRG-001',
    name: 'Murugan Velu',
    nameTa: 'முருகன் வேலு',
    phone: '+91 94432 78102',
    location: 'Erode, Tamil Nadu',
    locationTa: 'ஈரோடு, தமிழ்நாடு',
    role: UserRole.farmer,
    centreOrVillage: 'Perundurai Farm Cluster',
    isVerified: true,
    username: 'murugan.velu',
    aadhaarLast4: '7892',
    farmSize: '4.5 Acres',
    experienceYears: 14,
    rating: 4.9,
    reviewCount: 128,
    soilType: 'Fertile Red Loam & Black Soil',
    irrigationType: 'Drip Irrigation • Bhavani Canal & Borewell',
    mainCrops: ['Tomato', 'Chilli', 'Coconut'],
    district: 'Erode',
    village: 'Perundurai Farm Cluster',
  );

  static const UserProfile defaultHubManager = UserProfile(
    id: 'HUB-OFFICER-01',
    name: 'Senthil Kumaran (Procurement Officer)',
    nameTa: 'செந்தில் குமரன் (கொள்முதல் அலுவலர்)',
    phone: '+91 94432 01824',
    location: 'Erode Regulated Hub Complex',
    locationTa: 'ஈரோடு ஒழுங்குமுறை விற்பனைக் கூடம்',
    role: UserRole.hubManager,
    centreOrVillage: 'Erode Hub Centre 1',
    isVerified: true,
    username: 'senthil.hub',
    district: 'Erode',
    village: 'Perundurai Road',
  );
}
