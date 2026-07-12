import 'package:flutter/material.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  static const Color _bg = Color(0xFFFBF6EF);
  static const Color _brown = Color(0xFF6B3F1D);
  static const Color _darkBrown = Color(0xFF5A3417);
  static const Color _titleDark = Color(0xFF1E2233);
  static const Color _subtitleGrey = Color(0xFF6B7280);
  static const Color _red = Color(0xFFC0392B);
  static const Color _green = Color(0xFF1E8449);
  static const Color _cardBorder = Color(0xFFF0E9DD);

  bool _pushNotifications = true;
  bool _laporanEmail = true;
  bool _peringatanKritis = true;
  bool _pembaruanKesehatan = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            const Divider(height: 1, color: Color(0xFFEBD9CC)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroBanner(),
                    const SizedBox(height: 20),
                    _buildToggleCard(
                      icon: Icons.smartphone,
                      title: 'Push Notifications',
                      description:
                          'Terima pemberitahuan instan langsung di layar kunci ponsel Anda.',
                      value: _pushNotifications,
                      onChanged: (v) => setState(() => _pushNotifications = v),
                    ),
                    const SizedBox(height: 16),
                    _buildToggleCard(
                      icon: Icons.mail_outline,
                      title: 'Laporan Email',
                      description:
                          'Ringkasan harian dan laporan kesehatan mingguan dikirim ke email Anda.',
                      value: _laporanEmail,
                      onChanged: (v) => setState(() => _laporanEmail = v),
                    ),
                    const SizedBox(height: 16),
                    _buildToggleCard(
                      icon: Icons.warning_amber_rounded,
                      iconColor: _red,
                      title: 'Peringatan Kritis',
                      description:
                          'Notifikasi prioritas tinggi untuk hewan yang sakit atau pagar yang rusak.',
                      value: _peringatanKritis,
                      onChanged: (v) => setState(() => _peringatanKritis = v),
                      accentColor: _red,
                    ),
                    const SizedBox(height: 16),
                    _buildToggleCard(
                      icon: Icons.monitor_heart_outlined,
                      iconColor: _green,
                      title: 'Pembaruan Kesehatan',
                      description:
                          'Info rutin tentang berat badan, suhu, dan aktivitas harian ternak.',
                      value: _pembaruanKesehatan,
                      onChanged: (v) => setState(() => _pembaruanKesehatan = v),
                      accentColor: _green,
                    ),
                    const SizedBox(height: 28),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 20, 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: _brown),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          const Text(
            'Notifikasi',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 150,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3E7F5), Color(0xFFEFF1F8)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.55,
                  heightFactor: 1,
                  child: Opacity(
                    opacity: 0.6,
                    child: Image.network(
                      'https://example.com/path-to-ranch-photo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications, color: _darkBrown, size: 26),
                  const SizedBox(height: 10),
                  const Text(
                    'Pusat Notifikasi',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: _titleDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kelola bagaimana Anda menerima pembaruan peternakan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: _subtitleGrey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleCard({
    required IconData icon,
    Color iconColor = _darkBrown,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color? accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accentColor != null)
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(14),
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: iconColor, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _titleDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: _subtitleGrey,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: value,
                    onChanged: onChanged,
                    activeColor: Colors.white,
                    activeTrackColor: _darkBrown,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFD9D9E0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkBrown,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 0,
      ),
      child: const Text(
        'Simpan Perubahan',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
