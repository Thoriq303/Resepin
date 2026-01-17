import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  // Constructor dibuat tanpa parameter
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Masak", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueGrey,
      ),
      body: const Center(
        child: Text("Fitur Riwayat segera hadir untuk Yang Mulia"),
      ),
    );
  }
}