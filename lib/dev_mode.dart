import 'package:flutter/material.dart';

import 'dashboard_page.dart';
import 'laporankandang_page.dart'; // Menyesuaikan nama file dengan standard lower_case
import 'login_page.dart';
import 'register_page.dart';
import 'splash_screen.dart';
import 'main_navigation.dart'; 

class DevMode extends StatelessWidget {
  const DevMode({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Developer Mode"),
        backgroundColor: const Color(0xFF612600),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          _menu(context, "🌿 Splash Screen", const SplashScreen()),
          _menu(context, "🔐 Login", const LoginPage()),
          _menu(context, "📝 Register", const RegisterPage()),
          
          _menu(context, "🏠 Dashboard", const MainNavigation(initialIndex: 0)), 
          _menu(context, "📊 Laporan Kandang", const MainNavigation(initialIndex: 1)), 
          _menu(context, "💬 Chatbot AI", const MainNavigation(initialIndex: 2)), 
          
          // === TAMBAHKAN BARIS INI UNTUK MENU ALERTS ===
          _menu(context, "🔔 Peringatan & Notifikasi (Alerts)", const MainNavigation(initialIndex: 3)), // Index 3 mengarah ke Alerts internal
          
          _menu(context, "👤 Profil Peternak", const MainNavigation(initialIndex: 4)),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, String title, Widget page) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        },
      ),
    );
  }
}