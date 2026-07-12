import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LaporanKandangPage extends StatefulWidget {
  const LaporanKandangPage({super.key});

  @override
  State<LaporanKandangPage> createState() => _LaporanKandangPageState();
}

class _LaporanKandangPageState extends State<LaporanKandangPage> {
  String tabAktif = "Mingguan";
  String subTabAktif = "Suhu";

  // State manajemen data dari database Flask
  List<dynamic> rawSensorLogs = [];
  bool _isLoading = true;
  String _errorMessage = "";
  final String apiUrl = "http://10.63.78.106:5000/laporan";

  // Variabel warna presisi sesuai mockup figma
  final Color warnaBackground = const Color(0xFFFFFBF7);
  final Color warnaUtamaCokelat = const Color(0xFF612600);
  final Color warnaMutedText = const Color(0xFF7A869A);
  final Color warnaDarkBlue = const Color(0xFF1E293B);

  @override
  void initState() {
    super.initState();
    fetchDatabaseLogs();
  }

  // Fungsi mengambil riwayat log sensor dari SQLite
  Future<void> fetchDatabaseLogs() async {
    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final dataRespon = json.decode(response.body);
        if (dataRespon['status'] == "ok") {
          setState(() {
            rawSensorLogs = dataRespon['data'];
            _isLoading = false;
            _errorMessage = "";
          });
        }
      } else {
        setState(() {
          _errorMessage = "Gagal mengambil rekap log dari backend.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Gagal terhubung ke database server.";
        _isLoading = false;
      });
      print("Error fetching database logs: $e");
    }
  }

  // =========================================================================
  // LOGIKA UTAMA: MENGHITUNG STATISTIK SECARA NYATA DARI DATA SENSOR SQLITE
  // =========================================================================
  Map<String, dynamic> kalkulasiDataReal() {
    if (rawSensorLogs.isEmpty) {
      return {
        "rentangWaktu": "Memuat...",
        "rataRata": "0",
        "perubahan": "0",
        "isNaik": false,
        "tertinggi": "0",
        "waktuTertinggi": "-",
        "terendah": "0",
        "waktuTerendah": "-",
        "aiAnalisis": "Belum ada log data.",
        "koordinatKurva": [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
      };
    }

    String keySensor = subTabAktif == "Suhu"
        ? "temperature"
        : subTabAktif == "Kelembapan"
        ? "humidity"
        : "gas";

    String satuan = subTabAktif == "Suhu"
        ? "°C"
        : subTabAktif == "Kelembapan"
        ? "%"
        : "ppm";

    double total = 0;
    double maxVal = -999;
    double minVal = 999;
    String waktuMax = "-";
    String waktuMin = "-";
    List<double> nilaiDeret = [];

    for (var log in rawSensorLogs) {
      double val = (log[keySensor] is int)
          ? (log[keySensor] as int).toDouble()
          : log[keySensor];
      total += val;
      nilaiDeret.add(val);

      if (val > maxVal) {
        maxVal = val;
        waktuMax = log['waktu'] != null && log['waktu'].length > 11
            ? log['waktu'].substring(11)
            : "-";
      }
      if (val < minVal) {
        minVal = val;
        waktuMin = log['waktu'] != null && log['waktu'].length > 11
            ? log['waktu'].substring(11)
            : "-";
      }
    }

    double rataRata = total / rawSensorLogs.length;

    List<double> koordinatKurva = [];
    if (maxVal == minVal) {
      koordinatKurva = List.generate(7, (index) => 0.5);
    } else {
      int limitData = nilaiDeret.length > 7 ? 7 : nilaiDeret.length;
      for (int i = 0; i < limitData; i++) {
        double rasio = 1.0 - ((nilaiDeret[i] - minVal) / (maxVal - minVal));
        koordinatKurva.add(0.2 + (rasio * 0.6));
      }
      while (koordinatKurva.length < 7) {
        koordinatKurva.add(0.5);
      }
    }

    String aiAnalisis = "";
    if (subTabAktif == "Suhu") {
      aiAnalisis = rataRata > 30
          ? "Rata-rata suhu kandang terdeteksi tinggi (${rataRata.toStringAsFixed(1)}°C). Sistem kipas otomatis bekerja intensif menjaga kenyamanan ternak."
          : "Suhu rata-rata kandang sangat kondusif (${rataRata.toStringAsFixed(1)}°C). Sirkulasi udara alami dan kipas panel berfungsi dengan efisiensi penuh.";
    } else if (subTabAktif == "Kelembapan") {
      aiAnalisis = rataRata > 85
          ? "Tingkat kelembapan udara cenderung basah (${rataRata.toStringAsFixed(0)}%). Disarankan untuk memeriksa kebersihan litter/alas kandang agar tetap kering."
          : "Kelembapan kandang berada pada kurva ideal (${rataRata.toStringAsFixed(0)}%). Risiko amonia berlebih terpantau rendah.";
    } else {
      aiAnalisis = maxVal > 400
          ? "Peringatan kadar gas amonia sempat menyentuh $maxVal ppm. Kipas otomatis berhasil diaktifkan untuk menetralisir polusi udara."
          : "Kadar gas lingkungan kandang terpantau bersih dan aman ($rataRata ppm). Kondisi pernapasan ternak dalam status prima.";
    }

    return {
      "rentangWaktu": "Membaca $tabAktif Database",
      "rataRata": "${rataRata.toStringAsFixed(1)} $satuan",
      "perubahan": "Stabil dari database",
      "isNaik": rataRata > 30,
      "tertinggi": "${maxVal.toStringAsFixed(1)} $satuan",
      "waktuTertinggi": "Jam $waktuMax WIB",
      "terendah": "${minVal.toStringAsFixed(1)} $satuan",
      "waktuTerendah": "Jam $waktuMin WIB",
      "aiAnalisis": aiAnalisis,
      "koordinatKurva": koordinatKurva,
    };
  }

  // =========================================================================
  // FIX KEMBALI KESAMPING: Mengembalikan teks horizontal sejajar dengan spasi
  // =========================================================================
  List<String> dapatkanLabelWaktu() {
    if (tabAktif == "Harian") {
      return ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    } else if (tabAktif == "Mingguan") {
      return [
        'Minggu 1',
        'Minggu 2',
        'Minggu 3',
        'Minggu 4',
        'Minggu 5',
        'Minggu 6',
        'Minggu 7',
      ];
    } else {
      return [
        'Bulan 1',
        'Bulan 2',
        'Bulan 3',
        'Bulan 4',
        'Bulan 5',
        'Bulan 6',
        'Bulan 7',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataAktif = kalkulasiDataReal();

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
            icon: Icon(Icons.refresh_rounded, color: warnaUtamaCokelat),
            onPressed: fetchDatabaseLogs,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: warnaUtamaCokelat))
            : _errorMessage.isNotEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage,
                      style: TextStyle(color: warnaMutedText),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: fetchDatabaseLogs,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: warnaUtamaCokelat,
                      ),
                      child: const Text(
                        "Muat Ulang",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
            : Align(
                alignment: Alignment.topCenter,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 24.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Laporan Kondisi Kandang",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: warnaDarkBlue,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Tab Waktu (Harian, Mingguan, Bulanan)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F1EB),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              _buildTabWaktu("Harian"),
                              _buildTabWaktu("Mingguan"),
                              _buildTabWaktu("Bulanan"),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // CARD GRAFIK
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          switchInCurve: Curves.easeIn,
                          switchOutCurve: Curves.easeOut,
                          child: Container(
                            key: ValueKey<String>("${tabAktif}_$subTabAktif"),
                            child: _buildCardGrafik(
                              dataAktif['rentangWaktu'],
                              List<double>.from(dataAktif['koordinatKurva']),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // DAFTAR STATISTIK ANGKA
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 450),
                          child: Column(
                            key: ValueKey<String>(
                              "stats_${tabAktif}_$subTabAktif",
                            ),
                            children: [
                              _buildStatCard(
                                "RATA-RATA ${subTabAktif.toUpperCase()}",
                                dataAktif['rataRata'],
                                subWidget: Row(
                                  children: [
                                    Icon(
                                      dataAktif['isNaik']
                                          ? Icons.trending_up_rounded
                                          : Icons.trending_down_rounded,
                                      color: dataAktif['isNaik']
                                          ? Colors.red
                                          : Colors.green,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Aktif di-update dari SQLite",
                                      style: TextStyle(
                                        color: dataAktif['isNaik']
                                            ? Colors.red.shade700
                                            : Colors.green.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildStatCard(
                                "${subTabAktif.toUpperCase()} TERTINGGI",
                                dataAktif['tertinggi'],
                                subText: dataAktif['waktuTertinggi'],
                              ),
                              const SizedBox(height: 16),
                              _buildStatCard(
                                "${subTabAktif.toUpperCase()} TERENDAH",
                                dataAktif['terendah'],
                                subText: dataAktif['waktuTerendah'],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // CARD REKOMENDASI AI
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          child: _buildCardAnalisisAI(
                            dataAktif['aiAnalisis'],
                            ValueKey<String>("ai_${tabAktif}_$subTabAktif"),
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildBannerKandang(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTabWaktu(String namaTab) {
    bool isSelected = tabAktif == namaTab;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            tabAktif = namaTab;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? warnaUtamaCokelat : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            namaTab,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : warnaMutedText,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardGrafik(String rentangWaktu, List<double> koordinat) {
    List<String> labels = dapatkanLabelWaktu();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6DB), width: 1.5),
      ),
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
                    "Tren $subTabAktif",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: warnaUtamaCokelat,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rentangWaktu,
                    style: TextStyle(fontSize: 12, color: warnaMutedText),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: warnaUtamaCokelat,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "$subTabAktif (${subTabAktif == 'Suhu'
                        ? '°C'
                        : subTabAktif == 'Kelembapan'
                        ? '%'
                        : 'ppm'})",
                    style: TextStyle(
                      fontSize: 11,
                      color: warnaMutedText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),

          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: KurvaGrafikPainter(
                warnaGaris: warnaUtamaCokelat,
                poinY: koordinat,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ================= FIX TOTAL: HORIZONTAL SCROLLABLE TIMELINE + PADDING SPASE JARAK =================
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: labels
                  .map(
                    (label) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                      ), // <--- MEMBERIKAN JARAK AMAN ANTAR TEKS
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSubTabSensor("Suhu", Icons.device_thermostat_rounded),
              _buildSubTabSensor("Kelembapan", Icons.opacity_rounded),
              _buildSubTabSensor("Gas", Icons.co2_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabSensor(String nama, IconData icon) {
    bool isSel = subTabAktif == nama;
    return GestureDetector(
      onTap: () => setState(() => subTabAktif = nama),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSel ? Colors.white : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSel ? warnaUtamaCokelat : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSel ? warnaUtamaCokelat : Colors.blueGrey,
            ),
            const SizedBox(width: 6),
            Text(
              nama,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSel ? warnaUtamaCokelat : warnaMutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value, {
    String? subText,
    Widget? subWidget,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2E6DB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade400,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: warnaDarkBlue,
            ),
          ),
          if (subText != null) ...[
            const SizedBox(height: 4),
            Text(
              subText,
              style: TextStyle(fontSize: 13, color: warnaMutedText),
            ),
          ],
          if (subWidget != null) ...[const SizedBox(height: 4), subWidget],
        ],
      ),
    );
  }

  Widget _buildCardAnalisisAI(String analisis, Key keyKustom) {
    return Container(
      key: keyKustom,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F0),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFEEFDD), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Analisis AI Kandangku",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: warnaDarkBlue,
                ),
              ),
              Icon(Icons.insights_rounded, color: warnaUtamaCokelat, size: 22),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEEFDD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Colors.orange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analisis,
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Lihat Rekomendasi →",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: warnaUtamaCokelat,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBannerKandang() {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1551836022-d5d88e9218df?q=80&w=500',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF612600).withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                "STATUS: AMAN",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Kandang Sektor A",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KurvaGrafikPainter extends CustomPainter {
  final Color warnaGaris;
  final List<double> poinY;

  KurvaGrafikPainter({required this.warnaGaris, required this.poinY});

  @override
  void paint(Canvas canvas, Size size) {
    if (poinY.length < 7) return;

    final paintGaris = Paint()
      ..color = warnaGaris
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintIsiBawah = Paint()
      ..color = warnaGaris.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    final path = Path();
    double segmenX = size.width / 6;

    path.moveTo(0, size.height * poinY[0]);

    for (int i = 0; i < 6; i++) {
      double x1 = i * segmenX;
      double y1 = size.height * poinY[i];
      double x2 = (i + 1) * segmenX;
      double y2 = size.height * poinY[i + 1];

      path.cubicTo(x1 + (segmenX / 2), y1, x2 - (segmenX / 2), y2, x2, y2);
    }

    final pathIsi = Path.from(path);
    pathIsi.lineTo(size.width, size.height);
    pathIsi.lineTo(0, size.height);
    pathIsi.close();

    canvas.drawPath(pathIsi, paintIsiBawah);
    canvas.drawPath(path, paintGaris);
  }

  @override
  bool shouldRepaint(covariant KurvaGrafikPainter oldDelegate) {
    return oldDelegate.poinY != poinY;
  }
}
