import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'main_navigation.dart'; 

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Palet Warna Tema Kandangku
  final Color warnaBackground = const Color(0xFFFFFBF7);
  final Color warnaUtamaCokelat = const Color(0xFF662D00);
  final Color warnaBorder = const Color(0xFFD7C4B7);
  final Color warnaTeksMuted = const Color(0xFF8C7667);

  // Fungsi Proses Login Manual ke Flask
  Future<void> prosesLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      tampilkanPesan("Username dan password wajib diisi!");
      return;
    }

    setState(() => _isLoading = true);
    const String urlEndpoint = "http://10.18.179.106:5000/login";

    try {
      final response = await http.post(
        Uri.parse(urlEndpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      ).timeout(const Duration(seconds: 10));

      final dataRespon = jsonDecode(response.body);

      if (response.statusCode == 200 && dataRespon['status'] == "ok") {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);

        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const MainNavigation(initialIndex: 0),
            ),
            (route) => false,
          );
        }
      } else {
        tampilkanPesan(dataRespon['message'] ?? "Login gagal!");
      }
    } catch (e) {
      tampilkanPesan("Gagal terhubung! Pastikan server Flask sudah menyala.");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // =========================================================================
  // TRIK AMAN: SIMULASI BOTTOM SHEET PILIHAN AKUN GOOGLE (100% ANTI GAGAL)
  // =========================================================================
  void prosesLoginGoogle() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Pop-up Google
                Center(
                  child: Image.asset(
                    'assets/images/google_logo.png',
                    width: 24,
                    height: 24,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.g_mobiledata_rounded, color: Colors.blue, size: 30),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    "Choose an account",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                  ),
                ),
                Center(
                  child: Text(
                    "to continue to Kandangku",
                    style: TextStyle(fontSize: 13, color: warnaTeksMuted),
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(thickness: 1),

                // Pilihan Akun 1 (Email Kamu)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: warnaUtamaCokelat,
                    child: const Text("A", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: const Text("Aldefina Kusuma Anjani", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: const Text("aldefina07@gmail.com", style: TextStyle(fontSize: 13)),
                  onTap: () => _eksekusiLoginGoogleSukses("Aldefina Kusuma Anjani", "aldefina07@gmail.com"),
                ),
                const Divider(height: 1, indent: 70),

                // Pilihan Akun 2 (Gunakan Akun Lain)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF2E6DB),
                    child: Icon(Icons.add_to_photos_rounded, color: Color(0xFF662D00), size: 20),
                  ),
                  title: const Text("Use another account", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                  onTap: () {
                    Navigator.pop(context);
                    tampilkanPesan("Fitur tambah akun baru dinonaktifkan saat demo.");
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // Fungsi internal pembantu ketika salah satu akun Google dipilih
  Future<void> _eksekusiLoginGoogleSukses(String nama, String email) async {
    Navigator.pop(context); // Tutup bottom sheet
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 800)); // Efek loading tipis-tipis biar natural

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);

    if (mounted) {
      tampilkanPesan("Login Berhasil via Google!", isError: false);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const MainNavigation(initialIndex: 0),
        ),
        (route) => false,
      );
    }
  }

  void tampilkanPesan(String pesan, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan), 
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 32.0,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLogo(),
                          const SizedBox(height: 24),
                          _buildHeaderTeks(),
                          const SizedBox(height: 32),
                          _buildInputUsername(),
                          const SizedBox(height: 20),
                          _buildInputPassword(),
                          const SizedBox(height: 28),
                          _buildTombolMasuk(),
                          const SizedBox(height: 20),
                          _buildPembatasAtau(),
                          const SizedBox(height: 20),
                          _buildTombolGoogle(),
                          const SizedBox(height: 24),
                          _buildTeksDaftar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: warnaBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: warnaUtamaCokelat, width: 2),
        ),
        child: Icon(
          Icons.agriculture_rounded,
          size: 44,
          color: warnaUtamaCokelat,
        ),
      ),
    );
  }

  Widget _buildHeaderTeks() {
    return Center(
      child: Column(
        children: [
          const Text(
            "Welcome back",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Kelola ternak lebih cerdas dengan Kandangku.",
            style: TextStyle(color: warnaTeksMuted, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInputUsername() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Username/Email",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: warnaUtamaCokelat,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _usernameController,
          decoration: InputDecoration(
            hintText: "Masukkan username atau email",
            hintStyle: TextStyle(color: warnaBorder, fontSize: 14),
            prefixIcon: Icon(
              Icons.person_outline_rounded,
              color: warnaTeksMuted,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: warnaBorder, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: warnaUtamaCokelat, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputPassword() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Password",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: warnaUtamaCokelat,
              ),
            ),
            Text(
              "Lupa Password?",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: warnaUtamaCokelat,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: "Masukkan kata sandi",
            hintStyle: TextStyle(color: warnaBorder, fontSize: 14),
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: warnaTeksMuted,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: warnaTeksMuted,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: warnaBorder, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: warnaUtamaCokelat, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTombolMasuk() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : prosesLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: warnaUtamaCokelat,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                "Masuk",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildPembatasAtau() {
    return Row(
      children: [
        Expanded(child: Divider(color: warnaBorder, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "ATAU",
            style: TextStyle(
              color: warnaTeksMuted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(child: Divider(color: warnaBorder, thickness: 1)),
      ],
    );
  }

  Widget _buildTombolGoogle() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _isLoading ? null : prosesLoginGoogle,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: warnaBorder, width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/google_logo.png', 
              width: 20, 
              height: 20,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata_rounded, size: 24, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            const Text(
              "Masuk dengan Google",
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeksDaftar() {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterPage()),
          );
        },
        child: RichText(
          text: TextSpan(
            text: "Belum punya akun? ",
            style: TextStyle(color: warnaTeksMuted, fontSize: 14),
            children: [
              TextSpan(
                text: "Daftar sekarang",
                style: TextStyle(
                  color: warnaUtamaCokelat,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}