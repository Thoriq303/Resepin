import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final String value;
  final Function(String) onNavigate;

  const BottomNav({
    super.key,
    required this.value,
    required this.onNavigate,
  });

  // Pemetaan index untuk navigasi
  int _getCurrentIndex() {
    switch (value) {
      case 'dashboard': return 0;
      case 'resep-makanan':
      case 'resep-minuman':
      case 'recipe-menu': return 1;
      case 'camera': return 2;
      case 'favorites': return 3;
      case 'history': return 4;
      default: return 0;
    }
  }

  // Fungsi untuk memunculkan menu kategori resep (Pop-up Menu)
  void _showRecipeMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    
    // Mengatur posisi menu muncul di atas tombol resep
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset(0, -120), ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        PopupMenuItem(
          onTap: () => onNavigate('resep-makanan'),
          child: const Row(
            children: [
              Icon(Icons.fastfood, color: Color(0xFFFF6B35)),
              SizedBox(width: 12),
              Text("Resep Makanan"),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () => onNavigate('resep-minuman'),
          child: const Row(
            children: [
              Icon(Icons.local_drink, color: Color(0xFF4CAF50)),
              SizedBox(width: 12),
              Text("Resep Minuman"),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          BottomNavigationBar(
            currentIndex: _getCurrentIndex(),
            onTap: (index) {
              if (index == 0) onNavigate('dashboard');
              if (index == 1) _showRecipeMenu(context);
              if (index == 2) onNavigate('camera');
              if (index == 3) onNavigate('favorites');
              if (index == 4) onNavigate('history');
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFFFF6B35),
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 10),
            items: [
              const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
              const BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Resep'),
              // Placeholder untuk tombol Scan tengah agar layout tidak berantakan
              const BottomNavigationBarItem(icon: Icon(Icons.circle, color: Colors.transparent), label: 'Scan'),
              const BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
              const BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
            ],
          ),
          // Tombol Scan Mengapung (Floating Camera Button)
          Positioned(
            top: -20, // Membuatnya menonjol ke atas
            child: GestureDetector(
              onTap: () => onNavigate('camera'),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B35).withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}