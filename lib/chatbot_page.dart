import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showSaran = true;

  // Warna presisi sesuai mockup gambar iPhone kamu
  final Color warnaBackground = const Color(0xFFFFFBF7);
  final Color warnaUtamaCokelat = const Color(0xFF612600);
  final Color warnaBubbleAI = const Color(0xFFEFE5DC);
  final Color warnaBubbleUser = const Color(0xFF612600);
  final Color warnaBorder = const Color(0xFFF4EDE6);
  final Color warnaMutedText = const Color(0xFF8C7667);

  // URL cadangan Unsplash yang stabil untuk foto profil asisten di AppBar
  final String urlFotoAsisten =
      'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?q=80&w=150';

  // Riwayat chat sesuai urutan mockup gambar iPhone Kandangku
  final List<Map<String, String>> _messages = [
    {
      "sender": "ai",
      "text":
          "Halo Bapak Ternak! Ada yang bisa saya bantu pantau dari Kandang Utama A hari ini? Saya melihat suhu sedikit naik di sektor timur.",
      "time": "09:41 AM",
    },
    {
      "sender": "user",
      "text":
          "Bagaimana kondisi ammonia di kandang saat ini? Apakah masih dalam batas aman?",
      "time": "09:42 AM",
    },
    {
      "sender": "ai",
      "text":
          "Saat ini kadar ammonia berada di level **18 ppm**. Ini masih dalam batas aman (maksimum 20 ppm), namun ada tren kenaikan 2% sejak pagi tadi.",
      "time": "09:42 AM",
    },
  ];

  // Daftar saran pertanyaan melayang
  final List<String> _saranPertanyaan = [
    "Cara turunkan ammonia?",
    "Prediksi panen?",
    "Jadwal vaksinasi",
  ];

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _kirimPesan(String teks) async {
    if (teks.trim().isEmpty) return;

    final String currentTime = DateFormat('hh:mm a').format(DateTime.now());
    setState(() {
      _messages.add({"sender": "user", "text": teks, "time": currentTime});
      _isTyping = true;
      _showSaran = false;
    });
    _controller.clear();
    _scrollToBottom();

    // Menggunakan IP lokal Flask server kamu
    const String urlEndpoint = "http://10.63.78.106:5000/chatbot";

    try {
      final response = await http
          .post(
            Uri.parse(urlEndpoint),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"pesan": teks}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _messages.add({
            "sender": "ai",
            "text": data['jawaban'],
            "time": DateFormat('hh:mm a').format(DateTime.now()),
          });
        });
      } else {
        setState(() {
          _messages.add({
            "sender": "ai",
            "text": "Maaf, asisten AI sedang mendiagnosis sensor kandang.",
            "time": DateFormat('hh:mm a').format(DateTime.now()),
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          "sender": "ai",
          "text": "Gagal terhubung ke jaringan kecerdasan Kandangku.",
          "time": DateFormat('hh:mm a').format(DateTime.now()),
        });
      });
    } finally {
      setState(() => _isTyping = false);
      _scrollToBottom();
    }
  }

  List<TextSpan> _parseMarkdownBold(String text, Color textColor) {
    final spans = <TextSpan>[];
    final parts = text.split('**');
    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 1) {
        spans.add(
          TextSpan(
            text: parts[i],
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: parts[i],
            style: TextStyle(color: textColor),
          ),
        );
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBackground,
      appBar: AppBar(
        backgroundColor: warnaBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: warnaUtamaCokelat,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFEFE5DC),
              backgroundImage: NetworkImage(urlFotoAsisten),
              onBackgroundImageError: (exception, stackTrace) {
                debugPrint("Gambar AppBar gagal dimuat: $exception");
              },
              child: const Icon(
                Icons.support_agent_rounded,
                color: Color(0xFF612600),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              "Asisten AI",
              style: TextStyle(
                color: warnaUtamaCokelat,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_none_rounded,
              color: warnaUtamaCokelat,
              size: 26,
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              children: [
                // Area List Chat Tampilan Utama (Sudah bersih tanpa kotak card atas)
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ..._messages.map((chat) {
                        return _buildChatBubble(
                          text: chat['text']!,
                          time: chat['time']!,
                          isUser: chat['sender'] == 'user',
                        );
                      }),
                      if (_isTyping)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 16),
                          child: Text(
                            "Asisten sedang memikirkan jawaban...",
                            style: TextStyle(
                              color: warnaMutedText,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Area Input Bawah (Saran Pertanyaan + Kotak Input Teks)
                Container(
                  color: Colors.transparent,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_showSaran) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Saran pertanyaan:",
                              style: TextStyle(
                                fontSize: 12,
                                color: warnaMutedText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _showSaran = false),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: warnaMutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 42,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _saranPertanyaan.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ActionChip(
                                  label: Text(_saranPertanyaan[index]),
                                  labelStyle: TextStyle(
                                    color: warnaUtamaCokelat,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: BorderSide(
                                    color: warnaBorder,
                                    width: 1.5,
                                  ),
                                  onPressed: () =>
                                      _kirimPesan(_saranPertanyaan[index]),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // KOTAK INPUT TEXT CHAT UTAMA
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5EBE1),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: warnaBorder, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFFEFE5DC),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.mic_none_rounded,
                                  color: warnaUtamaCokelat,
                                ),
                                onPressed: () {},
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                style: const TextStyle(fontSize: 15),
                                decoration: InputDecoration(
                                  hintText: "Tanyakan sesuatu...",
                                  hintStyle: TextStyle(
                                    color: warnaMutedText.withOpacity(0.7),
                                    fontSize: 15,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: _kirimPesan,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _kirimPesan(_controller.text),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: warnaUtamaCokelat,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_upward_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubble({
    required String text,
    required String time,
    required bool isUser,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? warnaBubbleUser : warnaBubbleAI,
              borderRadius: BorderRadius.circular(16),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF1A1A1A),
                  fontSize: 15,
                  height: 1.4,
                ),
                children: _parseMarkdownBold(
                  text,
                  isUser ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              time,
              style: TextStyle(fontSize: 11, color: warnaMutedText),
            ),
          ),
        ],
      ),
    );
  }
}
