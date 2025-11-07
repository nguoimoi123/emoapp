import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _ipController.text = prefs.getString('server_ip') ?? '192.168.90.101';
      _portController.text = prefs.getString('server_port') ?? '65432';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', _ipController.text);
    await prefs.setString('server_port', _portController.text);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu cài đặt!')));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0FFF4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Symbols.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Cài đặt',
          style: GoogleFonts.quicksand(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Symbols.more_vert),
            onPressed: () {
              // TODO: Menu tùy chọn khác
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                // Headline & Body Text
                Text(
                  'Cài đặt Kết nối',
                  style: GoogleFonts.quicksand(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF334133),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Hãy nhập thông tin để kết nối nhé!',
                  style: GoogleFonts.quicksand(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF334133).withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                // Form Fields
                _buildSpeechBubbleField(
                  controller: _ipController,
                  icon: Symbols.dns,
                  hintText: 'Địa chỉ IP của bạn',
                ),
                const SizedBox(height: 32),
                _buildSpeechBubbleField(
                  controller: _portController,
                  icon: Symbols.support,
                  hintText: 'Cổng',
                ),
              ],
            ),
            // Save Button
            GestureDetector(onTap: _saveSettings, child: _StarButton()),
          ],
        ),
      ),
    );
  }

  // --- UI Helper Widgets ---
  Widget _buildSpeechBubbleField({
    required TextEditingController controller,
    required IconData icon,
    required String hintText,
  }) {
    return Row(
      children: [
        Icon(icon, size: 40, color: const Color(0xFF506150)),
        const SizedBox(width: 16),
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD8E8D8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: const TextStyle(color: Color(0xFF8A9A8A)),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              // "Đuôi" bong bóng
              Positioned(
                left: -10,
                top: 22,
                child: CustomPaint(
                  size: const Size(10, 20),
                  painter: _BubbleTailPainter(const Color(0xFFD8E8D8)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Widget cho nút sao
class _StarButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.string(
          '''
          <svg width="100" height="100" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
            <path d="M50 0L61.2257 34.5491L97.5528 38.7743L73.7764 65.4509L78.3693 100L50 82.25L21.6307 100L26.2236 65.4509L2.44717 38.7743L38.7743 34.5491L50 0Z" fill="#25f425"/>
          </svg>
          ''',
          width: 96,
          height: 96,
        ),
        const Icon(Symbols.done, color: Color(0xFFF0FFF4), size: 50, fill: 1),
      ],
    );
  }
}

// Custom Painter cho đuôi bong bóng
class _BubbleTailPainter extends CustomPainter {
  final Color color;
  _BubbleTailPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height / 2);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
