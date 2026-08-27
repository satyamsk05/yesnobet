import 'package:flutter/material.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  void _openQuest(BuildContext context, String questTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(questTitle, style: const TextStyle(color: Color(0xFF0F172A))),
        content: Text('Opening detailed $questTitle dashboard...', style: const TextStyle(color: Color(0xFF475569))),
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
    final activities = [
      {'title': 'Tournaments', 'value': '3 Active', 'icon': Icons.emoji_events, 'color': const Color(0xFFFEF3C7), 'accent': const Color(0xFFB45309)}, // Amber
      {'title': 'Leaderboard', 'value': '#1,204 Rank', 'icon': Icons.leaderboard, 'color': const Color(0xFFDBEAFE), 'accent': const Color(0xFF1E40AF)}, // Blue
      {'title': 'Analytics', 'value': '82% Win rate', 'icon': Icons.trending_up, 'color': const Color(0xFFD1FAE5), 'accent': const Color(0xFF065F46)}, // Green
      {'title': 'Daily Quest', 'value': '1/3 Done', 'icon': Icons.track_changes, 'color': const Color(0xFFFCE7F3), 'accent': const Color(0xFF9D174D)}, // Pink
    ];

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
                    'Activity Center',
                    style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Dashboards & Stats', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // Grid of cards
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: activities.length,
                    itemBuilder: (ctx, idx) {
                      final act = activities[idx];
                      return GestureDetector(
                        onTap: () => _openQuest(context, act['title'] as String),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: act['color'] as Color,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: (act['accent'] as Color).withOpacity(0.1)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(act['icon'] as IconData, color: act['accent'] as Color, size: 28),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(act['title'] as String, style: TextStyle(color: act['accent'] as Color, fontSize: 14, fontWeight: FontWeight.bold)),
                                  Text(act['value'] as String, style: const TextStyle(color: Color(0xFF475569), fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  const Text('Latest Trading News', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // News Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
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
                      children: [
                        const Text('JUST NOW', style: TextStyle(color: Color(0xFFD97706), fontSize: 9, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Market Volatility Warning', style: TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text(
                          'Crypto assets are showing higher than normal price movements. Trade cautiously and use proper risk controls.',
                          style: TextStyle(color: Color(0xFF475569), fontSize: 12, height: 1.5),
                        )
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
