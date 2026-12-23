import 'dart:io';
import 'package:flutter/material.dart';
import '../models/tamil_nadu_districts.dart';
import '../services/device_permission_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';

// ============================================================
// EDIT PROFILE SCREEN — Farm2Home
// Allows the farmer to update profile photo, name, phone,
// Tamil Nadu district, farm size, experience, soil & irrigation.
// ============================================================

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _villageController;
  late TextEditingController _farmSizeController;
  late TextEditingController _experienceController;
  late TextEditingController _soilController;
  late TextEditingController _irrigationController;

  late String _selectedDistrict;
  String? _customPhotoPath;

  @override
  void initState() {
    super.initState();
    final user = FarmFlowState().currentUser; // Will re-bind from context in didChangeDependencies
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone);
    _villageController = TextEditingController(text: user.village);
    _farmSizeController = TextEditingController(text: user.farmSize);
    _experienceController = TextEditingController(text: user.experienceYears.toString());
    _soilController = TextEditingController(text: user.soilType);
    _irrigationController = TextEditingController(text: user.irrigationType);
    _selectedDistrict = user.district.isNotEmpty ? user.district : 'Erode';
  }

  bool _isInit = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final user = FarmFlowProvider.of(context).currentUser;
      _nameController.text = user.name;
      _phoneController.text = user.phone;
      _villageController.text = user.village;
      _farmSizeController.text = user.farmSize;
      _experienceController.text = user.experienceYears.toString();
      _soilController.text = user.soilType;
      _irrigationController.text = user.irrigationType;
      _selectedDistrict = user.district.isNotEmpty ? user.district : 'Erode';
      _customPhotoPath = user.photoPath;
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _villageController.dispose();
    _farmSizeController.dispose();
    _experienceController.dispose();
    _soilController.dispose();
    _irrigationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(BuildContext context, bool fromCamera) async {
    final file = fromCamera
        ? await DevicePermissionService.capturePhoto(context)
        : await DevicePermissionService.pickImageFromGallery(context);

    if (file == null || !mounted) return;

    setState(() {
      _customPhotoPath = file.path;
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(fromCamera
            ? 'Camera photo captured successfully'
            : 'Photo selected from gallery'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _saveProfile(FarmFlowState state) {
    if (!_formKey.currentState!.validate()) return;

    final updated = state.currentUser.copyWith(
      name: _nameController.text.trim(),
      nameTa: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      location: '$_selectedDistrict, Tamil Nadu',
      locationTa: '$_selectedDistrict, தமிழ்நாடு',
      district: _selectedDistrict,
      village: _villageController.text.trim(),
      farmSize: _farmSizeController.text.trim(),
      experienceYears: int.tryParse(_experienceController.text.trim()) ?? 14,
      soilType: _soilController.text.trim(),
      irrigationType: _irrigationController.text.trim(),
      photoPath: _customPhotoPath,
    );

    state.updateCurrentUser(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Farmer profile updated successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'சுயவிவரம் திருத்துக' : 'Edit Farmer Profile',
            subtitle: 'Update farm & personal information',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                children: [
                  // Photo Avatar with Camera / Gallery buttons
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF1B4D2E), width: 3),
                            image: DecorationImage(
                              image: (_customPhotoPath != null && _customPhotoPath!.isNotEmpty)
                                  ? (_customPhotoPath!.startsWith('assets/')
                                      ? AssetImage(_customPhotoPath!) as ImageProvider
                                      : FileImage(File(_customPhotoPath!)))
                                  : const AssetImage('assets/farmers/farmer_profile.jpg'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                builder: (ctx) => SafeArea(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          state.isTamil ? 'புகைப்படம் மாற்றுக' : 'Change Profile Photo',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 16),
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt, color: Color(0xFF1B4D2E)),
                                          title: Text(state.isTamil ? 'புகைப்படம் எடு (Camera)' : 'Take Photo'),
                                          onTap: () {
                                            Navigator.pop(ctx);
                                            _pickPhoto(context, true);
                                          },
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.photo_library, color: Color(0xFF1B4D2E)),
                                          title: Text(state.isTamil ? 'கேலரியிலிருந்து தேர்வு செய்' : 'Choose from Gallery'),
                                          onTap: () {
                                            Navigator.pop(ctx);
                                            _pickPhoto(context, false);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Color(0xFF1B4D2E),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Personal Details Card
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
                          state.isTamil ? 'தனிநபர் விவரங்கள்' : 'Personal Details',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'விவசாயி பெயர்' : 'Farmer Name',
                            prefixIcon: const Icon(Icons.person_outline, size: 18),
                            isDense: true,
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Name required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'கைபேசி எண்' : 'Phone Number',
                            prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Farm Location & District Card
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
                          state.isTamil ? 'பண்ணை அமைவிடம்' : 'Farm Location',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDistrict,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'தமிழ்நாடு மாவட்டம்' : 'Tamil Nadu District',
                            prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                            isDense: true,
                          ),
                          items: TamilNaduDistricts.all.map((d) {
                            return DropdownMenuItem(
                              value: d.nameEn,
                              child: Text(state.isTamil ? '${d.nameTa} (${d.nameEn})' : d.nameEn),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedDistrict = val);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _villageController,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'கிராமம் / வட்டாரம்' : 'Village / Cluster',
                            prefixIcon: const Icon(Icons.holiday_village_outlined, size: 18),
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Cultivation Details Card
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
                          state.isTamil ? 'விவசாய சாகுபடி விவரங்கள்' : 'Cultivation & Farm Details',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _farmSizeController,
                                decoration: InputDecoration(
                                  labelText: state.isTamil ? 'பண்ணை அளவு' : 'Farm Size (Acres)',
                                  prefixIcon: const Icon(Icons.crop_landscape_outlined, size: 18),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _experienceController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: state.isTamil ? 'அனுபவம் (ஆண்டுகள்)' : 'Experience (Yrs)',
                                  prefixIcon: const Icon(Icons.history_outlined, size: 18),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _soilController,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'மண் வகை' : 'Soil Type',
                            prefixIcon: const Icon(Icons.layers_outlined, size: 18),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _irrigationController,
                          decoration: InputDecoration(
                            labelText: state.isTamil ? 'பாசன முறை' : 'Irrigation Facility',
                            prefixIcon: const Icon(Icons.water_drop_outlined, size: 18),
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Profile Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B4D2E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _saveProfile(state),
                    child: Text(
                      state.isTamil ? 'சுயவிவரத்தை சேமிக்கவும்' : 'Save Profile Changes',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
