import 'package:flutter/material.dart';

class DeviceConfigurationPage extends StatelessWidget {
  const DeviceConfigurationPage({super.key});

  static const Color _bg = Color(0xFFFBF6EF);
  static const Color _brown = Color(0xFF6B3F1D);
  static const Color _darkBrown = Color(0xFF5A3417);
  static const Color _titleDark = Color(0xFF1E2233);
  static const Color _subtitleGrey = Color(0xFF6B7280);
  static const Color _orange = Color(0xFFE0913F);
  static const Color _green = Color(0xFF1FAF6F);
  static const Color _red = Color(0xFFE0503F);
  static const Color _cardBorder = Color(0xFFF0E9DD);
  static const Color _instructionBg = Color(0xFFE9EEFB);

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
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildAddDeviceButton(),
                    const SizedBox(height: 20),
                    _buildPairingCard(),
                    const SizedBox(height: 16),
                    _buildRangeSupportBanner(),
                    const SizedBox(height: 16),
                    _buildConnectedDevicesCard(),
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
            'Device Configuration',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Device Configuration',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _titleDark,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Manage and pair your ranch IoT infrastructure.',
          style: TextStyle(fontSize: 14, color: _subtitleGrey),
        ),
      ],
    );
  }

  Widget _buildAddDeviceButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkBrown,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'Add New Device',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPairingCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 4, color: _orange),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pairing in Progress',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _titleDark,
                  ),
                ),
                const SizedBox(height: 24),
                _buildPairingAnimation(),
                const SizedBox(height: 24),
                _buildInstructionsBox(),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _brown,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Scanning for signals...',
                      style: TextStyle(color: _brown, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPairingAnimation() {
    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFF3D9A8), width: 1.5),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFF3D9A8), width: 1.5),
              ),
            ),
          ),
          Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFDCE4F9),
            ),
            child: const Icon(Icons.sensors, color: _brown, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _instructionBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.info_outline, color: _titleDark, size: 16),
              SizedBox(width: 6),
              Text(
                'INSTRUCTIONS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _titleDark,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Ensure device is on and nearby. The pairing light should be flashing blue on the module.',
            style: TextStyle(fontSize: 14, color: _titleDark, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildRangeSupportBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _darkBrown,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.router, color: Colors.white70, size: 20),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Range Support',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Our LoRaWAN mesh network supports devices up to 5km away with a line of sight.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () {},
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Network Map',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.north_east, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedDevicesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Row(
              children: [
                const Text(
                  'Connected Devices',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _titleDark,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EEFB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '4 Total',
                    style: TextStyle(
                      fontSize: 12,
                      color: _titleDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildDeviceTile(
            icon: Icons.thermostat,
            iconBg: const Color(0xFFFCE8DA),
            iconColor: const Color(0xFFE07A3F),
            name: 'Sensor Suhu Kandang A',
            id: 'ID: SN-8892-TH',
            status: 'Connected',
            statusColor: _green,
            extraLine: 'Signal: Excellent',
            trailing: const Icon(
              Icons.settings,
              color: _subtitleGrey,
              size: 20,
            ),
          ),
          _buildDivider(),
          _buildDeviceTile(
            icon: Icons.location_on,
            iconBg: const Color(0xFFE9EEFB),
            iconColor: _brown,
            name: 'Pelacak GPS Sapi #42',
            id: 'ID: GPS-B-204',
            status: 'Connected',
            statusColor: _green,
            extraLine: 'Battery: 84%',
            trailing: const Icon(
              Icons.settings,
              color: _subtitleGrey,
              size: 20,
            ),
          ),
          _buildDivider(),
          _buildDeviceTile(
            icon: Icons.water_drop,
            iconBg: const Color(0xFFE9EEFB),
            iconColor: const Color(0xFF4B63D6),
            name: 'Pompa Air Sektor 4',
            id: 'ID: PMP-HY-01',
            status: 'Offline',
            statusColor: _red,
            extraLine: 'Last seen: 2h ago',
            trailing: const Icon(
              Icons.warning_amber_outlined,
              color: _subtitleGrey,
              size: 20,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEFD8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.bolt, color: _orange, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pagar Elektrik Timur',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _titleDark,
                        ),
                      ),
                      const Text(
                        'Identifying hardware...',
                        style: TextStyle(fontSize: 13, color: _subtitleGrey),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.autorenew, color: _orange, size: 14),
                          const SizedBox(width: 4),
                          const Text(
                            'Pairing',
                            style: TextStyle(fontSize: 13, color: _orange),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: 0.4,
                          minHeight: 4,
                          backgroundColor: const Color(0xFFF0E4CC),
                          color: _orange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.close, color: _subtitleGrey, size: 18),
              ],
            ),
          ),
          InkWell(
            onTap: () {},
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(16),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFE9EEFB),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: const Text(
                'View Deployment History',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF4B63D6),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, color: Color(0xFFF0F0F0)),
    );
  }

  Widget _buildDeviceTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String name,
    required String id,
    required String status,
    required Color statusColor,
    required String extraLine,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _titleDark,
                  ),
                ),
                Text(
                  id,
                  style: const TextStyle(fontSize: 13, color: _subtitleGrey),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      status == 'Connected' ? Icons.circle : Icons.link_off,
                      size: status == 'Connected' ? 8 : 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: TextStyle(fontSize: 13, color: statusColor),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  extraLine,
                  style: const TextStyle(fontSize: 13, color: _subtitleGrey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
