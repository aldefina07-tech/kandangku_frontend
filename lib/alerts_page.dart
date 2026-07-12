import 'package:flutter/material.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> with TickerProviderStateMixin {
  final Color warnaBackground = const Color(0xFFFFFBF7);
  final Color warnaUtamaCokelat = const Color(0xFF612600);
  final Color warnaTeksGelap = const Color(0xFF2D1400);
  final Color warnaMutedText = const Color(0xFF7A869A);

  String kategoriAktif = "Semua";

  // State Animasi Masuk Halaman Utama
  late AnimationController _pageAnimationController;
  late Animation<double> _pageFadeAnimation;
  late Animation<Offset> _pageSlideAnimation;

  @override
  void initState() {
    super.initState();
    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _pageFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pageAnimationController, curve: Curves.easeOut),
    );

    _pageSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.04), 
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pageAnimationController, curve: Curves.easeOutCubic));

    _pageAnimationController.forward();
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  Icons.agriculture_rounded,
                  color: warnaUtamaCokelat,
                  size: 26,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Kandangku",
                style: TextStyle(color: warnaUtamaCokelat, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert_rounded, color: warnaUtamaCokelat, size: 24),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _pageFadeAnimation,
          child: SlideTransition(
            position: _pageSlideAnimation,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Peringatan & Notifikasi",
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: warnaTeksGelap, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 16),

                      // KATEGORI FILTER ROW
                      Row(
                        children: [
                          _buildFilterChip("Semua"),
                          const SizedBox(width: 8),
                          _buildFilterChip("Belum Dibaca"),
                          const SizedBox(width: 8),
                          _buildFilterChip("Dibaca"),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ================= FIX ANIMASI TUING PREMIUM INSTAN TANPA ERROR =================
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350), 
                        switchInCurve: Curves.easeOutBack, // Kurva elastis membal (Tuing!)
                        switchOutCurve: Curves.easeIn,
                        
                        // SOLUSI EROR: Menghapus properti alignment bawaan dan memindahkannya ke Stack absolut
                        layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter, // Memaksa posisi tumpukan selalu rata atas
                            children: <Widget>[
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          );
                        },
                        
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              alignment: Alignment.topCenter, // Efek membal langsung mekar dari posisi atas
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          key: ValueKey<String>(kategoriAktif), 
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (kategoriAktif == "Semua" || kategoriAktif == "Belum Dibaca") ...[
                              _buildSectionDivider("Hari Ini"),
                              const SizedBox(height: 12),

                              _buildAlertCard(
                                statusColor: const Color(0xFFD32F2F),
                                icon: Icons.error_outline_rounded,
                                iconBgColor: const Color(0xFFFFEBEE),
                                iconColor: const Color(0xFFD32F2F),
                                title: "Suhu Kritis",
                                time: "10:30 WIB",
                                description: "Suhu di Kandang Utama A mencapai 32°C. Segera nyalakan kipas tambahan untuk menghindari heat stress pada ternak.",
                                buttons: [
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: warnaUtamaCokelat,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("AKSI CEPAT", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        SizedBox(width: 4),
                                        Icon(Icons.chevron_right_rounded, size: 16),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: warnaTeksGelap,
                                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    ),
                                    child: const Text("DETAIL", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _buildAlertCard(
                                statusColor: const Color(0xFF964B00),
                                icon: Icons.warning_amber_rounded,
                                iconBgColor: const Color(0xFFFDF6EE),
                                iconColor: const Color(0xFFB7791F),
                                title: "Kelembapan Tinggi",
                                time: "08:15 WIB",
                                description: "Kelembapan di Kandang terdeteksi 85%. Pastikan sirkulasi udara berjalan optimal.",
                                buttons: [
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: warnaTeksGelap,
                                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    ),
                                    child: const Text("CEK SENSOR", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                            ],

                            if (kategoriAktif == "Semua" || kategoriAktif == "Dibaca") ...[
                              _buildSectionDivider("Kemarin"),
                              const SizedBox(height: 12),

                              _buildNormalCard(
                                icon: Icons.check_circle_outline_rounded,
                                title: "Suhu Hari Ini Normal",
                                time: "Kemarin, 09:00",
                                description: "Suhu di kandang hari ini normal dan sapi sapi bahagia",
                              ),
                              const SizedBox(height: 24),
                            ],
                          ],
                        ),
                      ),
                      // ===========================================================================
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = kategoriAktif == label;
    return GestureDetector(
      onTap: () => setState(() => kategoriAktif = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? warnaUtamaCokelat : const Color(0xFFF4EDE6).withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : warnaTeksGelap,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionDivider(String label) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: warnaMutedText),
        ),
        const SizedBox(width: 8),
        const Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
      ],
    );
  }

  Widget _buildAlertCard({
    required Color statusColor,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String time,
    required String description,
    required List<Widget> buttons,
  }) {
    double scale = 1.0;
    return StatefulBuilder(
      builder: (context, setCardState) {
        return GestureDetector(
          onTapDown: (_) => setCardState(() => scale = 0.98),
          onTapUp: (_) => setCardState(() => scale = 1.0),
          onTapCancel: () => setCardState(() => scale = 1.0),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 150),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  children: [
                    Container(width: 5, height: 160, color: statusColor),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(12)),
                                  child: Icon(icon, color: iconColor, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: warnaTeksGelap)),
                                      const SizedBox(height: 4),
                                      Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF4A5568), height: 1.4)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(time, style: TextStyle(fontSize: 12, color: warnaMutedText, fontWeight: FontWeight.w500)),
                              ],
                            ),
                            if (buttons.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.only(left: 46.0),
                                child: Row(children: buttons),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNormalCard({
    required IconData icon,
    required String title,
    required String time,
    required String description,
  }) {
    double scale = 1.0;
    return StatefulBuilder(
      builder: (context, setCardState) {
        return GestureDetector(
          onTapDown: (_) => setCardState(() => scale = 0.98),
          onTapUp: (_) => setCardState(() => scale = 1.0),
          onTapCancel: () => setCardState(() => scale = 1.0),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 150),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(16)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFEBEBEB), borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: const Color(0xFF717171), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A4A4A))),
                            Text(time, style: TextStyle(fontSize: 11, color: warnaMutedText)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF717171))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}