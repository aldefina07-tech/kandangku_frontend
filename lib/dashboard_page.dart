import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // ==========================================
  // KONFIGURASI BACKEND & STATE DATA SENSOR
  // ==========================================
  final String apiUrl = "http://10.63.78.106:5000/latest";

  double temperature = 0.0;
  double humidity = 0.0;
  int gas = 0;
  String statusKandang = "MEMUAT...";
  Timer? _timer;

  bool _isPompaOn = false;
  final Color warnaBackground = const Color(0xFFFFFBF7);
  final Color warnaUtamaCokelat = const Color(0xFF612600);
  final Color warnaMutedText = const Color(0xFF7A869A);
  final Color warnaBorderCard = const Color(0xFFF2E6DB);

  @override
  void initState() {
    super.initState();
    fetchSensorData();
    // Polling data dari Flask setiap 2 detik
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      fetchSensorData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Bersihkan timer saat ganti halaman
    super.dispose();
  }

  Future<void> fetchSensorData() async {
    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          temperature = (data['temperature'] is int)
              ? (data['temperature'] as int).toDouble()
              : data['temperature'];
          humidity = (data['humidity'] is int)
              ? (data['humidity'] as int).toDouble()
              : data['humidity'];
          gas = data['gas'];
          statusKandang = data['status'];
        });
      }
    } catch (e) {
      setState(() {
        statusKandang = "ERROR SERVER";
      });
      print("Error ambil data: $e");
    }
  }

  void prosesLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Logika dinamis untuk menentukan Badge status sensor
    String suhuBadge = temperature > 30 ? "PANAS" : "NORMAL";
    Color suhuBadgeBg = temperature > 30
        ? const Color(0xFFFFF2E8)
        : const Color(0xFFEAF9F0);
    Color suhuBadgeWarna = temperature > 30
        ? const Color(0xFFE67E22)
        : const Color(0xFF27AE60);

    String humBadge = humidity > 85 ? "TINGGI" : "NORMAL";
    Color humBadgeBg = humidity > 85
        ? const Color(0xFFFFF2E8)
        : const Color(0xFFEAF9F0);
    Color humBadgeWarna = humidity > 85
        ? const Color(0xFFE67E22)
        : const Color(0xFF27AE60);

    String gasBadge = gas > 400 ? "BAHAYA" : "AMAN";
    Color gasBadgeBg = gas > 400
        ? const Color(0xFFFFF2E8)
        : const Color(0xFFEAF9F0);
    Color gasBadgeWarna = gas > 400
        ? const Color(0xFFE67E22)
        : const Color(0xFF27AE60);

    return Scaffold(
      backgroundColor: warnaBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            children: [
              Image.asset(
                'assets/images/Container.png',
                width: 26,
                height: 26,
                color: warnaUtamaCokelat,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.store_mall_directory_rounded,
                  color: warnaUtamaCokelat,
                  size: 26,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Kandangku",
                style: TextStyle(
                  color: warnaUtamaCokelat,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.grey),
            onPressed: prosesLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 24.0,
                bottom: 40.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Halo, Aldefina!",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: warnaUtamaCokelat,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Kandang Utama A dalam status:\n[$statusKandang]",
                    style: TextStyle(
                      fontSize: 16,
                      color: warnaMutedText,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSensorCard(
                          label: "Suhu",
                          value: "${temperature.toStringAsFixed(1)}°C",
                          icon: Icons.device_thermostat_rounded,
                          badgeText: suhuBadge,
                          badgeBg: suhuBadgeBg,
                          badgeTextWarna: suhuBadgeWarna,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSensorCard(
                          label: "Kelembapan",
                          value: "${humidity.toStringAsFixed(0)}%",
                          icon: Icons.opacity_rounded,
                          badgeText: humBadge,
                          badgeBg: humBadgeBg,
                          badgeTextWarna: humBadgeWarna,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSensorCard(
                          label: "Gas",
                          value: "$gas ppm",
                          icon: Icons.co2_rounded,
                          badgeText: gasBadge,
                          badgeBg: gasBadgeBg,
                          badgeTextWarna: gasBadgeWarna,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildControlCard(
                          label: "Kipas Panel",
                          icon: Icons.wind_power_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "Aksi Cepat",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomPaint(
                    painter: DashedBorderPainter(
                      color: const Color(0xFFFAD7A0),
                      radius: 16,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9F3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEEFDD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.description_rounded,
                            color: Color(0xFF612600),
                            size: 22,
                          ),
                        ),
                        title: const Text(
                          "Laporan Hari Ini",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF612600),
                          ),
                        ),
                        subtitle: Text(
                          "Lihat perkembangan harian",
                          style: TextStyle(fontSize: 13, color: warnaMutedText),
                        ),
                        trailing: const Icon(
                          Icons.north_east_rounded,
                          color: Color(0xFF612600),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildTipsCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSensorCard({
    required String label,
    required String value,
    required IconData icon,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextWarna,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warnaBorderCard, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: badgeTextWarna,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: badgeTextWarna,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Icon(icon, size: 32, color: warnaUtamaCokelat),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: warnaMutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF612600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard({required String label, required IconData icon}) {
    // Sinkronkan Switch control visual dengan status kipas otomatis dari backend
    _isPompaOn = statusKandang == "KIPAS ON";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warnaBorderCard, width: 1.5),
      ),
      child: Column(
        children: [
          const SizedBox(height: 26),
          Icon(icon, size: 32, color: warnaUtamaCokelat),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: warnaMutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Switch(
            value: _isPompaOn,
            activeThumbColor: Colors.white,
            activeTrackColor: warnaUtamaCokelat,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE2E8F0),
            onChanged:
                null, // Dinonaktifkan (null) karena kontrol otomatis dari relay sensor backend
          ),
          Text(
            _isPompaOn ? "ON" : "OFF",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: warnaMutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF2F2F2), width: 1),
        ),
        child: Row(
          children: [
            Container(width: 6, height: 110, color: warnaUtamaCokelat),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      color: Color(0xFF612600),
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tips Cuaca",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: warnaUtamaCokelat,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Suhu hari ini diperkirakan naik. Pastikan sirkulasi udara di Kandang A bekerja maksimal.",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF5A6A85),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    double dashWidth = 6.0;
    double dashSpace = 4.0;
    double distance = 0.0;

    for (final PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashPath.addPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
