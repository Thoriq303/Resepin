import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraScannerPage extends StatefulWidget {
  const CameraScannerPage({super.key});

  @override
  State<CameraScannerPage> createState() => _CameraScannerPageState();
}

class _CameraScannerPageState extends State<CameraScannerPage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _controller = CameraController(_cameras![0], ResolutionPreset.medium);
      await _controller!.initialize();
      if (!mounted) return;
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // --- FUNGSI BARU DI SINI ---
  void _bukaHalamanResep(String namaMakanan) {
    // Untuk sementara kita pakai SnackBar dulu agar tidak error 'Page Not Found'
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("AI Mendeteksi: $namaMakanan"),
        backgroundColor: const Color(0xFFFF6B35),
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    // Nanti jika sudah ada RecipeDetailPage, buka komen kode di bawah ini:
    /*
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailPage(recipeName: namaMakanan),
      ),
    );
    */
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Tampilan Kamera
          SizedBox.expand(child: CameraPreview(_controller!)),
          
          // Overlay Bingkai Scan
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          
          // Tombol Scan
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton(
                backgroundColor: const Color(0xFFFF6B35),
                onPressed: () async {
                  if (_controller == null || !_controller!.value.isInitialized) return;

                  try {
                    // 1. Ambil foto
                    final image = await _controller!.takePicture();
                    print("Foto disimpan di: ${image.path}");
                    
                    if (!mounted) return;

                    // 2. Tampilkan Loading
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(
                        child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
                      ),
                    );

                    // 3. Simulasi Deteksi AI
                    await Future.delayed(const Duration(seconds: 2));
                    String hasilDeteksi = "Nasi Goreng"; 

                    // 4. Tutup Loading
                    if (!mounted) return;
                    Navigator.of(context).pop(); 

                    // 5. Jalankan fungsi buka halaman
                    _bukaHalamanResep(hasilDeteksi);

                  } catch (e) {
                    if (mounted) Navigator.of(context).pop();
                    print("Error Scan: $e");
                  }
                },
                child: const Icon(Icons.camera, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}