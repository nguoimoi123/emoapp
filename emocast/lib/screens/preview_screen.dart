import 'dart:io'; // <-- Cần thêm để sử dụng File
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  // --- THÊM HÀM NÀY ĐỂ LẤY ĐƯỜNG DẪN ICON ---
  String _getEmotionAsset(String? emotion) {
    switch (emotion) {
      case 'happy':
        return 'assets/emotions/happy.png';
      case 'sad':
        return 'assets/emotions/sad.png';
      case 'angry':
        return 'assets/emotions/angry.png';
      case 'surprise':
        return 'assets/emotions/surprise.png';
      case 'fear':
        return 'assets/emotions/fear.png';
      case 'disgust':
        return 'assets/emotions/disgust.png';
      default:
        return 'assets/emotions/neutral.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- ĐIỂM QUAN TRỌNG: Lấy cả đường dẫn ảnh và cảm xúc từ HomeScreen ---
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final String? imagePath = args?['imagePath'] as String?;
    final String? emotion = args?['emotion'] as String?;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBEB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFBEB),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Symbols.close, size: 32),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Doodles (giữ nguyên)
          const Positioned(
            top: 50,
            left: 20,
            child: Text(
              '✨',
              style: TextStyle(fontSize: 30, color: Color(0xFFFF7A7A)),
            ),
          ),
          const Positioned(
            top: 100,
            right: 30,
            child: Text(
              '✦',
              style: TextStyle(fontSize: 40, color: Color(0xFF40E0D0)),
            ),
          ),
          const Positioned(
            bottom: 200,
            left: 40,
            child: Text(
              '●',
              style: TextStyle(fontSize: 25, color: Color(0xFFF4E225)),
            ),
          ),
          const Positioned(
            bottom: 100,
            right: 20,
            child: Text(
              '〰',
              style: TextStyle(fontSize: 45, color: Color(0xFFFF7A7A)),
            ),
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Image Preview Area
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            children: [
                              // Hiển thị ảnh từ file đã chụp
                              if (imagePath != null)
                                Image.file(
                                  File(imagePath!),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                )
                              else
                                // Trường hợp không có ảnh, hiển thị thông báo
                                const Center(
                                  child: Text(
                                    'Không tìm thấy ảnh.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),

                              // --- SỬA ĐỔI: Hiển thị icon cảm xúc động ---
                              Center(
                                child: Image.asset(
                                  // Gọi hàm để lấy asset đúng với cảm xúc
                                  _getEmotionAsset(emotion),
                                  width: 100,
                                  height: 100,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.face,
                                      size: 100,
                                      color: Colors.grey,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Button Group (giữ nguyên)
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Logic lưu ảnh thật sự vào thư viện
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã lưu vào thư viện!')),
                        );
                      },
                      icon: const Icon(Symbols.download),
                      label: const Text('Lưu vào Thư viện'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A7A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 64),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Logic chia sẻ thật sự
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Mở hộp thoại chia sẻ...'),
                          ),
                        );
                      },
                      icon: const Icon(Symbols.share),
                      label: const Text('Chia sẻ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF40E0D0),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 64),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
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
}
