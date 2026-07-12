import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dashboard_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _nohpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _setujuSyarat = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final Color warnaBackground = const Color(0xFFFFFBF7); 
  final Color warnaUtamaCokelat = const Color(0xFF612600); 
  final Color warnaBorder = const Color(0xFFE6D7CE); 
  final Color warnaTeksMuted = const Color(0xFF8C7667); 

  Future<void> prosesRegister() async {
    if (!_setujuSyarat) {
      tampilkanPesan("Anda harus menyetujui Syarat & Ketentuan terlebih dahulu!", Colors.orange);
      return;
    }

    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final nohp = _nohpController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (nama.isEmpty || email.isEmpty || nohp.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      tampilkanPesan("Semua data diri wajib diisi!", Colors.redAccent);
      return;
    }

    if (password != confirmPassword) {
      tampilkanPesan("Konfirmasi password tidak cocok!", Colors.redAccent);
      return;
    }

    setState(() => _isLoading = true);

    const String urlRegister = "http://localhost:5000/register";

    try {
      final response = await http.post(
        Uri.parse(urlRegister),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama": nama,
          "email": email,
          "nohp": nohp,
          "password": password
        }),
      );

      final dataRespon = jsonDecode(response.body);

      if (response.statusCode == 201 && dataRespon['status'] == "ok") {
        tampilkanPesan("Registrasi Berhasil! Selamat Datang.", Colors.green);
        
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
            (route) => false,
          );
        }
      } else {
        tampilkanPesan(dataRespon['message'] ?? "Registrasi gagal!", Colors.redAccent);
      }
    } catch (e) {
      tampilkanPesan("Gagal terhubung ke server backend!", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void tampilkanPesan(String pesan, Color warna) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: warna),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBackground,
      appBar: AppBar(
        backgroundColor: warnaBackground,
        elevation: 0,
        title: const Text("Kandangku", style: TextStyle(color: Color(0xFF612600), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF612600)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight, // Kartu putih auto-tinggi layar HP
                ),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "Mulai Beternak Digital",
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF612600)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Lengkapi data diri Anda untuk bergabung\ndengan ekosistem Kandangku.",
                          style: TextStyle(color: warnaTeksMuted, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildRegularField("Nama Lengkap", _namaController, Icons.person_outline_rounded, "Contoh: Ahmad Subagja"),
                              const SizedBox(height: 14),
                              _buildRegularField("Email", _emailController, Icons.email_outlined, "nama@email.com"),
                              const SizedBox(height: 14),
                              _buildRegularField("Nomor HP", _nohpController, Icons.phone_android_rounded, "0812xxxxxx"),
                              const SizedBox(height: 14),
                              
                              _buildPasswordField(
                                label: "Password",
                                controller: _passwordController,
                                icon: Icons.lock_outline_rounded,
                                hint: "Masukkan kata sandi",
                                isObscured: _obscurePassword,
                                onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              const SizedBox(height: 14),
                              
                              _buildPasswordField(
                                label: "Konfirmasi",
                                controller: _confirmPasswordController,
                                icon: Icons.verified_user_outlined,
                                hint: "Masukkan kembali kata sandi",
                                isObscured: _obscureConfirmPassword,
                                onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                              ),
                              const SizedBox(height: 16),
                              
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: _setujuSyarat,
                                    activeColor: warnaUtamaCokelat,
                                    onChanged: (val) => setState(() => _setujuSyarat = val ?? false),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: RichText(
                                        text: TextSpan(
                                          style: const TextStyle(color: Colors.black87, fontSize: 12, height: 1.4),
                                          children: [
                                            const TextSpan(text: "Saya menyetujui "),
                                            TextSpan(text: "Syarat & Ketentuan ", style: TextStyle(color: warnaUtamaCokelat, fontWeight: FontWeight.bold)),
                                            const TextSpan(text: "serta "),
                                            TextSpan(text: "Kebijakan Privasi ", style: TextStyle(color: warnaUtamaCokelat, fontWeight: FontWeight.bold)),
                                            const TextSpan(text: "yang berlaku di platform Kandangku."),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : prosesRegister,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: warnaUtamaCokelat,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: _isLoading
                                      ? const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: const [
                                            Text("Daftar Sekarang ", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                            Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                                          ],
                                        ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              
                              Center(
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(color: Colors.black87, fontSize: 14),
                                      children: [
                                        const TextSpan(text: "Sudah punya akun? "),
                                        TextSpan(text: "Masuk di sini", style: TextStyle(color: warnaUtamaCokelat, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "© 2024 Kandangku – Inovasi Ternak Presisi",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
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

  Widget _buildRegularField(String label, TextEditingController controller, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: warnaUtamaCokelat),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFFFFBF9),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: warnaBorder, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: warnaUtamaCokelat, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required bool isObscured,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: warnaUtamaCokelat),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: isObscured,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFFFFBF9),
            suffixIcon: IconButton(
              icon: Icon(isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: warnaTeksMuted, size: 20),
              onPressed: onToggle,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: warnaBorder, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: warnaUtamaCokelat, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}