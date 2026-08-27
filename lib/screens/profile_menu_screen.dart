import 'package:flutter/material.dart';

class ProfileMenuScreen extends StatelessWidget {
  final double balance;

  const ProfileMenuScreen({super.key, required this.balance});

  void _copyId(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ID 184188209 copied to clipboard!'),
        backgroundColor: Color(0xFF2563EB),
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Log Out', style: TextStyle(color: Color(0xFF0F172A))),
        content: const Text('Are you sure you want to log out?', style: TextStyle(color: Color(0xFF475569))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out!'), backgroundColor: Colors.red),
              );
            },
            child: const Text('Log out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openHelpCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'Help Center / FAQ',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            ExpansionTile(
              title: Text('How do I withdraw money?', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'To withdraw funds, go to the Profile tab, click on Balance, and select Withdraw. Enter your bank details or UPI ID. Verification is required for transactions above ₹10,000.',
                    style: TextStyle(color: Color(0xFF64748B), height: 1.5),
                  ),
                )
              ],
            ),
            ExpansionTile(
              title: Text('What is the minimum trade amount?', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'The minimum trade amount on YesNo Trading is ₹50. You can increase your trade amount in multiples of ₹50 or customize it in the Trade panel.',
                    style: TextStyle(color: Color(0xFF64748B), height: 1.5),
                  ),
                )
              ],
            ),
            ExpansionTile(
              title: Text('How long does a deposit take?', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'UPI and Paytm deposits are credited instantly. Crypto deposits may take 5-15 minutes depending on blockchain confirmations.',
                    style: TextStyle(color: Color(0xFF64748B), height: 1.5),
                  ),
                )
              ],
            ),
            ExpansionTile(
              title: Text('How does the Demo account work?', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'The Demo account is pre-funded with mock money for practice. Trading in Demo mode does not involve real funds and cannot be withdrawn.',
                    style: TextStyle(color: Color(0xFF64748B), height: 1.5),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openContacts(BuildContext context) {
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
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Support',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.email_outlined, color: Color(0xFF2563EB), size: 20),
                SizedBox(width: 8),
                Text('support@yesnotrading.com', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.phone_outlined, color: Color(0xFF2563EB), size: 20),
                SizedBox(width: 8),
                Text('+1 (800) 123-4567 (toll-free)', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Submit a Support Ticket',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Describe your issue details...',
                hintStyle: TextStyle(color: Color(0xFF64748B)),
                filled: true,
                fillColor: Color(0xFFF1F5F9),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Support ticket submitted successfully!'), backgroundColor: Color(0xFF10B981)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Submit Ticket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _openClientAgreement(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'Client Agreement & Terms',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              '1. Introduction\nWelcome to YesNo Trading. By accessing this platform, you agree to comply with our client guidelines, terms of service, and risk statements.\n\n'
              '2. Risk Disclosure\nTrading financial instruments contains substantial risk of capital loss. Past results do not guarantee future returns. Only trade with money you can afford to lose.\n\n'
              '3. Account Security\nClients are solely responsible for securing their account passwords, credentials, and transaction keys. YesNo Trading will never request your passwords.\n\n'
              '4. Anti-Money Laundering (AML)\nWe strictly comply with KYC (Know Your Customer) and AML regulations. Deposited funds must originate from payment methods registered in the client\'s own name.\n\n'
              '5. Termination of Service\nWe reserve the right to suspend or terminate service access for accounts violating terms or attempting fraudulent activities.',
              style: TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.6),
            ),
            SizedBox(height: 24),
          ],
        ),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Profile menu', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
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
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFEFF6FF), // light blue
                    child: Icon(Icons.person, color: Color(0xFF2563EB), size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Btc Coin', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('coinbtc126@gmail.com', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFACC15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('2', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ID card
            GestureDetector(
              onTap: () => _copyId(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ID 184188209', style: TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w500)),
                    Icon(Icons.copy, color: Color(0xFF64748B), size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Support section (Improved Vector Icons + Real Sheets)
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text('SUPPORT', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.chat_outlined,
                    title: 'Chat',
                    badgeCount: 2,
                    onTap: () => Navigator.pushNamed(context, '/chat'),
                  ),
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: 'Help Center',
                    onTap: () => _openHelpCenter(context),
                  ),
                  _buildMenuItem(
                    icon: Icons.alternate_email,
                    title: 'Contacts',
                    onTap: () => _openContacts(context),
                    showDivider: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Other section (Improved Vector Icons + Real Agreement Sheet)
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text('OTHER', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.description_outlined,
                    title: 'Client Agreement',
                    onTap: () => _openClientAgreement(context),
                  ),
                  _buildMenuItem(
                    icon: Icons.logout,
                    title: 'Log out',
                    iconBgColor: const Color(0xFFFEE2E2),
                    iconColor: Colors.red,
                    onTap: () => _logout(context),
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    int? badgeCount,
    Color iconBgColor = const Color(0xFFEFF6FF),
    Color iconColor = const Color(0xFF2563EB),
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            radius: 16,
            backgroundColor: iconBgColor,
            child: Icon(icon, color: iconColor, size: 16),
          ),
          title: Text(title, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w500)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFACC15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('$badgeCount', style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
            ],
          ),
        ),
        if (showDivider)
          const Divider(color: Color(0xFFE2E8F0), height: 1, indent: 60),
      ],
    );
  }
}
