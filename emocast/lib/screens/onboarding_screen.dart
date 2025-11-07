import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:emocast/screens/settings_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Nền gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFD76B), // Vàng
              Color(0xFFFFA8A8), // Hồng nhạt
            ],
          ),
        ),
        child: Stack(
          // Dùng Stack để đặt nút cài đặt nổi lên trên
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Phần trên để cân bằng layout
                    const Expanded(flex: 1, child: SizedBox()),

                    // Mascot Image
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: Image.asset(
                          'assets/emotions/happy.png',
                          width: 300,
                          height: 300,
                        ),
                      ),
                    ),

                    // Content Section
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Headline
                          Text(
                            'Chào mừng đến với EmoCast!',
                            style: GoogleFonts.nunito(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF3A334D),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          // Sub-illustration
                          Image.asset('assets/emotions/sad.png', height: 80),
                        ],
                      ),
                    ),

                    // CTA Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: ElevatedButton(
                        onPressed: () {
                          // Chuyển đến màn hình chính
                          Navigator.pushReplacementNamed(context, '/home');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8C6B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 6,
                        ),
                        child: Text(
                          'Hãy chơi thôi!',
                          style: GoogleFonts.baloo2(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 24.0,
              right: 24.0,
              child: _buildSettingsButton(context),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget cho nút cài đặt ---
  Widget _buildSettingsButton(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(
              0.2,
            ), // Màu trong suốt hơn để phù hợp với nền
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Symbols.settings, color: Colors.white),
            onPressed: () {
              // Điều hướng đến màn hình cài đặt
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ),
      ),
    );
  }
}
