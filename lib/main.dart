import 'package:flutter/material.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';

// Screens
import 'screens/trade_screen.dart';
import 'screens/promo_screen.dart';
import 'screens/activity_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/profile_menu_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/deposit_screen.dart';
import 'components/premium_icons.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await FlutterDisplayMode.setHighRefreshRate();
  } catch (e) {
    // Fail silently on non-supported platforms
  }
  runApp(const YesNoApp());
}

class YesNoApp extends StatefulWidget {
  const YesNoApp({super.key});

  @override
  State<YesNoApp> createState() => _YesNoAppState();
}

class _YesNoAppState extends State<YesNoApp> {
  // Global Shared Wallet States
  double _balance = 800082.0; // Demo Balance
  double _realBalance = 0.0; // Real Balance

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YesNo Trading',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC), // slate-50 background
        appBarTheme: const AppBarTheme(
          color: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF1E293B)),
          titleTextStyle: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => MainNavigationWrapper(
              balance: _balance,
              onBalanceChanged: (newBal) => setState(() => _balance = newBal),
              realBalance: _realBalance,
            ),
        '/profile_menu': (context) => ProfileMenuScreen(balance: _balance),
        '/chat': (context) => const ChatScreen(),
        '/deposit': (context) => DepositScreen(
              onDepositSuccess: (amt) => setState(() => _realBalance += amt),
            ),
      },
    );
  }
}

class MainNavigationWrapper extends StatefulWidget {
  final double balance;
  final ValueChanged<double> onBalanceChanged;
  final double realBalance;

  const MainNavigationWrapper({
    super.key,
    required this.balance,
    required this.onBalanceChanged,
    required this.realBalance,
  });

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // List of tab pages
    final List<Widget> pages = [
      TradeScreen(
        balance: widget.balance,
        onBalanceChanged: widget.onBalanceChanged,
      ),
      const PromoScreen(),
      const ActivityScreen(),
      ProfileScreen(realBalance: widget.realBalance),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF2563EB), // active blue tab highlight
          unselectedItemColor: const Color(0xFF64748B),
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: [
            BottomNavigationBarItem(
              icon: PremiumNavIcon(type: 'trade', isSelected: _currentIndex == 0),
              label: 'Trade',
            ),
            BottomNavigationBarItem(
              icon: PremiumNavIcon(type: 'promo', isSelected: _currentIndex == 1),
              label: 'Promo',
            ),
            BottomNavigationBarItem(
              icon: PremiumNavIcon(type: 'activity', isSelected: _currentIndex == 2),
              label: 'Activity',
            ),
            BottomNavigationBarItem(
              icon: PremiumNavIcon(type: 'profile', isSelected: _currentIndex == 3),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
