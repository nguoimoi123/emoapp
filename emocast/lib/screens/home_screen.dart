import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/foundation.dart';

import 'package:emocast/main.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:camera/camera.dart';
import 'package:udp/udp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  UDP? _udp;
  String _serverIp = '192.168.1.100';
  int _serverPort = 65432;
  String _currentEmotion = 'no_face'; // Thay đổi từ 'neutral' thành 'no_face'
  String _connectionStatus = 'Đang kết nối...';

  CameraImage? _latestCameraImage;
  bool _isProcessingImage = false;
  Timer? _processingTimer;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await Permission.camera.request();
    await _loadServerSettings();
    await _initializeCamera();
    _initializeUDP();
  }

  Future<void> _loadServerSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverIp = prefs.getString('server_ip') ?? _serverIp;
      _serverPort =
          int.tryParse(prefs.getString('server_port') ?? '65432') ??
          _serverPort;
    });
  }

  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) {
      print('Không tìm thấy camera nào.');
      return;
    }
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(frontCamera, ResolutionPreset.low);
    await _controller!.initialize();
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
      _startImageStream();
      _startPeriodicProcessing();
    }
  }

  void _initializeUDP() async {
    try {
      _udp = await UDP.bind(Endpoint.any(port: Port(0)));
      _listenForResponses();
    } catch (e) {
      print('Lỗi khởi tạo UDP: $e');
      setState(() {
        _connectionStatus = 'Lỗi UDP';
      });
    }
  }

  void _startImageStream() {
    if (!_controller!.value.isInitialized) return;
    _controller!.startImageStream((CameraImage cameraImage) async {
      _latestCameraImage = cameraImage;
    });
  }

  void _startPeriodicProcessing() {
    _processingTimer = Timer.periodic(const Duration(milliseconds: 200), (
      timer,
    ) {
      if (_latestCameraImage != null && !_isProcessingImage && _udp != null) {
        _processAndSendImage(_latestCameraImage!);
      }
    });
  }

  Future<void> _processAndSendImage(CameraImage cameraImage) async {
    _isProcessingImage = true;
    try {
      final imageBytes = await compute(convertImage, cameraImage);
      if (imageBytes == null) return;
      final address = InternetAddress(_serverIp);
      final port = Port(_serverPort);
      await _udp!.send(imageBytes, Endpoint.unicast(address, port: port));
    } catch (e) {
      print('Lỗi khi xử lý và gửi ảnh: $e');
    } finally {
      _isProcessingImage = false;
    }
  }

  Future<void> _listenForResponses() async {
    if (_udp == null) {
      print('❌ Lỗi: Đối tượng UDP là null, không thể lắng nghe.');
      return;
    }

    print('🎧 Bắt đầu lắng nghe phản hồi từ server...');
    await for (final datagram in _udp!.asStream()) {
      final response = String.fromCharCodes(datagram!.data);
      print('🔤 Dữ liệu sau khi giải mã: "$response"');
      if (mounted) {
        setState(() {
          _currentEmotion = response;
          _connectionStatus = 'Đã kết nối';
        });
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    final XFile photo = await _controller!.takePicture();
    final directory = await getTemporaryDirectory();
    final String imagePath =
        '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await photo.saveTo(imagePath);
    if (mounted) {
      Navigator.pushNamed(
        context,
        '/preview',
        arguments: {'imagePath': imagePath, 'emotion': _currentEmotion},
      );
    }
  }

  @override
  void dispose() {
    _processingTimer?.cancel();
    _controller?.dispose();
    _udp?.close();
    super.dispose();
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_isCameraInitialized && _controller != null)
            Center(
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: CameraPreview(_controller!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: _buildConnectionStatus(),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _currentEmotion.toLowerCase() == 'no_face'
                        ? const SizedBox.shrink() // Ẩn hoàn toàn emoji
                        : _AnimatedEmoji(emotion: _currentEmotion),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentEmotion
                            .toUpperCase(), // Hiển thị "NO_FACE" khi không có khuôn mặt
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 2.0,
                              color: Colors.black45,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _capturePhoto,
                        child: _buildCaptureButton(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi,
            color: _connectionStatus == 'Đã kết nối'
                ? Colors.green
                : Colors.yellow,
            size: 32,
          ),
          Text(
            _connectionStatus,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xffff8c42), Color(0xfff4257b), Color(0xff00c6ff)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _AnimatedEmoji extends StatelessWidget {
  final String emotion;
  const _AnimatedEmoji({required this.emotion});

  String _getEmojiAsset() {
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
    return Image.asset(
      _getEmojiAsset(),
      width: 300,
      height: 300,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.face, size: 100, color: Colors.white);
      },
    );
  }
}

// --- Xử lý chuyển đổi ảnh ---
Future<Uint8List?> convertImage(CameraImage cameraImage) async {
  try {
    final yPlane = cameraImage.planes[0];
    final grayImage = img.Image.fromBytes(
      width: cameraImage.width,
      height: cameraImage.height,
      format: img.Format.uint8,
      numChannels: 1,
      bytes: yPlane.bytes.buffer,
    );
    final rgbImage = img.Image.fromBytes(
      width: grayImage.width,
      height: grayImage.height,
      bytes: Uint8List.fromList(
        grayImage.getBytes().expand((v) => [v, v, v]).toList(),
      ).buffer,
      numChannels: 3,
    );
    return Uint8List.fromList(img.encodeJpg(rgbImage, quality: 60));
  } catch (e) {
    print("Lỗi chuyển đổi ảnh: $e");
    return null;
  }
}
