import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:camera/camera.dart';
import 'constants/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/preview_screen.dart';

// Khai báo cameras ở đây
late List<CameraDescription> cameras;

Future<void> main() async {
  // Đảm bảo bindings được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();
  // Lấy danh sách camera trước khi chạy app
  cameras = await availableCameras();
  runApp(const EmoCastApp());
}

class EmoCastApp extends StatelessWidget {
  const EmoCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EmoCast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.primaryColor,
          surface: AppTheme.backgroundColor,
        ),
        textTheme: GoogleFonts.baloo2TextTheme(),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppTheme.candyButtonStyle,
        ),
      ),
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/preview': (context) => const PreviewScreen(),
      },
    );
  }
}
