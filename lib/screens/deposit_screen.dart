import 'package:flutter/material.dart';

class DepositScreen extends StatefulWidget {
  final ValueChanged<double> onDepositSuccess;

  const DepositScreen({super.key, required this.onDepositSuccess});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final List<Map<String, dynamic>> _popularMethods = [
    {'name': 'Upi', 'icon': Icons.phone_iphone},
    {'name': 'Upi QR', 'icon': Icons.qr_code_2},
    {'name': 'Paytm by UPI', 'icon': Icons.account_balance_wallet},
    {'name': 'PhonePe by UPI', 'icon': Icons.account_balance},
    {'name': 'Google Pay by UPI', 'icon': Icons.bolt},
    {'name': 'Binance Pay', 'icon': Icons.currency_exchange},
    {'name': 'iCash.One', 'icon': Icons.credit_card},
  ];

  final TextEditingController _amountController = TextEditingController(text: '500');
  String _selectedMethod = '';

  void _openDepositModal(String method) {
    setState(() {
      _selectedMethod = method;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deposit via $method',
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter Amount (₹)',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Preset amounts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['500', '1000', '5000', '10000'].map((preset) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ElevatedButton(
                    onPressed: () {
                      _amountController.text = preset;
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE2E8F0),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text('₹$preset', style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Proceed Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _confirmDeposit(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Proceed to Pay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmDeposit(BuildContext modalContext) {
    final amt = double.tryParse(_amountController.text);
    if (amt == null || amt <= 0) {
      _showDialog('Invalid Amount', 'Please enter a valid deposit amount.');
      return;
    }

    // Close amount bottom sheet
    Navigator.pop(modalContext);

    // Open Simulated Payment Gateway (New human-built simulation)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.security, color: Color(0xFF2563EB), size: 40),
                  const SizedBox(height: 12),
                  const Text('Secured Gateway Tunnel', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Depositing ₹${amt.toStringAsFixed(2)} via $_selectedMethod', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                  const SizedBox(height: 24),
                  
                  // Spinner and status
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Awaiting authorization from bank...',
                    style: TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 24),

                  // Simulator action buttons (Human test tools)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showResultDialog(false, amt);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Fail', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            widget.onDepositSuccess(amt);
                            _showResultDialog(true, amt);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  void _showResultDialog(bool success, double amount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: success ? const Color(0xFF10B981) : Colors.red,
            ),
            const SizedBox(width: 8),
            Text(success ? 'Payment Succeeded' : 'Payment Failed', style: const TextStyle(color: Color(0xFF0F172A))),
          ],
        ),
        content: Text(
          success
              ? '🎉 Successfully deposited ₹${amount.toStringAsFixed(2)} via $_selectedMethod. Your wallet balance has been updated.'
              : '❌ The transaction was cancelled or declined by your bank. Please check your banking credentials.',
          style: const TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (success) {
                Navigator.pop(context); // Go back to profile
              }
            },
            child: const Text('OK', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title, style: const TextStyle(color: Color(0xFF0F172A))),
        content: Text(message, style: const TextStyle(color: Color(0xFF475569))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50 light background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Choose deposit method', style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner (Light Green Card)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5), // emerald-50 light green
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('✓ Trusted by 1.2 million users', style: TextStyle(color: Color(0xFF047857), fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your funds available 24/7, manage them whenever it suits you.',
                    style: TextStyle(color: Color(0xFF065F46), fontSize: 11),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Deposit in crypto and get 5% payback instantly – straight to your account',
                            style: TextStyle(color: Color(0xFF065F46), fontSize: 12),
                          ),
                        ),
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xFFD1FAE5),
                          child: Icon(Icons.currency_bitcoin, color: Color(0xFF047857), size: 18),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Popular Methods
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text('⭐ POPULAR', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 columns
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4, // Aspect ratio for card dimensions
              ),
              itemCount: _popularMethods.length,
              itemBuilder: (context, index) {
                final method = _popularMethods[index];
                return Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: InkWell(
                    onTap: () => _openDepositModal(method['name']!),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF6FF),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                method['icon'] as IconData,
                                color: const Color(0xFF2563EB),
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            method['name']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF1E293B),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Crypto Wallets
            Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text('🪙 CRYPTO WALLETS', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF08A), // yellow-200
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('+ PAYBACK 5%', style: TextStyle(color: Color(0xFF854D0E), fontSize: 8, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text('Deposit in crypto and get 5% payback instantly – straight to your account', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                onTap: () => _openDepositModal('Binance Pay (Crypto)'),
                leading: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB), // light amber
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(child: Icon(Icons.currency_exchange, color: Color(0xFFD97706), size: 16)),
                ),
                title: const Text('Binance Pay', style: TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
