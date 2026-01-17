import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'home_page.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  double _progress = 0;
  late AnimationController _controller;
  late AnimationController _circleController;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addListener(() {
        setState(() {
          _progress = _controller.value * 100;
        });
      });

    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _controller.forward().then((value) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          // SUDAH BENAR: Tidak menggunakan 'const' pada HomePage()
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()), 
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _circleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF6B35), Color(0xFFFFA726)],
              ),
            ),
          ),

          // 2. Dekorasi Lingkaran
          AnimatedBuilder(
            animation: _circleController,
            builder: (context, child) {
              return Positioned(
                top: -50,
                right: -50,
                child: Transform.rotate(
                  angle: _circleController.value * 2 * math.pi,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromRGBO(255, 255, 255, 0.1),
                    ),
                  ),
                ),
              );
            },
          ),

          // 3. Konten Utama
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 1000),
                  tween: Tween<double>(begin: 0, end: 1),
                  curve: Curves.elasticOut,
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.3),
                              blurRadius: 60,
                              offset: Offset(0, 20),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          size: 64,
                          color: Color(0xFFFF6B35),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
                const Text(
                  "Resepin",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(color: Color.fromRGBO(0, 0, 0, 0.26), blurRadius: 12, offset: Offset(0, 4))
                    ],
                  ),
                ),
                const Text(
                  "Resep Masakan Indonesia",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    shadows: [
                      Shadow(color: Color.fromRGBO(0, 0, 0, 0.26), blurRadius: 8, offset: Offset(0, 2))
                    ],
                  ),
                ),
                const SizedBox(height: 60),

                // 4. Loading Bar
                SizedBox(
                  width: 200,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: _controller.value,
                          backgroundColor: const Color.fromRGBO(255, 255, 255, 0.3),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${_progress.round()}%",
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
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
}