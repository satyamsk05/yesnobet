import 'package:flutter/material.dart';

class PromoScreen extends StatefulWidget {
  const PromoScreen({super.key});

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen> {
  final TextEditingController _promoController = TextEditingController();
  String _promoAppliedStatus = '';

  final List<Map<String, dynamic>> _promos = [
    {
      'title': 'Welcome Bonus 50%',
      'desc': 'Get 50% extra on deposits above ₹500.',
      'code': 'WELCOME50',
      'color': const Color(0xFFEFF6FF), // light blue
      'accent': const Color(0xFF2563EB)
    },
    {
      'title': 'Crypto Boost 5%',
      'desc': 'Earn 5% extra on any deposit made using crypto wallets.',
      'code': 'CRYPTO5',
      'color': const Color(0xFFECFDF5), // light green
      'accent': const Color(0xFF10B981)
    },
    {
      'title': 'Weekend Cashback 10%',
      'desc': 'Recover 10% of weekend losses up to ₹1,000.',
      'code': 'WEEKEND10',
      'color': const Color(0xFFFDF4FF), // light purple
      'accent': const Color(0xFFD946EF)
    },
  ];

  void _applyPromoCode() {
    final code = _promoController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final found = _promos.any((p) => p['code'] == code);
    setState(() {
      if (found) {
        _promoAppliedStatus = '🎉 Code "$code" successfully applied! Proceed to deposit to claim your bonus.';
      } else {
        _promoAppliedStatus = '❌ Invalid promocode. Please check and try again.';
      }
    });
  }

  void _usePromoCard(String code) {
    setState(() {
      _promoController.text = code;
      _promoAppliedStatus = '🎉 Code "$code" selected. Click "Apply" to activate!';
    });
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50 light background
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: const Row(
                children: [
                  Text(
                    'Gifts & Promotions',
                    style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Interactive Promo Apply Box (New human-built feature)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.01),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Have a promo code?',
                          style: TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Enter it below to unlock bonuses, cashbacks, and special deals.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: TextField(
                                  controller: _promoController,
                                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.bold),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter code (e.g. WELCOME50)',
                                    hintStyle: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.normal),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _applyPromoCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                elevation: 0,
                              ),
                              child: const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            )
                          ],
                        ),
                        if (_promoAppliedStatus.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            _promoAppliedStatus,
                            style: TextStyle(
                              color: _promoAppliedStatus.startsWith('❌') ? Colors.red : const Color(0xFF10B981),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text('Active Promotions', style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Click any promo card below to pre-fill the application field.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                  const SizedBox(height: 16),

                  ..._promos.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    height: 150,
                    decoration: BoxDecoration(
                      color: p['color'] as Color,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: (p['accent'] as Color).withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['title'] as String, style: TextStyle(color: p['accent'] as Color, fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(p['desc'] as String, style: const TextStyle(color: Color(0xFF475569), fontSize: 12)),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () => _usePromoCard(p['code'] as String),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p['accent'] as Color,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            elevation: 0,
                          ),
                          child: Text(
                            'Select: ${p['code'] as String}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                  )).toList()
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
