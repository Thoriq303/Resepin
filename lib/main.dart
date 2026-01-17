import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:camera/camera.dart'; // Tambahkan import ini
import 'firebase_options.dart';
import 'splash_screen.dart';

// Buat variabel global agar kamera bisa diakses dari mana saja jika perlu
List<CameraDescription> cameras = [];

void main() async {
  // 1. Pastikan binding Flutter sudah siap
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Gagal menghubungkan ke Firebase: $e");
  }

  // 3. Inisialisasi Kamera (Tambahkan bagian ini)
  try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    debugPrint("Error saat inisialisasi kamera: ${e.description}");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Resepin',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}