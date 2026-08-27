import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../components/real_time_chart.dart';

class TradeScreen extends StatefulWidget {
  final double balance;
  final ValueChanged<double> onBalanceChanged;

  const TradeScreen({
    super.key,
    required this.balance,
    required this.onBalanceChanged,
  });

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  double _currentPrice = 641.8674;
  int _tradeAmount = 100;
  
  Map<String, dynamic>? _activeTrade;
  Timer? _tradeTimer;

  // Selected Asset Details
  String _selectedAsset = 'Bitcoin (BTC)';
  String _selectedYield = '78%';
  String _assetSearchQuery = '';

  final List<Map<String, String>> _assetsList = [
    {'name': 'Crypto IDX', 'yield': '82%'},
    {'name': 'Bitcoin (BTC)', 'yield': '78%'},
    {'name': 'Ethereum (ETH)', 'yield': '75%'},
    {'name': 'Litecoin (LTC)', 'yield': '80%'},
  ];

  void _placeTrade(String type) {
    if (_activeTrade != null) {
      _showAlert('Trade in Progress', 'Please wait for the current trade to settle.');
      return;
    }
    if (widget.balance < _tradeAmount) {
      _showAlert('Insufficient Funds', 'Your demo balance is lower than the trade amount.');
      return;
    }

    // Deduct amount
    widget.onBalanceChanged(widget.balance - _tradeAmount);

    final strikePrice = _currentPrice;
    setState(() {
      _activeTrade = {
        'type': type,
        'strikePrice': strikePrice,
        'amount': _tradeAmount,
        'timeLeft': 60, // Changed from 10 to 60 seconds (1 minute)
      };
    });

    // Start 60-second countdown
    _tradeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      final timeLeft = _activeTrade!['timeLeft'] - 1;
      if (timeLeft <= 0) {
        timer.cancel();
        _evaluateTrade(type, strikePrice);
      } else {
        setState(() {
          _activeTrade!['timeLeft'] = timeLeft;
        });
      }
    });
  }

  void _evaluateTrade(String type, double strikePrice) {
    final finalPrice = _currentPrice;
    final isWin = (type == 'UP' && finalPrice > strikePrice) ||
                  (type == 'DOWN' && finalPrice < strikePrice);

    final yieldPct = int.parse(_selectedYield.replaceAll('%', ''));
    final payoutAmount = _tradeAmount + (_tradeAmount * yieldPct) / 100;

    setState(() {
      _activeTrade = null;
    });

    if (isWin) {
      widget.onBalanceChanged(widget.balance + payoutAmount);
      _showTradeResultDialog(
        isWin: true,
        strikePrice: strikePrice,
        finalPrice: finalPrice,
        amount: _tradeAmount.toDouble(),
        payoutAmount: payoutAmount,
      );
    } else {
      _showTradeResultDialog(
        isWin: false,
        strikePrice: strikePrice,
        finalPrice: finalPrice,
        amount: _tradeAmount.toDouble(),
        payoutAmount: 0.0,
      );
    }
  }

  void _showTradeResultDialog({
    required bool isWin,
    required double strikePrice,
    required double finalPrice,
    required double amount,
    required double payoutAmount,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status Icon with Gradient Background
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isWin ? const Color(0xFFECFDF5) : const Color(0xFFFEE2E2), // light green or red
                shape: BoxShape.circle,
                border: Border.all(
                  color: isWin ? const Color(0xFFA7F3D0) : const Color(0xFFFCA5A5),
                  width: 2,
                ),
              ),
              child: Icon(
                isWin ? Icons.emoji_events_outlined : Icons.trending_down_outlined,
                color: isWin ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),

            // Result Text
            Text(
              isWin ? 'Trade Won!' : 'Trade Settled',
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              isWin 
                  ? '🎉 Payout credited successfully!'
                  : '📉 The contract closed below strike price.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 20),

            // Settle Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Investment Amount', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                      Text('₹${amount.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF1E293B), fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Strike Price', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                      Text(strikePrice.toStringAsFixed(2), style: const TextStyle(color: Color(0xFF1E293B), fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'monospace')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Settlement Price', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                      Text(finalPrice.toStringAsFixed(2), style: const TextStyle(color: Color(0xFF1E293B), fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'monospace')),
                    ],
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Net Payout', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        isWin ? '+₹${payoutAmount.toStringAsFixed(2)}' : '₹0.00',
                        style: TextStyle(
                          color: isWin ? const Color(0xFF10B981) : const Color(0xFF64748B),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAlert(String title, String message) {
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

  void _openAssetDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDrawerState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.65,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollController) {
              final filtered = _assetsList.where((asset) {
                final name = asset['name']!.toLowerCase();
                return name.contains(_assetSearchQuery.toLowerCase());
              }).toList();

              return Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Choose Asset',
                          style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Search bar
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: TextField(
                        style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Search asset (e.g. BTC, ETH)',
                          hintStyle: TextStyle(color: Color(0xFF64748B)),
                          prefixIcon: Icon(Icons.search, color: Color(0xFF64748B), size: 16),
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                          border: InputBorder.none,
                        ),
                        onChanged: (val) {
                          setDrawerState(() {
                            _assetSearchQuery = val;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text('No assets found', style: TextStyle(color: Color(0xFF64748B))),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: filtered.length,
                              itemBuilder: (context, idx) {
                                final asset = filtered[idx];
                                final isSelected = asset['name'] == _selectedAsset;
                                return ListTile(
                                  onTap: () {
                                    setState(() {
                                      _selectedAsset = asset['name']!;
                                      _selectedYield = asset['yield']!;
                                      _assetSearchQuery = ''; // Reset query
                                    });
                                    Navigator.pop(ctx);
                                  },
                                  contentPadding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                                  leading: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        asset['name']!.contains('BTC') || asset['name']!.contains('Bitcoin')
                                            ? Icons.currency_bitcoin
                                            : asset['name']!.contains('ETH') || asset['name']!.contains('Ethereum')
                                                ? Icons.currency_exchange
                                                : Icons.analytics_outlined,
                                        color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF475569),
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    asset['name']!,
                                    style: TextStyle(
                                      color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                  trailing: Text(
                                    '${asset['yield']!} payout',
                                    style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tradeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final yieldPct = int.parse(_selectedYield.replaceAll('%', ''));
    final potentialReturn = _tradeAmount * (1 + yieldPct / 100);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50 light background
      body: SafeArea(
        child: Column(
          children: [
            // Header (Image 1 Style - Light Mode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo account',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                      Text(
                        '₹${widget.balance.toStringAsFixed(2)}',
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/deposit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB), // vibrant blue
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      elevation: 0,
                    ),
                    child: const Text('Deposit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            // Asset selector (with exact matching heights for alignment)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  // Improved '+' icon button
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.add, color: Color(0xFF2563EB), size: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _openAssetDrawer,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_selectedAsset, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          Text(_selectedYield, style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Chart area
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RealTimeChart(
                    onPriceUpdate: (price) => _currentPrice = price,
                    selectedAsset: _selectedAsset,
                    activeTrade: _activeTrade,
                  ),

                  // Timer HUD when trade is active
                  if (_activeTrade != null)
                    Positioned(
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text('TIME TO BUY', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                            Text(
                              '${(_activeTrade!['timeLeft'] ~/ 60).toString().padLeft(2, '0')}:${(_activeTrade!['timeLeft'] % 60).toString().padLeft(2, '0')}',
                              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Chart Tools Mockup (Improved icons instead of emojis)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildToolIcon(Icons.show_chart),
                  const SizedBox(width: 8),
                  _buildToolText('5s', active: true),
                  const SizedBox(width: 8),
                  _buildToolIcon(Icons.architecture),
                  const SizedBox(width: 8),
                  _buildToolIcon(Icons.edit),
                ],
              ),
            ),

            // Control panel (Light Mode style)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Amount Box
                      Expanded(
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Amount', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => setState(() => _tradeAmount = math.max(50, _tradeAmount - 50)),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE2E8F0),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.remove, size: 12, color: Color(0xFF475569)),
                                    ),
                                  ),
                                  Text('₹$_tradeAmount', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold)),
                                  GestureDetector(
                                    onTap: () => setState(() => _tradeAmount += 50),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE2E8F0),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.add, size: 12, color: Color(0xFF475569)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Time Box
                      Expanded(
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Time', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const SizedBox(width: 16), // Balanced space to match the right icon size
                                  const Expanded(
                                    child: Center(
                                      child: Text('1 min', style: TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const Icon(Icons.access_time, color: Color(0xFF64748B), size: 16),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // GREEN UP button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _placeTrade('UP'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_upward, color: Colors.white, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'UP',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    '₹${potentialReturn.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // RED DOWN button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _placeTrade('DOWN'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_downward, color: Colors.white, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'DOWN',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    '₹${potentialReturn.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildToolIcon(IconData icon, {bool active = false}) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE2E8F0) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 3,
            offset: const Offset(0, 1),
          )
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          color: active ? const Color(0xFF2563EB) : const Color(0xFF64748B),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildToolText(String text, {bool active = false}) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEFF6FF) : Colors.white, // light blue highlight
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: active ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 3,
            offset: const Offset(0, 1),
          )
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: active ? const Color(0xFF2563EB) : const Color(0xFF64748B),
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
