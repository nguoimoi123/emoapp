import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ErrorScreen extends StatelessWidget {
  final VoidCallback onRetry;

  const ErrorScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F2FE), // Xanh nhạt
              Color(0xFFF8F8F5), // Vàng nhạt
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Sad Cloud SVG (giữ nguyên)
                SvgPicture.string(
                  '''
                  <svg width="200" height="200" viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
                    <path d="M165.5,93.8c-2.3-31.5-28.7-56.3-61.3-56.3c-21.7,0-41.2,11.2-52.1,28.8c-5.5-3.3-11.9-5.1-18.6-5.1 C18.7,61.2,0,79.9,0,98.7c0,18.8,18.7,34,41.5,34h120c19.3,0,35-15.7,35-35 C196.5,110.1,182.8,96,165.5,93.8z" fill="#FFFFFF"></path>
                    <path d="M78,95 c0,4.4-3.6,8-8,8s-8-3.6-8-8s3.6-8,8-8S78,90.6,78,95z" fill="#9E9E9E"></path>
                    <path d="M130,95 c0,4.4-3.6,8-8,8s-8-3.6-8-8s3.6-8,8-8S130,90.6,130,95z" fill="#9E9E9E"></path>
                    <path d="M85,115 q15,-10,30,0" fill="none" stroke="#9E9E9E" stroke-linecap="round" stroke-width="4"></path>
                    <path d="M100,125 c-6.6,0-12,5.4-12,12c0,3.3,1.3,6.3,3.5,8.5c4.9,4.9,12.8,4.9,17,0c2.2-2.2,3.5-5.2,3.5-8.5C112,130.4,106.6,125,100,125z" fill="#64B5F6"></path>
                  </svg>
                  ''',
                  width: 192,
                  height: 192,
                ),
                const SizedBox(height: 32),
                // Error Message
                Text(
                  'Ối! Không thể kết nối đến máy chủ',
                  style: GoogleFonts.splineSans(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // Description
                Text(
                  'Hãy kiểm tra lại kết nối mạng của bạn và thử lại.',
                  style: GoogleFonts.splineSans(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF4B5563),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Retry Button
                ElevatedButton.icon(
                  onPressed: () {
                    onRetry();
                  },
                  icon: const Icon(Symbols.wb_sunny),
                  label: const Text('Hãy thử lại nhé!'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF4E225),
                    foregroundColor: const Color(0xFF373100),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
