import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../services/market_data_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';

class ProfitCalculatorScreen extends StatefulWidget {
  final String? initialCrop;

  const ProfitCalculatorScreen({
    super.key,
    this.initialCrop,
  });

  @override
  State<ProfitCalculatorScreen> createState() => _ProfitCalculatorScreenState();
}

class _ProfitCalculatorScreenState extends State<ProfitCalculatorScreen> {
  late String _selectedCrop;
  final TextEditingController _quantityController = TextEditingController(text: '500');
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _seedsController = TextEditingController(text: '1200');
  final TextEditingController _fertilizerController = TextEditingController(text: '1800');
  final TextEditingController _labourController = TextEditingController(text: '2500');
  final TextEditingController _transportController = TextEditingController(text: '600');
  final TextEditingController _otherController = TextEditingController(text: '400');

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop ?? 'Tomato';
    _updatePriceForCrop(_selectedCrop);
  }

  void _updatePriceForCrop(String cropName) {
    final entry = MarketDataService.findByNameOrDefault(cropName);
    _priceController.text = entry.pricePerKg.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _seedsController.dispose();
    _fertilizerController.dispose();
    _labourController.dispose();
    _transportController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return 0.0;
    final val = double.tryParse(text);
    return (val != null && val >= 0) ? val : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final qty = _parse(_quantityController);
    final price = _parse(_priceController);
    final seeds = _parse(_seedsController);
    final fertilizer = _parse(_fertilizerController);
    final labour = _parse(_labourController);
    final transport = _parse(_transportController);
    final other = _parse(_otherController);

    final grossRevenue = qty * price;
    final totalCost = seeds + fertilizer + labour + transport + other;
    final netProfit = grossRevenue - totalCost;
    final marginPercent = grossRevenue > 0 ? (netProfit / grossRevenue) * 100 : 0.0;
    final profitPerKg = qty > 0 ? (netProfit / qty) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('profitCalculatorTitle')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Net Profit Result Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: netProfit >= 0
                      ? (isDark
                          ? [const Color(0xFF1B4D2E), const Color(0xFF00361A)]
                          : [const Color(0xFF2E7D32), const Color(0xFF1B5E20)])
                      : [Colors.red.shade900, Colors.red.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: (netProfit >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.isTamil ? 'உத்தேச நிகர லாபம் (Net Profit)' : 'Estimated Net Profit',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${netProfit.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${marginPercent.toStringAsFixed(1)}% Margin',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderStat('Gross Revenue', '₹${grossRevenue.toStringAsFixed(0)}'),
                      _buildHeaderStat('Total Input Cost', '₹${totalCost.toStringAsFixed(0)}'),
                      _buildHeaderStat('Net Realization', '₹${profitPerKg.toStringAsFixed(1)}/kg'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Crop Selector & Quantity Inputs
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isTamil ? 'பயிர் மற்றும் உற்பத்தி விவரங்கள்' : 'Produce & Market Rate',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 14),

                    // Crop dropdown selector
                    Row(
                      children: [
                        CropImageWidget(cropName: _selectedCrop, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedCrop,
                            decoration: const InputDecoration(
                              labelText: 'Crop Name',
                              isDense: true,
                            ),
                            items: MasterCropCatalogue.allCrops.map((c) {
                              return DropdownMenuItem(
                                value: c.nameEn,
                                child: Text(state.isTamil ? c.nameTa : c.nameEn),
                              );
                            }).toList(),
                            onChanged: (newCrop) {
                              if (newCrop != null) {
                                setState(() {
                                  _selectedCrop = newCrop;
                                  _updatePriceForCrop(newCrop);
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity (kg)',
                              prefixIcon: Icon(Icons.scale, size: 18),
                              isDense: true,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Selling Price (₹/kg)',
                              helperText: 'From MarketDataService',
                              helperStyle: TextStyle(fontSize: 10, color: primary),
                              prefixIcon: const Icon(Icons.currency_rupee, size: 18),
                              isDense: true,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Input Costs Card
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.isTamil ? 'உற்பத்தி செலவு விவரங்கள்' : 'Farm Input & Production Costs',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        Text(
                          'Total: ₹${totalCost.toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _buildCostInput('Seeds / Seedlings (₹)', _seedsController, Icons.spa_outlined),
                    const SizedBox(height: 10),
                    _buildCostInput('Fertilizers & Crop Protection (₹)', _fertilizerController, Icons.biotech_outlined),
                    const SizedBox(height: 10),
                    _buildCostInput('Labour & Harvesting (₹)', _labourController, Icons.groups_outlined),
                    const SizedBox(height: 10),
                    _buildCostInput('Transport & Packaging (₹)', _transportController, Icons.local_shipping_outlined),
                    const SizedBox(height: 10),
                    _buildCostInput('Irrigation / Electricity / Other (₹)', _otherController, Icons.water_drop_outlined),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCostInput(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildHeaderStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
