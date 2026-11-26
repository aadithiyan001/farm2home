// ============================================================
// TAMIL NADU DISTRICTS — Centralized 38 Districts Repository
// Covers all 38 administrative districts with English & Tamil names.
// Strict Tamil Nadu focus — no other Indian states.
// ============================================================

class TamilNaduDistrict {
  final String id;
  final String nameEn;
  final String nameTa;
  final String zone; // North, South, Central, West

  const TamilNaduDistrict({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.zone,
  });
}

class TamilNaduDistricts {
  TamilNaduDistricts._();

  static const List<TamilNaduDistrict> all = [
    TamilNaduDistrict(id: 'ariyalur', nameEn: 'Ariyalur', nameTa: 'அரியலூர்', zone: 'Central'),
    TamilNaduDistrict(id: 'chengalpattu', nameEn: 'Chengalpattu', nameTa: 'செங்கல்பட்டு', zone: 'North'),
    TamilNaduDistrict(id: 'chennai', nameEn: 'Chennai', nameTa: 'சென்னை', zone: 'North'),
    TamilNaduDistrict(id: 'coimbatore', nameEn: 'Coimbatore', nameTa: 'கோயம்புத்தூர்', zone: 'West'),
    TamilNaduDistrict(id: 'cuddalore', nameEn: 'Cuddalore', nameTa: 'கடலூர்', zone: 'North'),
    TamilNaduDistrict(id: 'dharmapuri', nameEn: 'Dharmapuri', nameTa: 'தருமபுரி', zone: 'West'),
    TamilNaduDistrict(id: 'dindigul', nameEn: 'Dindigul', nameTa: 'திண்டுக்கல்', zone: 'South'),
    TamilNaduDistrict(id: 'erode', nameEn: 'Erode', nameTa: 'ஈரோடு', zone: 'West'),
    TamilNaduDistrict(id: 'kallakurichi', nameEn: 'Kallakurichi', nameTa: 'கள்ளக்குறிச்சி', zone: 'North'),
    TamilNaduDistrict(id: 'kancheepuram', nameEn: 'Kancheepuram', nameTa: 'காஞ்சிபுரம்', zone: 'North'),
    TamilNaduDistrict(id: 'kanniyakumari', nameEn: 'Kanniyakumari', nameTa: 'கன்னியாகுமரி', zone: 'South'),
    TamilNaduDistrict(id: 'karur', nameEn: 'Karur', nameTa: 'கரூர்', zone: 'Central'),
    TamilNaduDistrict(id: 'krishnagiri', nameEn: 'Krishnagiri', nameTa: 'கிருஷ்ணகிரி', zone: 'West'),
    TamilNaduDistrict(id: 'madurai', nameEn: 'Madurai', nameTa: 'மதுரை', zone: 'South'),
    TamilNaduDistrict(id: 'mayiladuthurai', nameEn: 'Mayiladuthurai', nameTa: 'மயிலாடுதுறை', zone: 'Central'),
    TamilNaduDistrict(id: 'nagapattinam', nameEn: 'Nagapattinam', nameTa: 'நாகப்பட்டினம்', zone: 'Central'),
    TamilNaduDistrict(id: 'namakkal', nameEn: 'Namakkal', nameTa: 'நாமக்கல்', zone: 'West'),
    TamilNaduDistrict(id: 'nilgiris', nameEn: 'Nilgiris', nameTa: 'நீலகிரி', zone: 'West'),
    TamilNaduDistrict(id: 'perambalur', nameEn: 'Perambalur', nameTa: 'பெரம்பலூர்', zone: 'Central'),
    TamilNaduDistrict(id: 'pudukkottai', nameEn: 'Pudukkottai', nameTa: 'புதுக்கோட்டை', zone: 'Central'),
    TamilNaduDistrict(id: 'ramanathapuram', nameEn: 'Ramanathapuram', nameTa: 'இராமநாதபுரம்', zone: 'South'),
    TamilNaduDistrict(id: 'ranipet', nameEn: 'Ranipet', nameTa: 'ராணிப்பேட்டை', zone: 'North'),
    TamilNaduDistrict(id: 'salem', nameEn: 'Salem', nameTa: 'சேலம்', zone: 'West'),
    TamilNaduDistrict(id: 'sivaganga', nameEn: 'Sivaganga', nameTa: 'சிவகங்கை', zone: 'South'),
    TamilNaduDistrict(id: 'tenkasi', nameEn: 'Tenkasi', nameTa: 'தென்காசி', zone: 'South'),
    TamilNaduDistrict(id: 'thanjavur', nameEn: 'Thanjavur', nameTa: 'தஞ்சாவூர்', zone: 'Central'),
    TamilNaduDistrict(id: 'theni', nameEn: 'Theni', nameTa: 'தேனி', zone: 'South'),
    TamilNaduDistrict(id: 'thoothukudi', nameEn: 'Thoothukudi', nameTa: 'தூத்துக்குடி', zone: 'South'),
    TamilNaduDistrict(id: 'tiruchirappalli', nameEn: 'Tiruchirappalli', nameTa: 'திருச்சிராப்பள்ளி', zone: 'Central'),
    TamilNaduDistrict(id: 'tirunelveli', nameEn: 'Tirunelveli', nameTa: 'திருநெல்வேலி', zone: 'South'),
    TamilNaduDistrict(id: 'tirupathur', nameEn: 'Tirupathur', nameTa: 'திருப்பத்தூர்', zone: 'North'),
    TamilNaduDistrict(id: 'tiruppur', nameEn: 'Tiruppur', nameTa: 'திருப்பூர்', zone: 'West'),
    TamilNaduDistrict(id: 'tiruvallur', nameEn: 'Tiruvallur', nameTa: 'திருவள்ளூர்', zone: 'North'),
    TamilNaduDistrict(id: 'tiruvannamalai', nameEn: 'Tiruvannamalai', nameTa: 'திருவண்ணாமலை', zone: 'North'),
    TamilNaduDistrict(id: 'tiruvarur', nameEn: 'Tiruvarur', nameTa: 'திருவாரூர்', zone: 'Central'),
    TamilNaduDistrict(id: 'vellore', nameEn: 'Vellore', nameTa: 'வேலூர்', zone: 'North'),
    TamilNaduDistrict(id: 'viluppuram', nameEn: 'Viluppuram', nameTa: 'விழுப்புரம்', zone: 'North'),
    TamilNaduDistrict(id: 'virudhunagar', nameEn: 'Virudhunagar', nameTa: 'விருதுநகர்', zone: 'South'),
  ];

  static List<String> get districtNamesEn =>
      all.map((d) => d.nameEn).toList();

  static List<String> get districtNamesTa =>
      all.map((d) => d.nameTa).toList();

  static String getName(String englishName, {bool isTamil = false}) {
    final match = all.firstWhere(
      (d) => d.nameEn.toLowerCase() == englishName.toLowerCase(),
      orElse: () => TamilNaduDistrict(id: englishName.toLowerCase(), nameEn: englishName, nameTa: englishName, zone: 'Central'),
    );
    return isTamil ? match.nameTa : match.nameEn;
  }

  static bool isValidDistrict(String name) {
    return all.any((d) =>
        d.nameEn.toLowerCase() == name.toLowerCase() ||
        d.nameTa == name);
  }
}
