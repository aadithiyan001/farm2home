import 'package:flutter/material.dart';
import '../models/farmer_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'todays_summary_screen.dart';

class PaymentStatusScreen extends StatelessWidget {
  const PaymentStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final transactions = state.transactions;

    final totalSettled = transactions
        .where((t) => t.isSettled)
        .fold<double>(0.0, (sum, t) => sum + t.netPayout);
    final totalPending = transactions
        .where((t) => !t.isSettled)
        .fold<double>(0.0, (sum, t) => sum + t.netPayout);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments & Settlements'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'View Today\'s Summary',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TodaysSummaryScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payout Summary Banner
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: AppTheme.primaryColor,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Text(
                      'Farmer Payout Dashboard',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${(totalSettled + totalPending).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(color: Colors.white24, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Settled to Bank', '₹${totalSettled.toStringAsFixed(0)}', Colors.greenAccent),
                        _buildSummaryItem('Pending Payout', '₹${totalPending.toStringAsFixed(0)}', Colors.amberAccent),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Bank Account Info
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.account_balance, color: Colors.blue.shade700),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'State Bank of India (Primary)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'A/C: •••• •••• 4589 • IFSC: SBIN0001234',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const Text(
                            'Beneficiary: Murugan Velu • Direct IMPS / DBT Enabled',
                            style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Transactions & Consignment Payouts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (transactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No transactions yet.\nProcure a harvest lot to generate payment.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...transactions.map((tx) => _buildTransactionCard(context, state, tx)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildTransactionCard(BuildContext context, FarmFlowState state, SaleTransaction tx) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.cropName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Lot #${tx.lotId} • ${tx.buyerName}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tx.isSettled ? Colors.green.shade50 : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: tx.isSettled ? Colors.green.shade400 : Colors.amber.shade400,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tx.isSettled ? Icons.check_circle : Icons.pending,
                        size: 14,
                        color: tx.isSettled ? Colors.green.shade700 : Colors.amber.shade800,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tx.status,
                        style: TextStyle(
                          color: tx.isSettled ? Colors.green.shade700 : Colors.amber.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // Price Breakdown
            _buildRow('Quantity Procured', '${tx.quantityKg.toStringAsFixed(0)} kg'),
            _buildRow('Base Rate', '₹${tx.pricePerKg.toStringAsFixed(0)}/kg'),
            _buildRow('Gross Value', '₹${(tx.quantityKg * tx.pricePerKg).toStringAsFixed(0)}'),
            if (tx.qualityBonus > 0)
              _buildRow('Grade A Quality Bonus', '+₹${tx.qualityBonus.toStringAsFixed(0)}', isPositive: true),
            if (tx.buyerPremium > 0)
              _buildRow('Direct Buyer Match Premium', '+₹${tx.buyerPremium.toStringAsFixed(0)}', isPositive: true),
            if (tx.transportDeduction > 0)
              _buildRow('Aggregated Logistics Deductions', '-₹${tx.transportDeduction.toStringAsFixed(0)}', isNegative: true),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Net Realization',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  '₹${tx.netPayout.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (tx.isSettled)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified, size: 18, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Settled on ${tx.timestamp.day}/${tx.timestamp.month}/${tx.timestamp.year} • Ref: UTR98342817293',
                        style: TextStyle(color: Colors.green.shade800, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.send_to_mobile, size: 18),
                  label: const Text('Instant Settlement to SBI Account'),
                  onPressed: () {
                    state.settlePayment(tx.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Payment of ₹${tx.netPayout.toStringAsFixed(0)} settled directly to your bank account!'),
                        backgroundColor: Colors.green.shade700,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isPositive = false, bool isNegative = false}) {
    Color? color;
    if (isPositive) color = Colors.green.shade700;
    if (isNegative) color = Colors.red.shade700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
