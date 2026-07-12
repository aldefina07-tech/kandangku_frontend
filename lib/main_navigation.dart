import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'laporankandang_page.dart';
import 'chatbot_page.dart';
import 'profil_page.dart';
import 'alerts_page.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  const MainNavigation({super.key, this.initialIndex = 0});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;

  // List halaman internal utama
  final List<Widget> _pages = [
    const DashboardPage(),
    const LaporanKandangPage(),
    const AlertsPage(),
    const ProfilPage(),
  ];

  final Color warnaUtamaCokelat = const Color(0xFF612600);

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex == 2) {
      _currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChatbotPage()),
        );
      });
    } else if (widget.initialIndex == 3) {
      _currentIndex = 2;
    } else if (widget.initialIndex == 4) {
      _currentIndex = 3;
    } else {
      _currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Memaksa konten halaman memanjang ke belakang lengkungan navbar
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        // Solusi Jitu: JANGAN pakai height kaku, biarkan Container melebar alami mengikuti isi
        padding: const EdgeInsets.only(
          bottom: 12,
        ), // Memberikan jarak aman di ujung lengkungan bawah HP
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex >= 2
                ? _currentIndex + 1
                : _currentIndex,
            onTap: (index) {
              if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatbotPage()),
                );
              } else {
                setState(() {
                  _currentIndex = index > 2 ? index - 1 : index;
                });
              }
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: warnaUtamaCokelat,
            unselectedItemColor: const Color(0xFF94A3B8),

            // Perbaikan Font: Hapus tinggi custom yang bikin overflow, biarkan standar cetakan Flutter
            selectedFontSize: 12,
            unselectedFontSize: 12,

            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined, size: 24),
                activeIcon: Icon(Icons.home_rounded, size: 24),
                label: 'Dashboard',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded, size: 24),
                label: 'Laporan',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/icon_chatbot.png',
                  width: 22,
                  height: 22,
                  color: const Color(0xFF94A3B8),
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.chat_bubble_outline_rounded, size: 22),
                ),
                label: 'Chatbot',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.notifications_none_rounded, size: 24),
                activeIcon: Icon(Icons.notifications_rounded, size: 24),
                label: 'Alerts',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_outlined, size: 24),
                activeIcon: Icon(Icons.account_circle_rounded, size: 24),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
