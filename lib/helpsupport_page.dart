import 'package:flutter/material.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  static const Color _bg = Color(0xFFFBF6EF);
  static const Color _brown = Color(0xFF6B3F1D);
  static const Color _titleDark = Color(0xFF1E2233);
  static const Color _subtitleGrey = Color(0xFF6B7280);
  static const Color _cardBorder = Color(0xFFF0E9DD);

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
                    const Text(
                      'Explore Help Categories',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _brown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      icon: Icons.warning_rounded,
                      iconBg: const Color(0xFFFBD5D5),
                      iconColor: const Color(0xFFD9342B),
                      title: 'Common Issues',
                      description:
                          'Quick fixes for connectivity and sync errors.',
                      linkLabel: 'View Issues',
                      onTap: () {},
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      icon: Icons.menu_book_rounded,
                      iconBg: const Color(0xFF9BE3B0),
                      iconColor: const Color(0xFF1E5C33),
                      title: 'User Guide',
                      description:
                          'Master the RanchMonitor dashboard features.',
                      linkLabel: 'Read Guide',
                      onTap: () {},
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      icon: Icons.payments_rounded,
                      iconBg: const Color(0xFFF7CE94),
                      iconColor: const Color(0xFF7A4E14),
                      title: 'Billing',
                      description: 'Manage subscriptions and invoice history.',
                      linkLabel: 'Manage Billing',
                      onTap: () {},
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      icon: Icons.router_rounded,
                      iconBg: const Color(0xFFF6C3A0),
                      iconColor: const Color(0xFF8A3F16),
                      title: 'IoT Setup',
                      description: 'Hardware installation and sensor pairing.',
                      linkLabel: 'View Tutorial',
                      onTap: () {},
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
            'Help & Support',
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

  Widget _buildCategoryCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String description,
    required String linkLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _titleDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 15,
              color: _subtitleGrey,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  linkLabel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _brown,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, color: _brown, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
