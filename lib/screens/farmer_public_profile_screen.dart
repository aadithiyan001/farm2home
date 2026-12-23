import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/real_crop_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';
import 'crop_details_screen.dart';

class FarmerPublicProfileScreen extends StatelessWidget {
  final String? farmerName;
  final String? district;
  final String? primaryCrop;
  final String? contactPhone;

  const FarmerPublicProfileScreen({
    super.key,
    this.farmerName,
    this.district,
    this.primaryCrop,
    this.contactPhone,
  });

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

    final resolvedFarmerName = (farmerName != null && farmerName!.isNotEmpty)
        ? farmerName!
        : (state.isTamil ? state.currentUser.nameTa : state.currentUser.name);
    final resolvedDistrict = (district != null && district!.isNotEmpty)
        ? district!
        : (state.currentUser.location.isNotEmpty ? state.currentUser.location : state.selectedDistrict);
    final resolvedCrop = (primaryCrop != null && primaryCrop!.isNotEmpty)
        ? primaryCrop!
        : 'Tomato';

    // Structured reference farm information
    final listedCrops = [
      RealCropRepository.getCropEntry(resolvedCrop),
      RealCropRepository.getCropEntry('onion'),
      RealCropRepository.getCropEntry('chilli'),
    ];

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'விவசாயி சுயவிவரம்' : 'Farmer Profile',
            subtitle: '$resolvedDistrict Mandi Network',
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // Profile Header Card with Real Photograph
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 0.8),
                    boxShadow: isDark
                        ? null
                        : const [
                            BoxShadow(
                              color: Color(0x0A1B4D2E),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(44),
                            child: Image.asset(
                              RealCropRepository.farmerProfilePath,
                              width: 88,
                              height: 88,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => CircleAvatar(
                                radius: 44,
                                backgroundColor: primary.withAlpha(30),
                                child: Icon(Icons.person, color: primary, size: 40),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.verified, size: 20, color: primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        resolvedFarmerName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on, size: 14, color: primary),
                          const SizedBox(width: 4),
                          Text(
                            '$resolvedDistrict, Tamil Nadu',
                            style: TextStyle(fontSize: 13, color: textMuted),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Verified Farmer',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Stats Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn('4.5 Acres', state.isTamil ? 'நிலப்பரப்பு' : 'Farm Size', textPrimary, textMuted),
                          Container(width: 1, height: 32, color: border),
                          _buildStatColumn('4.9 ★', state.isTamil ? 'மதிப்பீடு (128)' : 'Rating (128)', textPrimary, textMuted),
                          Container(width: 1, height: 32, color: border),
                          _buildStatColumn('14 Yrs', state.isTamil ? 'அனுபவம்' : 'Experience', textPrimary, textMuted),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Farm Details & Certifications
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
                        state.isTamil ? 'பண்ணை விவரங்கள்' : 'Farm & Cultivation Information',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.eco, 'Soil Type', 'Fertile Red Loam & Black Soil', textPrimary, textMuted),
                      Divider(height: 16, color: border),
                      _buildInfoRow(Icons.water_drop, 'Irrigation', 'Drip Irrigation • Bhavani Canal & Borewell', textPrimary, textMuted),
                      Divider(height: 16, color: border),
                      _buildInfoRow(Icons.verified_outlined, 'Mandate', '100% Residue-Safe • DBT Verified', textPrimary, textMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Crops Currently Listed (with Real Photography)
                Text(
                  state.isTamil ? 'தற்போது பட்டியலிடப்பட்ட பயிர்கள்' : 'Crops Currently Listed for Sale',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                ),
                const SizedBox(height: 10),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listedCrops.length,
                  itemBuilder: (context, idx) {
                    final crop = listedCrops[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: border, width: 0.8),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CropDetailsScreen(
                                cropName: crop.cropName,
                                customPrice: crop.defaultPrice,
                                availableQuantity: crop.defaultAvailableQuantity,
                                district: resolvedDistrict,
                                farmerName: resolvedFarmerName,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              CropImageWidget(
                                cropName: crop.cropName,
                                size: 56,
                                borderRadius: 12,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.isTamil ? crop.localName : crop.cropName,
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${crop.defaultAvailableQuantity.toStringAsFixed(0)} kg available • Fresh Lot',
                                      style: TextStyle(fontSize: 12, color: textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₹${crop.defaultPrice.toStringAsFixed(0)}/kg',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primary),
                                  ),
                                  const SizedBox(height: 4),
                                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Direct Contact Actions
                Row(
                  children: [
                    if (contactPhone != null && contactPhone!.trim().isNotEmpty) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final clean = contactPhone!.trim().replaceAll(' ', '');
                            final uri = Uri(scheme: 'tel', path: clean);
                            try {
                              if (await canLaunchUrl(uri)) await launchUrl(uri);
                            } catch (_) {}
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            side: BorderSide(color: primary),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.phone, size: 18),
                          label: Text(state.isTamil ? 'அழைக்கவும்' : 'Call Farmer'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                state.isTamil
                                    ? '$resolvedFarmerName விவசாயியிடம் கொள்முதல் விசாரணை அனுப்பப்பட்டது'
                                    : 'Procurement inquiry sent to $resolvedFarmerName',
                              ),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBtnBg,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.chat_outlined, size: 18),
                        label: Text(state.isTamil ? 'விசாரணை' : 'Inquire Produce'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String val, String label, Color textPrimary, Color textMuted) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: textMuted)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color textPrimary, Color textMuted) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 13, color: textMuted)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
          ),
        ),
      ],
    );
  }
}
